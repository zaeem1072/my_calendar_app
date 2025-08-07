require 'json'
require 'fileutils'

module ORM
  def self.included(base)
    base.extend(ClassMethods)
  end

  module ClassMethods
    def get_set(properties)
      properties.each do |method|
        attr_accessor method.to_sym
      end
    end

    def build(data)
      obj = new
      data.each do |key, value|
        obj.send("#{key}=", value) if obj.respond_to?("#{key}=")
      end
      obj
    end

    def generate_path
      "data/#{name.downcase}s.json"
    end

    def is_exist?
      Dir.exist?('data') && File.exist?(generate_path)
    end

    def ensure_file
      FileUtils.mkdir('data') unless Dir.exist?('data')
      File.write(generate_path, '[]') unless File.exist?(generate_path)
    end

    def find(id)
      where(id: id).first
    end

    def where(filters = {})
      data = all
      result = data.select do |record|
        filters.all? do |column_name, column_value|
          record.respond_to?(column_name.to_s) && record.send(column_name.to_s) == column_value
        end
      end
      result
    end

    def all
      ensure_file
      content = File.read(generate_path)
      JSON.parse(content).map { |record| build(record) }
    rescue JSON::ParserError
    	puts "Your File is Corrupted. You need to check your file."
    end

    def save(data)
      ensure_file
      File.write(generate_path, JSON.pretty_generate(data))
    end

    def next_id
      records = all
      return 1 if records.empty?
      records.map(&:id).compact.max.to_i + 1
    end

    def to_init(data)
      build(data)
    end
  end

  def set_values(name , val)
    variable = "#{name}="
    if !respond_to?(variable)
      self.class.get_set([name])
    end
    send(variable , val)
  end

  def update(attrs = {})
    attrs.each { |k, v| set_values(k, v) }
    data = self.class.where({})
    data.map! do |r|
      if r.id == id
        self
      else
        r
      end
    end
    self.class.save(data.map(&:variables_to_hash))
    self
  end

  def destroy
    data = self.class.where({})
    data.reject! { |r| r.id == id }
    self.class.save(data.map(&:variables_to_hash))
    true
  end

  def variables_to_hash
    hash = {}
    self.class::COLUMNS.each do |column|
      hash[column] = instance_variable_get("@#{column}")
    end
    hash
  end

end


