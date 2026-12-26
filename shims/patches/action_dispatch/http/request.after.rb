
# RuBEAM: a request is one object for everybody who holds it (see
# RuBEAM::Holder): the router sets its parameters and script name, and the
# app it goes to reads them. `request.env` is a copy.
require "rubeam/holder"

module ActionDispatch
  class Request
    include RuBEAM::Holder
  end
end

# RuBEAM: a GET or HEAD without a body has no request parameters, but Rails
# finds that out by asking Rack to parse the (empty) form, building the
# parameters from no pairs and looking up the action's param_encoding: about
# 10 us a request. Such a request gets the empty Hash that path gives, directly.
# (Rack's own form keys, rack.request.form_*, aren't set for it.) Anything with
# a body, or another method, goes through Rails.
module ActionDispatch
  class Request
    alias_method :__rails_POST, :POST

    def POST
      if !has_header?("action_dispatch.request.request_parameters") && !has_header?(TRANSFER_ENCODING) &&
          get_header("CONTENT_LENGTH").to_i == 0 && (m = get_header("REQUEST_METHOD")) && (m == "GET" || m == "HEAD")
        self.request_parameters = ActiveSupport::HashWithIndifferentAccess.new
      else
        __rails_POST
      end
    end
    alias :request_parameters :POST
  end
end

# RuBEAM: `env` is a value, so what a controller puts in its request isn't in the
# `env` of the middlewares around it. One that reads something there after the
# call puts one of these in `env` first, and has the controller's from it.
require "rubeam/holder"

module ActionDispatch
  class LeftEnv # :nodoc:
    include RuBEAM::Holder
    attr_accessor :env
  end
end
