# A library that wraps another's methods, and forgets that one is called from outside
class Connection
  def open = "open"
  def close = "close"
  ActiveSupport.run_load_hooks(:connection, self)
end

module Tracing
  module Wrapped
    private
      def open = "traced #{super}"
      def close = "traced #{super}"
  end

  class Railtie < Rails::Railtie
    config.tracing = ActiveSupport::OrderedOptions.new
    config.tracing.level = :low
    config.tracing.writers = ActiveSupport::InheritableOptions.new(log: {})

    # (a gem's engine names a setting, then changes it by that name: Lexxy's)
    initializer "tracing.options" do |app|
      options = app.config.tracing
      unless options.writers.key?(:file)
        options.writers[:file] = { path: "x" }
        options.level = :high
      end
      options.rate ||= 10
    end

    initializer "tracing.connection" do
      ActiveSupport.on_load(:connection) do
        prepend Tracing::Wrapped
      end
    end
  end
end
