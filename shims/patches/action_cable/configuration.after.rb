# RuBEAM: what `ActiveSupport.on_load(:action_cable) { self.cable = … }` (its
# engine, an application's initializer) runs on: the settings the server's class
# has, read and written there at each call.
module ActionCable
  class Configuration
    class Shared # :nodoc:
      def method_missing(name, *args, &block)
        config = ActionCable::Server::Base.config
        value = config.public_send(name, *args, &block)
        ActionCable::Server::Base.config = config if name.end_with?("=")
        value
      end

      def respond_to_missing?(name, all = false) = ActionCable::Server::Base.config.respond_to?(name, all)
    end

    def rubeam_hook_base = Shared.new
  end
end
