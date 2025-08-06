# My Calendar - ORM-Based Command Line Calendar App

A Ruby-based command line calendar application built with a custom ORM (Object-Relational Mapping) pattern for managing calendar events.

## Features

### Core Functionality
- **Add Events**: Create new calendar events with title, description, and date
- **View Events**: Display events for specific dates or entire months
- **Edit Events**: Modify existing event details
- **Delete Events**: Remove events from the calendar
- **Search Events**: Find events by title
- **Calendar View**: Display month view with event indicators

### ORM Architecture
The application features a custom ORM module with the following methods:

#### Class-Level Methods
- `find(id)` - Find a single event by ID
- `where(filters)` - Filter events by ID, title, or date
- `all` - Retrieve all events

#### Instance-Level Methods
- `save()` - Save new or update existing events
- `update(attributes)` - Update event attributes
- `destroy()` - Delete an event

### Data Persistence
- **Storage**: JSON file-based persistence in `data/events.json`
- **Auto-append**: New events are appended without overwriting existing data
- **Validation**: Proper date validation (YYYY-MM-DD format)
- **Error Handling**: Graceful handling of invalid dates and missing data

## Installation

### From RubyGems (when published):
```bash
gem install my_calendar
```

### From Source:
1. **Clone the repository**:
   ```bash
   git clone <repository-url>
   cd my_calendar
   ```

2. **Build and install the gem**:
   ```bash
   gem build my_calendar.gemspec
   gem install my_calendar-1.0.0.gem
   ```

### Development Setup:
```bash
bundle install
```

## Usage

### Starting the Application

**After gem installation:**
```bash
my_calendar
```

**During development:**
```bash
./bin/my_calendar
```

### Menu Options
1. **Add new event** - Create a new calendar event
2. **View events on a specific date** - See all events for a particular date
3. **View all events in a month** - Display monthly event summary
4. **View month calendar with event counts** - Calendar grid with event indicators
5. **Edit an event** - Modify existing event details
6. **Delete an event** - Remove an event from the calendar
7. **List all events** - Show all events sorted by date
8. **Search events by title** - Find events by title keyword
9. **Exit** - Close the application

### Date Format
All dates must be entered in **YYYY-MM-DD** format (e.g., 2024-12-25).

### Example Workflow

1. **Adding an Event**:
   ```
   Enter event title: Team Meeting
   Enter event description: Weekly team sync
   Enter event date (YYYY-MM-DD): 2024-01-15
   Event saved successfully!
   ```

2. **Viewing Monthly Calendar**:
   ```
   Enter year (YYYY): 2024
   Enter month (1-12): 1
   
        January 2024
   Su Mo Tu We Th Fr Sa
       1  2  3  4  5  6
    7  8  9 10 11 12 13
   14 15* 16 17 18 19 20
   21 22 23 24 25 26 27
   28 29 30 31
   
   * indicates days with events
   ```

## File Structure

```
my_calendar/
├── bin/
│   └── my_calendar          # Main executable
├── lib/
│   ├── my_calendar.rb       # Main gem file
│   ├── my_calendar/
│   │   └── version.rb       # Gem version
│   ├── orm.rb               # ORM module with core methods
│   ├── event.rb             # Event class with calendar logic
│   └── calendar_cli.rb      # CLI interface and menu system
├── data/
│   └── events.json          # JSON data storage (auto-created)
├── my_calendar.gemspec      # Gem specification
├── Gemfile                  # Development dependencies
├── LICENSE                  # MIT license
├── CHANGELOG.md            # Version history
├── .gitignore              # Git ignore patterns
└── README.md               # This file
```

## ORM Implementation Details

### Event Class Schema
```ruby
class Event
  include ORM
  
  attr_accessor :id, :title, :description, :date
end
```

### ORM Methods Usage

#### Creating Events
```ruby
event = Event.new(title: "Birthday Party", description: "John's birthday", date: "2024-03-15")
event.save  # Automatically assigns ID and saves to JSON
```

#### Querying Events
```ruby
# Find by ID
event = Event.find(1)

# Filter by criteria
events = Event.where(date: "2024-03-15")
events = Event.where(title: "meeting")

# Get all events
all_events = Event.all
```

#### Updating Events
```ruby
event = Event.find(1)
event.update(title: "Updated Title", description: "New description")
```

#### Deleting Events
```ruby
event = Event.find(1)
event.destroy
```

## Data Storage Format

Events are stored in `data/events.json` with the following structure:

```json
[
  {
    "id": 1,
    "title": "Team Meeting",
    "description": "Weekly team sync",
    "date": "2024-01-15"
  },
  {
    "id": 2,
    "title": "Doctor Appointment",
    "description": "Annual checkup",
    "date": "2024-01-20"
  }
]
```

## Validation

### Date Validation
- Enforces YYYY-MM-DD format
- Validates actual date existence (no February 30th)
- User-friendly error messages

### Event Validation
- Title cannot be empty
- Date must be valid
- Automatic ID assignment for new events

## Error Handling

- **Invalid Date Format**: Clear error messages with format examples
- **Missing Events**: Graceful handling of non-existent event IDs
- **File System**: Automatic directory and file creation
- **JSON Parsing**: Recovery from corrupted JSON files

## Requirements Met

- **Add/Remove/Edit Events**: Full CRUD operations  
- **Date-Specific Views**: Events filtered by specific dates  
- **Monthly Views**: Complete month event listings  
- **Calendar Grid**: Month view with event indicators  
- **File-Based ORM**: JSON persistence with ORM pattern  
- **Data Fields**: ID, title, description, date (YYYY-MM-DD)  
- **Validation**: Comprehensive date and input validation  

## Dependencies

- Ruby >= 2.7.0
- JSON gem (built-in)
- Date gem (built-in)

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is open source and available under the MIT License. 