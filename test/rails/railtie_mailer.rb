# Action Mailer's railtie: its settings, and the application's routes in mailers
# and their views (`_url` only), beside a controller's (both)
require_relative "mailer_app/config/application"
Rails.application.initialize!

mail = NoteMailer.fresh("Fresh & new")
p mail.from, mail["X-Url"].to_s, mail.parts.map(&:mime_type)
mail.parts.each { |part| puts part.body.to_s }

begin
  NoteMailer.wrong.message
rescue NameError => e
  puts e.class, e.message[/undefined (local variable or )?method 'note_path'/]&.sub("local variable or ", "")
end

{ "GET" => "/notes", "POST" => "/notes" }.each do |verb, path|
  status, headers, body = Rails.application.call(Rack::MockRequest.env_for(path, method: verb))
  puts status, headers["location"].inspect, body.each.to_a.join
end
p ActionMailer::Base.deliveries.map(&:subject), ActionMailer::Base.delivery_method, ActionMailer::Base.default[:from]
