require "bundler/setup"
Bundler.require(:default)
require "minitest/autorun"

logger = ActiveSupport::Logger.new(ENV["VERBOSE"] ? STDOUT : nil)

frameworks = [:action_controller]

if defined?(Mongoid)
  require_relative "support/mongoid"
else
  frameworks << :active_record
end

Combustion.path = "test/internal"
Combustion.initialize!(*frameworks) do
  config.load_defaults Rails::VERSION::STRING.to_f
  config.active_record.logger = logger unless defined?(Mongoid)
  # raises error
  config.action_dispatch.show_exceptions = :none
end

# https://github.com/rails/rails/issues/54595
if RUBY_ENGINE == "jruby" && Rails::VERSION::MAJOR >= 8
  Rails.application.reload_routes_unless_loaded
end
