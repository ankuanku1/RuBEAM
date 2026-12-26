# RuBEAM: a policy is an object that blocks fill in: the one given to
# ContentSecurityPolicy.new, and a controller's (`instance_exec(policy, &block)`),
# which gives it to the request after. It's one object, whoever holds it.
require "rubeam/holder"

module ActionDispatch # :nodoc:
  class ContentSecurityPolicy
    include RuBEAM::Holder

    # (the request as the controller left it: the policy it set, the nonce its
    # views have, and itself, whose methods the policy's procs call. See LeftEnv)
    class Middleware
      def call(env)
        left = env["rubeam.left_env"] ||= LeftEnv.new
        response = @app.call(env)
        status, headers, = response
        return response if status == 304 || policy_present?(headers)

        request = ActionDispatch::Request.new(left.env || env)
        policy = request.content_security_policy
        report_only = request.content_security_policy_report_only

        if report_only.is_a?(ContentSecurityPolicy)
          report_only_policy = report_only
        elsif report_only
          policy, report_only_policy = nil, policy
        end

        if policy || report_only_policy
          nonce = request.content_security_policy_nonce
          nonce_directives = request.content_security_policy_nonce_directives
          context = request.controller_instance || request

          headers[ActionDispatch::Constants::CONTENT_SECURITY_POLICY] = policy.build(context, nonce, nonce_directives) if policy
          headers[ActionDispatch::Constants::CONTENT_SECURITY_POLICY_REPORT_ONLY] = report_only_policy.build(context, nonce, nonce_directives) if report_only_policy
        end

        [status, headers, response[2]]
      end
    end
  end
end
