# An adapter of the application's own, which only config/cable.yml names
module ActionCable
  module SubscriptionAdapter
    class Notes < Base
      def broadcast(channel, payload) = puts("#{channel}: #{payload}")
    end
  end
end
