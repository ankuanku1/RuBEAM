# signed ids are signed with Active Record's own options (SHA-256, safe in a URL),
# which its railtie adds to the application's verifiers after it was given them; and
# the settings a request starts with are made once
require "rails"
require "action_controller/railtie"
require "active_record/railtie"

class SignApp < Rails::Application
  config.eager_load = false
  config.enable_reloading = false
  config.logger = Logger.new(IO::NULL)
  config.secret_key_base = "x" * 64
  config.active_record.maintain_test_schema = false
  config.filter_parameters += [:password, /secret/]
end

ENV["DATABASE_URL"] = "sqlite3::memory:"
Rails.application.initialize!
Rails.application.routes.draw { get "/echo" => "echo#show" }

ActiveRecord::Base.establish_connection("sqlite3::memory:")
ActiveRecord::Schema.verbose = false
ActiveRecord::Schema.define { create_table(:people) { |t| t.string :name } }
class Person < ActiveRecord::Base
  generates_token_for(:login) { name }
end

class EchoController < ActionController::Base
  def show = render(plain: [request.filtered_parameters.except("controller", "action"), request.env["action_dispatch.cookies_serializer"], request.env["action_dispatch.show_exceptions"]].inspect)
end

ann = Person.create!(name: "Ann")
id = ann.signed_id(purpose: :avatar)
puts id
p Person.find_signed(id, purpose: :avatar)&.name, Person.find_signed(id), Person.find_signed(id.sub("a", "b"), purpose: :avatar)
token = ann.generate_token_for(:login)
p token[/--(\h+)\z/, 1]&.size, Person.find_by_token_for(:login, token)&.name
p Rails.application.message_verifiers["other"].verified(Rails.application.message_verifier("other").generate("x"))

2.times do |i|
  _, _, body = Thread.new { Rails.application.call(Rack::MockRequest.env_for("/echo?password=a&my_secret=b&n=#{i}", "HTTP_HOST" => "localhost")) }.value
  puts body.each.to_a.join
end
p Rails.application.env_config.equal?(Rails.application.env_config), Rails.application.env_config.size > 25
begin
  Rails.application.message_verifiers.rotate(digest: "SHA1")
rescue => e
  puts e.message.lines.first
end
