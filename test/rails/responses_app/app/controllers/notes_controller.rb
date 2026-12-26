class NotesController < ApplicationController
  allow_anyone only: :new

  def index
    Rails.logger.warn "index"
    render plain: "notes"
  end

  def show = render(inline: "<%= action_cable_meta_tag %> <%= csp_meta_tag %> <%= content_security_policy?.present? %>")
  def quiet = render(plain: "quiet")

  def new
    render inline: <<~ERB
      <%= form_with(url: "/notes") do |form| %><%= form.text_field :title %><%= form.file_field :picture %><% end %>
      <%= form_with(url: "/notes") do |form| %><%= form.fields_for(:cover) { |f| f.file_field(:picture) } %><% end %>
      <%= form_with(url: "/notes") do |form| %><%= form.text_field :title %><% end %>
    ERB
  end
end
