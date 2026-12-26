# content_for and provide: what a view gives, read by its layout and by itself
require "action_controller"
require "action_view"

module ReloadHelper
  def reload = provide(:head, tag.meta(name: "reload"))
end

class HomeController < ActionController::Base
  self.view_paths = [File.join(__dir__, "content_for_views")]
  layout "application"
  helper ReloadHelper

  def index = nil
end

env = Rack::MockRequest.env_for("/")
status, _, body = HomeController.action(:index).call(env)
puts status, body.each.to_a.join
