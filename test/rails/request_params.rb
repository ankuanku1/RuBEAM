# Parameters of requests with and without a query, a body and path parameters, copies
# of a HashWithIndifferentAccess, and the Vary header with and without one there
# (shims/patches: action_dispatch/http/request, hash_with_indifferent_access, rendering).
require "action_controller"
require "stringio"

class VaryController < ActionController::Base
  def plain = render(plain: "ok")
  def set
    response.headers["Vary"] = "Origin, accept"
    render(plain: "ok")
  end
  def star
    response.headers["Vary"] = "*"
    render(plain: "ok")
  end
end
VARY = ActionDispatch::Routing::RouteSet.new
VARY.draw do
  get "/plain", to: "vary#plain"
  get "/set", to: "vary#set"
  get "/star", to: "vary#star"
end

def r(q, path = { controller: "a", action: "b", id: "é", h: { x: [1, { y: 2 }] } }, m: "GET", body: "", type: nil)
  e = { "REQUEST_METHOD" => m, "PATH_INFO" => "/", "QUERY_STRING" => q, "rack.input" => StringIO.new(body), "CONTENT_LENGTH" => body.bytesize.to_s }
  e["CONTENT_TYPE"] = type if type
  e["action_dispatch.request.path_parameters"] = path
  ActionDispatch::Request.new(e)
end
[r(""), r(nil), r("a=1&b[c]=2"), r("id=9"), r("", nil), r("", m: "POST", body: "p=1&id=4", type: "application/x-www-form-urlencoded"), r("z=1", m: "POST", body: "p=1", type: "application/x-www-form-urlencoded")].each do |q|
  p q.parameters, q.params, q.params.class, q.GET, q.GET.class, q.query_parameters, q.request_parameters
  p q.params[:id], q.params["h"].class, q.filtered_parameters
end
h = ActiveSupport::HashWithIndifferentAccess.new(a: 1, "b" => { c: 2 })
h.default = 7
d = h.dup
d[:z] = 1
p h, d, d[:nope], d.class, d.merge(q: 3), h.freeze.dup.frozen?, h.dup[:b][:c]
w = ActiveSupport::HashWithIndifferentAccess.new { |hash, k| k.to_s * 2 }
p w.dup[:ab], w.dup.default_proc.nil?
class Sub < ActiveSupport::HashWithIndifferentAccess; end
p Sub.new(a: 1).dup.class, Sub.new(a: 1).merge(b: 2)

%w[/plain /set /star /plain?format=html].each do |u|
  [{}, { "HTTP_X_REQUESTED_WITH" => "XMLHttpRequest" }].each do |more|
    path, q = u.split("?")
    env = { "REQUEST_METHOD" => "GET", "PATH_INFO" => path, "QUERY_STRING" => q.to_s, "SCRIPT_NAME" => "", "HTTP_HOST" => "x.test", "SERVER_NAME" => "x.test", "SERVER_PORT" => "80", "rack.url_scheme" => "http", "rack.input" => StringIO.new("") }
    status, headers, = VARY.call(env.merge(more))
    p [u, more.size, status, headers["vary"]]
  end
end
