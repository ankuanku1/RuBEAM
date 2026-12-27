# RuBEAM: a subclass's options read the superclass's as they are when read,
# not as they were when the subclass was made (see InheritableOptions in
# shims/patches/active_support/ordered_options.after.rb).
module AbstractController
  class Base
    class << self
      def inherited(klass) # :nodoc:
        unless klass.instance_variable_defined?(:@abstract)
          klass.instance_variable_set(:@abstract, false)
        end
        klass.config = ActiveSupport::InheritableOptions.new(config, self)
        super
      end
    end
  end
end

# RuBEAM: the kept path is asked for first. Rails asks `anonymous?` first,
# 0.4 us here; an anonymous class never keeps one.
module AbstractController
  class Base
    class << self
      def controller_path
        found = @controller_path
        return found if found

        @controller_path = name.delete_suffix("Controller").underscore.freeze unless anonymous?
      end
    end
  end
end
