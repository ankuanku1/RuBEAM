# `layout` with only: and except:, inherited, given by a method, and none
require "action_controller"

class LayoutTestController < ActionController::Base
  self.view_paths = [File.join(__dir__, "layout_views")]
  layout "plain"

  def index = render(template: "page")
  def show = render(template: "page")
  def edit = render(template: "page")
end

class OnlyController < LayoutTestController
  layout false, only: :index
end

class ExceptController < LayoutTestController
  layout "fancy", except: %i[index show]
end

class ChildController < ExceptController; end

class AgainController < ExceptController
  layout "fancy"
end

class ImpliedController < LayoutTestController
  layout "fancy", only: "show"
end

class MethodController < LayoutTestController
  layout :chosen, except: :edit

  private
    def chosen = action_name == "show" ? "fancy" : false
end

class ProcController < LayoutTestController
  layout ->(c) { c.action_name == "index" ? "fancy" : nil }, only: [:index, :edit]
end

[LayoutTestController, OnlyController, ExceptController, ChildController, AgainController, ImpliedController, MethodController, ProcController].each do |controller|
  bodies = %i[index show edit].map { |action| controller.action(action).call(Rack::MockRequest.env_for("/"))[2].each.to_a.join }
  puts "#{controller}: #{bodies.join(" | ")}"
end
