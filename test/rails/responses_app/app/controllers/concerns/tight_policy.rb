module TightPolicy
  extend ActiveSupport::Concern

  included do
    content_security_policy do |policy|
      policy.script_src "#{request.base_url}/assets/"
    end
    content_security_policy false, only: :quiet
    content_security_policy_report_only(only: :show) { |policy| policy.img_src :none }
    permissions_policy(only: :show) { |policy| policy.camera :self }
  end

  private
    # (the policy asks the controller)
    def style_origin = "https://styles.example/#{action_name}"
end
