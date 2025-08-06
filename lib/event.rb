require_relative 'orm'
require 'date'

class Event
  include ORM

  columns %w[id title description date]

  comparisons({
    'id' => lambda { |ov, v| ov == v.to_i },
    'title' => lambda { |ov, v| ov.downcase.include?(v.to_s.downcase.strip) },
    'description' => lambda { |ov, v| ov&.downcase&.include?(v.to_s.downcase.strip) },
    'date' => lambda { |ov, v| ov == v.to_s }
  })

  def date=(new_date)
    validate_date(new_date) if new_date
    @date = new_date
  end

  def self.events_on_date(date)
    where(date: date)
  end

  def self.events_in_month(year, month)
    all_events = all
    all_events.select do |event|
      event_date = Date.parse(event.date)
      event_date.year == year.to_i && event_date.month == month.to_i
    rescue Date::Error
      false
    end
  end

  def self.events_count_by_date(year, month)
    events = events_in_month(year, month)
    counts = Hash.new(0)
    
    events.each do |event|
      begin
        event_date = Date.parse(event.date)
        counts[event_date.day] += 1
      rescue Date::Error
      end
    end
    
    counts
  end

  def valid?
    return false if @title.nil? || @title.strip.empty?
    return false if @date.nil?
    
    begin
      Date.parse(@date)
      true
    rescue Date::Error
      false
    end
  end

  def save
    unless valid?
      puts "Event validation failed:"
      puts "- Title cannot be empty" if @title.nil? || @title.strip.empty?
      puts "- Date must be valid (YYYY-MM-DD format)" unless valid_date?(@date)
      return false
    end
    
    super
  end

  def to_s
    date_formatted = begin
      Date.parse(@date).strftime('%B %d, %Y')
    rescue Date::Error
      @date
    end
    
    "#{@title}\n   Description: #{@description}\n   Date: #{date_formatted}\n   ID: #{@id}"
  end

  private

  def validate_date(date_string)
    Date.parse(date_string.to_s)
  rescue Date::Error
    raise ArgumentError, "Invalid date format. Please use YYYY-MM-DD format."
  end

  def valid_date?(date_string)
    return false if date_string.nil?
    Date.parse(date_string.to_s)
    true
  rescue Date::Error
    false
  end
end 