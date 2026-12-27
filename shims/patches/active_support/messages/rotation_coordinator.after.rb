# RuBEAM: the application's message verifiers and encryptors are one object, as in
# Ruby: Active Record is given it, and only then its signed ids' options are added to
# it (active_record.configure_message_verifiers). Its copy hadn't them, and ids were
# signed with SHA-1. What it has made for a salt is there for the next request, too.
require "rubeam/shared"

module ActiveSupport
  module Messages
    class RotationCoordinator
      include RuBEAM::Shared
    end
  end
end
