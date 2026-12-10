ENV['RAILS_ENV'] = 'test'
require File.expand_path('../../config/environment', __dir__)
require 'cucumber/rails'
require 'database_cleaner/active_record'
DatabaseCleaner.strategy = :transaction
Before { DatabaseCleaner.start }
After { DatabaseCleaner.clean }
