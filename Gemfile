source "https://rubygems.org"
git_source(:github) { |repo| "https://github.com/#{repo}.git" }

ruby "3.2.0"

# Rails API mode
gem "rails", "~> 7.1.0"
gem "pg", "~> 1.1"
gem "puma", "~> 6.0"

# Background jobs
gem "sidekiq", "~> 7.0"

# Redis for caching & idempotency
gem "redis", "~> 5.0"

# HTTP client
gem "httparty", "~> 0.21"

# Reduces boot times through caching
gem "bootsnap", require: false

group :development, :test do
  gem "rspec-rails", "~> 6.0"
  gem "factory_bot_rails", "~> 6.2"
  gem "faker", "~> 3.2"
  gem "pry-rails"
  gem "pry-byebug"
end

group :test do
  gem "webmock", "~> 3.19"
  gem "shoulda-matchers", "~> 5.3"
  gem "database_cleaner-active_record", "~> 2.1"
end

group :development do
  gem "rubocop", require: false
  gem "rubocop-rails", require: false
  gem "rubocop-rspec", require: false
end

