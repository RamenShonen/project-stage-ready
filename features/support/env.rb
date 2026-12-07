ENV["RAILS_ENV"] = "test"

require "cucumber/rails"
require "database_cleaner/active_record"

DatabaseCleaner.strategy = :transaction
