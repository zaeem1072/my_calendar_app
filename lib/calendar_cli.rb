require_relative 'event'
require 'date'

class CalendarCLI
  def initialize
    @running = true
  end

  def start
    puts "Welcome to My Calendar App!"
    puts "=" * 40

    while @running
      display_menu
      choice = gets.chomp.to_i
      handle_choice(choice)
      puts "\n" + "=" * 40
    end

    puts "Thank you for using My Calendar App!"
  end

  private

  def validate_date_format(date_string)
    return false if date_string.nil? || date_string.strip.empty?
    
    unless date_string.match?(/^\d{4}-\d{2}-\d{2}$/)
      puts "Error: Date must be in YYYY-MM-DD format (e.g., 2024-01-15)"
      return false
    end
    
    begin
      parsed_date = Date.parse(date_string)
      if parsed_date.strftime('%Y-%m-%d') != date_string
        puts "Error: Invalid date. Please use YYYY-MM-DD format with valid date values"
        return false
      end
      true
    rescue Date::Error
      puts "Error: Invalid date. Please enter a valid date in YYYY-MM-DD format"
      false
    end
  end

  def get_valid_date(prompt)
    loop do
      print prompt
      date_input = gets.chomp.strip
      
      if validate_date_format(date_input)
        return date_input
      end
      
      puts "Please try again."
    end
  end

  def validate_year(year)
    current_year = Date.today.year
    if year < 1900 || year > current_year + 10
      puts "Error: Year must be between 1900 and #{current_year + 10}"
      return false
    end
    true
  end

  def validate_month(month)
    if month < 1 || month > 12
      puts "Error: Month must be between 1 and 12"
      return false
    end
    true
  end

  def get_valid_year(prompt)
    loop do
      print prompt
      year_input = gets.chomp.strip
      
      if year_input.match?(/^\d{4}$/)
        year = year_input.to_i
        return year if validate_year(year)
      else
        puts "Error: Year must be a 4-digit number (e.g., 2024)"
      end
      
      puts "Please try again."
    end
  end

  def get_valid_month(prompt)
    loop do
      print prompt
      month_input = gets.chomp.strip
      
      if month_input.match?(/^\d{1,2}$/)
        month = month_input.to_i
        return month if validate_month(month)
      else
        puts "Error: Month must be a number between 1 and 12"
      end
      
      puts "Please try again."
    end
  end

  def display_menu
    puts "\nPlease select an option:"
    puts "1. Add new event"
    puts "2. View events on a specific date"
    puts "3. View all events in a month"
    puts "4. View month calendar with event counts"
    puts "5. Edit an event"
    puts "6. Delete an event"
    puts "7. List all events"
    puts "8. Search events by title"
    puts "9. Exit"
    print "\nEnter your choice (1-9): "
  end

  def handle_choice(choice)
    case choice
    when 1
      add_event
    when 2
      view_events_on_date
    when 3
      view_events_in_month
    when 4
      view_month_calendar
    when 5
      edit_event
    when 6
      delete_event
    when 7
      list_all_events
    when 8
      search_events
    when 9
      @running = false
    else
      puts "Invalid choice. Please enter a number between 1-9."
    end
  end

  def add_event
    puts "\nAdding New Event"
    puts "-" * 20

    print "Enter event title: "
    title = gets.chomp.strip
    
    if title.empty?
      puts "Error: Title cannot be empty"
      return
    end

    print "Enter event description: "
    description = gets.chomp.strip

    date = get_valid_date("Enter event date (YYYY-MM-DD): ")

    event = Event.build(title: title, description: description, date: date)
    
    if event.save
      puts "Event saved successfully!"
      puts event.to_s
    else
      puts "Failed to save event."
    end
  end

  def view_events_on_date
    puts "\nView Events on Specific Date"
    puts "-" * 30

    date = get_valid_date("Enter date (YYYY-MM-DD): ")
    events = Event.events_on_date(date)
    
    if events.empty?
      puts "No events found for #{Date.parse(date).strftime('%B %d, %Y')}"
    else
      puts "Events on #{Date.parse(date).strftime('%B %d, %Y')}:"
      puts "-" * 40
      events.each do |event|
        puts event.to_s
        puts "-" * 40
      end
    end
  end

  def view_events_in_month
    puts "\nView Events in Month"
    puts "-" * 25

    year = get_valid_year("Enter year (YYYY): ")
    month = get_valid_month("Enter month (1-12): ")

    events = Event.events_in_month(year, month)
    month_name = Date.new(year, month, 1).strftime('%B %Y')
    
    if events.empty?
      puts "No events found for #{month_name}"
    else
      puts "Events in #{month_name}:"
      puts "-" * 40
      events.sort_by(&:date).each do |event|
        puts event.to_s
        puts "-" * 40
      end
    end
  end

  def view_month_calendar
    puts "\nMonth Calendar View"
    puts "-" * 25

    year = get_valid_year("Enter year (YYYY): ")
    month = get_valid_month("Enter month (1-12): ")

    display_calendar(year, month)
  end

  def display_calendar(year, month)
    date = Date.new(year, month, 1)
    month_name = date.strftime('%B %Y')
    event_counts = Event.events_count_by_date(year, month)
    
    puts "\n#{month_name.center(28)}"
    puts "Su  Mo  Tu  We  Th  Fr  Sa"
    
    print "   " * date.wday
    
    (1..date.next_month.prev_day.day).each do |day|
      current_date = Date.new(year, month, day)
      count = event_counts[day]
      
      if count > 0
        printf "%2d*", day
      else
        printf "%2d ", day
      end
      
      if current_date.wday == 6
        puts
      else
        print " "
      end
    end
    
    puts "\n\n* indicates days with events"
    
    unless event_counts.empty?
      puts "\nEvent counts:"
      event_counts.sort.each do |day, count|
        puts "   Day #{day}: #{count} event#{'s' if count != 1}"
      end
    end
  end

  def edit_event
    puts "\nEdit Event"
    puts "-" * 15

    print "Enter event ID to edit: "
    id = gets.chomp.to_i

    event = Event.find(id)
    
    if event.nil?
      puts "Event with ID #{id} not found."
      return
    end

    puts "\nCurrent event details:"
    puts event.to_s

    puts "\nEnter new details (press Enter to keep current value):"
    
    print "New title [#{event.title}]: "
    new_title = gets.chomp.strip
    new_title = event.title if new_title.empty?

    print "New description [#{event.description}]: "
    new_description = gets.chomp.strip
    new_description = event.description if new_description.empty?

    print "New date [#{event.date}] (YYYY-MM-DD format or Enter to keep current): "
    date_input = gets.chomp.strip
    
    if date_input.empty?
      new_date = event.date
    else
      if validate_date_format(date_input)
        new_date = date_input
      else
        puts "Invalid date format. Keeping current date: #{event.date}"
        new_date = event.date
      end
    end

    if event.update(title: new_title, description: new_description, date: new_date)
      puts "Event updated successfully!"
      puts event.to_s
    else
      puts "Failed to update event."
    end
  end

  def delete_event
    puts "\nDelete Event"
    puts "-" * 15

    print "Enter event ID to delete: "
    id = gets.chomp.to_i

    event = Event.find(id)
    
    if event.nil?
      puts "Event with ID #{id} not found."
      return
    end

    puts "\nEvent to delete:"
    puts event.to_s

    print "\nAre you sure you want to delete this event? (y/N): "
    confirmation = gets.chomp.downcase

    if confirmation == 'y' || confirmation == 'yes'
      if event.destroy
        puts "Event deleted successfully!"
      else
        puts "Failed to delete event."
      end
    else
      puts "Deletion cancelled."
    end
  end

  def list_all_events
    puts "\nAll Events"
    puts "-" * 15

    events = Event.all.sort_by(&:date)
    
    if events.empty?
      puts "No events found."
    else
      puts "Total events: #{events.length}"
      puts "-" * 40
      events.each do |event|
        puts event.to_s
        puts "-" * 40
      end
    end
  end

  def search_events
    puts "\nSearch Events"
    puts "-" * 15

    print "Enter search term (title): "
    search_term = gets.chomp.strip

    events = Event.where(title: search_term)
    
    if events.empty?
      puts "No events found matching '#{search_term}'"
    else
      puts "Found #{events.length} event#{'s' if events.length != 1} matching '#{search_term}':"
      puts "-" * 40
      events.each do |event|
        puts event.to_s
        puts "-" * 40
      end
    end
  end
end 