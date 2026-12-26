require "rails"
require "action_controller/railtie"
require "action_mailer/railtie"

class MailApp < Rails::Application
  config.eager_load = false
  config.enable_reloading = false
  config.logger = Logger.new(IO::NULL)
  config.secret_key_base = "x" * 64
  config.hosts.clear
  config.action_mailer.delivery_method = :test
  config.action_mailer.default_url_options = { host: "example.test", protocol: "https" }
  config.action_mailer.default_options = { from: "app@example.test" }
end
