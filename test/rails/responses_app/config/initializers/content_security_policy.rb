unless ENV["NO_POLICY"] == "true"
  Rails.application.configure do
    config.content_security_policy do |policy|
      policy.script_src :self
      policy.object_src :none
      policy.base_uri :self
      policy.style_src :self, -> { style_origin }
    end
    config.content_security_policy_nonce_generator = ->(request) { "nonce-for-#{request.path}" }
    config.content_security_policy_nonce_directives = %w[script-src]
    config.permissions_policy do |policy|
      policy.camera :none
      policy.fullscreen :self
    end
  end
end
