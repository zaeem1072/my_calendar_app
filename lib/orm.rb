require 'json'
require 'fileutils'

module Orm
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
        obj.send("#{key}=", value) if obj.respond_to?("#{key}= ")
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
end

