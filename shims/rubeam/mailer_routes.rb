# A mailer and its views have the `_url` helpers of the application's routes,
# and not the `_path` ones: Rails includes `routes.url_helpers(false)` in each
# mailer as it's defined and in its class of views. Loaded by RuBEAM.Loader
# with an application that has Action Mailer. (Views are all ActionView::Base's
# here, so those ask what they're rendered for.)
module ActionMailer
  class Base
    include ActionDispatch::Routing::RouteHelpers

    def self._routes = Rails.application.routes
    def _routes = Rails.application.routes
    def _path_helpers? = false

    # (protected in UrlFor: a view asks its mailer, both having UrlFor)
    def optimize_routes_generation?
      _routes.optimize_routes_generation? && ActionDispatch::Routing::RouteSet.optimizable_default_url_options?(default_url_options)
    end

    private
      def _generate_paths_by_default = false
  end
end

module ActionView
  class Base
    def _path_helpers?
      of = controller
      of.nil? || of.class.supports_path?
    end

    private
      def _generate_paths_by_default = _path_helpers?
  end
end
