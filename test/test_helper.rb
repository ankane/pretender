require "bundler/setup"
Bundler.require(:default)
require "minitest/autorun"

frameworks = [:action_controller]

if defined?(Mongoid)
  require_relative "support/mongoid"
else
  frameworks << :active_record
end

Combustion.path = "test/internal"
Combustion.initialize!(*frameworks) do
  config.load_defaults Rails::VERSION::STRING.to_f
end

# https://github.com/rails/rails/issues/54595
if RUBY_ENGINE == "jruby" && Rails::VERSION::MAJOR >= 8
  Rails.application.reload_routes_unless_loaded
end
