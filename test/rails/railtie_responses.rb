# What an application's answers carry besides their pages: the headers its
# middleware, its initializers and its concerns give them.
ENV["RAILS_ENV"] = "test"
require_relative "responses_app/config/environment"
require "rack/mock"

request = Rack::MockRequest.new(Rails.application)
%w[/notes /notes?name=a /notes/1?name=a /notes/new /quiet?name=a /links?name=a].each do |path|
  response = request.get(path, "HTTP_HOST" => "localhost", "HTTP_X_REQUEST_ID" => "id-1")
  puts "== #{path} #{response.status}"
  response.headers.except("x-runtime", "set-cookie", ("etag" if path == "/notes/new")).sort.each { |k, v| puts "#{k}: #{v.inspect}" }
  puts response.body.gsub(/value="[\w-]{60,}"/, 'value="TOKEN"')
end

p request.get("/notes", "HTTP_HOST" => "localhost")["x-request-id"].size
p Rails.application.config.notes.kind, Rails.application.config.notes.kinds.key?(:rich)
p ActionCable.server.pubsub.class
ActionCable.server.broadcast("notes", { a: 1 })
puts Rails.application.middleware.map(&:name)
