# frozen_string_literal: true

require_relative "boot"
require "rails/all"

Bundler.require(*Rails.groups)

module ClimbSimulations
  class Application < Rails::Application
    config.load_defaults 7.1
    config.api_only = true

    # Active Job adapter
    config.active_job.queue_adapter = :sidekiq

    # Redis configuration
    config.cache_store = :redis_cache_store, { url: ENV.fetch("REDIS_URL", "redis://localhost:6379/0") }
  end
end

