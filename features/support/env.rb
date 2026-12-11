ENV["RAILS_ENV"] = "test"
if ENV["COVERAGE"] == "1"
  require "simplecov"
  SimpleCov.command_name "Cucumber"
end

require "cucumber/rails"
require "database_cleaner/active_record"

DatabaseCleaner.strategy = :transaction
