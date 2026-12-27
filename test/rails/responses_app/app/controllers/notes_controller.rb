class NotesController < ApplicationController
  allow_anyone only: :new

  def index
    Rails.logger.warn "index"
    render plain: "notes"
  end

  def show = render(inline: "<%= action_cable_meta_tag %> <%= csp_meta_tag %> <%= content_security_policy?.present? %>")
  # (`main_app`: the application's routes, as an engine's views ask for them)
  def links
    @from_controller = main_app.note_path(1)
    render inline: "<%= [@from_controller, main_app.notes_url, main_app.note_path(2, a: 1), main_app.respond_to?(:notes_url), main_app.respond_to?(:no_url), respond_to?(:main_app)].inspect %>"
  end

  def quiet = render(plain: "quiet")

  def new
    render inline: <<~ERB
      <%= form_with(url: "/notes") do |form| %><%= form.text_field :title %><%= form.file_field :picture %><% end %>
      <%= form_with(url: "/notes") do |form| %><%= form.fields_for(:cover) { |f| f.file_field(:picture) } %><% end %>
      <%= form_with(url: "/notes") do |form| %><%= form.text_field :title %><% end %>
    ERB
  end
end
