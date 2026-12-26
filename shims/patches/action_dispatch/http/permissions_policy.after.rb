# RuBEAM: one object, as the content security policy is: blocks fill it in, the
# one given to PermissionsPolicy.new and a controller's.
require "rubeam/holder"

module ActionDispatch # :nodoc:
  class PermissionsPolicy
    include RuBEAM::Holder

    # (the request as the controller left it, as for the content security policy)
    class Middleware
      def call(env)
        left = env["rubeam.left_env"] ||= LeftEnv.new
        response = @app.call(env)
        status, headers, body = response
        return response if policy_present?(headers)

        request = ActionDispatch::Request.new(left.env || env)
        policy = request.permissions_policy
        return response unless policy

        if policy_empty?(policy)
          headers.delete(ActionDispatch::Constants::FEATURE_POLICY)
        else
          headers[ActionDispatch::Constants::FEATURE_POLICY] = policy.build(request.controller_instance)
        end

        [status, headers, body]
      end
    end
  end
end
