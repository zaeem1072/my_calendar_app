require_relative "orm"
require_relative "event"
require_relative "calendar_cli"

module MyCalendar
  VERSION = "1.0.0"
  
  class Error < StandardError; end
end 