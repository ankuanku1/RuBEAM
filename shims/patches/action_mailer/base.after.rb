# RuBEAM: a mailer is one object for the action, the blocks it runs in, the
# callbacks and the views, as a controller is: `mail` and what callbacks set must
# show in it afterwards (see RuBEAM::Holder).
require "rubeam/holder"
require "action_dispatch"
require "abstract_controller/railties/routes_helpers"

module ActionMailer
  class Base
    include RuBEAM::Holder

    # (what its railtie gives it from a load hook, as for ActionController::Base:
    # see action_controller/base.after.rb)
    include ActionDispatch::Routing::RouteSet::MountedHelpers
    extend AbstractController::Railties::RoutesHelpers::AppRoutes
  end
end
