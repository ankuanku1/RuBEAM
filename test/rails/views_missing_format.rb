# an action answers in the formats it has a template for, and in no other
require "action_controller"
require "action_view"
class PostsController < ActionController::Base
  self.view_paths = [File.join(__dir__, "format_views")]
  layout false
  def create = nil
  def show = nil
  def none = nil
end
def go(action, verb, accept, xhr = nil)
  h = { method: verb, "HTTP_ACCEPT" => accept }
  h["HTTP_X_REQUESTED_WITH"] = "XMLHttpRequest" if xhr
  s, hd, b = PostsController.action(action).call(Rack::MockRequest.env_for("/", h))
  p [action, verb, accept, s, hd["content-type"], b.each.to_a.join]
rescue => e
  p [action, verb, accept, e.class, e.message[0, 90]]
end
go(:create, "POST", "text/html")
go(:create, "POST", "text/javascript, text/html")
go(:create, "POST", "text/javascript", true)
go(:create, "GET", "text/html")
go(:show, "GET", "text/html")
go(:show, "GET", "application/json")
go(:none, "POST", "text/html")
go(:none, "GET", "text/html")
