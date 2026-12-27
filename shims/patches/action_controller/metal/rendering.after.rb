
# RuBEAM: most responses have no Vary yet: the request's headers are the whole of
# it, with nothing to split, strip and compare them with.
module ActionController
  module Rendering
    private
      alias_method :__rails_set_vary_header, :_set_vary_header

      def _set_vary_header
        return __rails_set_vary_header if response.headers["Vary"].present?

        response.headers["Vary"] = request.vary_headers.join(", ") if request.should_apply_vary_header?
      end
  end
end
