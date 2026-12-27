# What a controller lends its views (helper_method): Rails' own concerns'
# (a form's authenticity token, the content security policy), an application's
# concern's, and what a view without a controller has of them.
require "action_controller"

module SignedIn
  extend ActiveSupport::Concern

  included do
    helper_method :signed_in?, :greeting
    before_action { @seen = true }
  end

  private
    def signed_in? = params[:user].present?
    def greeting(name, punctuation: ".") = "Hello #{name}#{punctuation}"
end

class NotesController < ActionController::Base
  include SignedIn
  self.request_forgery_protection_token = :authenticity_token
  protect_from_forgery with: :exception
  self.allow_forgery_protection = true

  def index
    render inline: <<~ERB
      <%= signed_in? %> <%= greeting("you", punctuation: "!") %>
      <%= form_with(url: "/notes") { |f| f.text_field(:title) } %>
      <%= button_to "Delete", "/notes/1", method: :delete %>
      <%= csrf_meta_tags %>
      <%= csp_meta_tag.inspect %> <%= content_security_policy?.inspect %>
      <%= form_with(url: "/search", method: :get) { "" } %>
    ERB
  end
end

class OpenController < ActionController::Base
  self.allow_forgery_protection = false

  def index
    render inline: "<%= form_with(url: '/notes') { '' } %> <%= csrf_meta_tags.inspect %>"
  end
end

# (tokens differ each time)
def show(controller, query = {})
  env = Rack::MockRequest.env_for("/", params: query)
  env["rack.session"] = {}
  _, _, body = controller.action(:index).call(env)
  text = +""
  body.each { |s| text << s }
  puts text.gsub(/(value|content)="[\w-]{60,}"/, '\1="TOKEN"')
end

show(NotesController, user: 1)
show(NotesController)
show(OpenController)

view = ActionView::Base.empty
view.output_buffer = ActionView::OutputBuffer.new
puts view.form_with(url: "/x") { "" }
