class ApplicationController < ActionController::Base
  # (the last one's hook runs first: a redirect has the version headers too)
  include Authentication, TightPolicy, VersionHeaders
end
