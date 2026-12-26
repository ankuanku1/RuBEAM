module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :require_name
  end

  class_methods do
    def allow_anyone(**options) = skip_before_action(:require_name, **options)
  end

  private
    def require_name
      redirect_to "/notes/new" unless params[:name]
    end
end
