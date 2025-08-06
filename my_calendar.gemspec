Gem::Specification.new do |spec|
  spec.name          = "my_calendar"
  spec.version       = "1.0.0"
  spec.authors       = ["Muhammad Zaeem"]
  spec.email         = ["your.email@example.com"]

  spec.summary       = "A command-line calendar application with ORM functionality"
  spec.description   = "A Ruby-based command line calendar application built with a custom ORM pattern for managing calendar events. Features include adding, editing, deleting events, viewing monthly calendars, and JSON-based data persistence."
  spec.homepage      = "https://github.com/muhammadzaeem/my_calendar"
  spec.license       = "MIT"
  spec.required_ruby_version = ">= 2.7.0"

  spec.files = Dir.glob("lib/**/*") + Dir.glob("bin/*") + %w[
    my_calendar.gemspec
    Gemfile
    README.md
  ]

  spec.bindir        = "bin"
  spec.executables   = ["my_calendar"]
  spec.require_paths = ["lib"]

  spec.add_development_dependency "rspec", "~> 3.11"
  spec.add_development_dependency "rubocop", "~> 1.36"
end 