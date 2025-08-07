require 'json'
require 'fileutils'

module ORM
  def self.included(base)
    base.extend(ClassMethods)
    base.generate_column_accessors if base.respond_to?(:generate_column_accessors)
  end

  module ClassMethods
    def columns(column_array = nil)
      if column_array
        @columns = column_array
        generate_column_accessors
      else
        @columns || []
      end
    end

    def comparisons(comp_hash = nil)
      if comp_hash
        @comparisons = comp_hash
      else
        @comparisons || {}
      end
    end

    def build(attributes = {})
      instance = new
      instance.send(:initialize_attributes, attributes.transform_keys(&:to_s))
      instance
    end

    def generate_column_accessors
      return unless @columns

      @columns.each do |column|
        attr_accessor column.to_sym
      end
    end

    def data_file
      "data/#{self.name.downcase}s.json"
    end

    def ensure_data_file
      FileUtils.mkdir('data') unless Dir.exist?('data')
      File.write(data_file, '[]') unless File.exist?(data_file)
    end

    def load_data
      ensure_data_file
      JSON.parse(File.read(data_file))
    rescue JSON::ParserError
      []
    end

    def save_data(data)
      ensure_data_file
      File.write(data_file, JSON.pretty_generate(data))
    end

    def find(id)
      where(id: id).first
    end

    def where(filters = {})
      all_objects = all
      all_objects.select do |object|
        filters.all? do |key, value|
          attribute = key.to_s
          if object.respond_to?(attribute)
            object_value = object.send(attribute)
            comp = comparisons[attribute]
            if comp
              comp.call(object_value, value)
            else
              object_value == value
            end
          else
            false
          end
        end
      end
    end

    def all
      data = load_data
      data.map { |record| to_init(record) }
    end

    def to_init(data)
      build(data)
    end

    def next_id
      data = load_data
      return 1 if data.empty?
      data.map { |item| item['id'] }.max + 1
    end
  end

  def initialize_attributes(attributes)
    self.class.columns.each do |column|
      if attributes.key?(column)
        send("#{column}=", attributes[column])
      end
    end
  end

  private :initialize_attributes

  def save
    data = self.class.load_data
    
    if @id.nil?
      @id = self.class.next_id
      record = to_hash
      data << record
    else
      index = data.find_index { |item| item['id'] == @id }
      if index
        data[index] = to_hash
      else
        data << to_hash
      end
    end
    
    self.class.save_data(data)
    self
  end

  def update(attributes = {})
    attributes.each do |key, value|
      instance_variable_set("@#{key}", value)
    end
    save
  end

  def destroy
    return false unless @id
    
    data = self.class.load_data
    data.reject! { |item| item['id'] == @id }
    self.class.save_data(data)
    true
  end

  private

  def to_hash
    instance_variables.each_with_object({}) do |var, hash|
      key = var.to_s.delete('@')
      hash[key] = instance_variable_get(var)
    end
  end
end 