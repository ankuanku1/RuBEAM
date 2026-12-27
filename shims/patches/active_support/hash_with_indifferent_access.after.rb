
# RuBEAM: Rails copies one by building an empty one and adding every pair. A copy
# is what a value is here already: Hash#dup has the pairs, the default and its proc.
# (A subclass may have an `initialize` of its own: Rails' way.)
module ActiveSupport
  class HashWithIndifferentAccess
    def dup
      return super if instance_of?(HashWithIndifferentAccess)

      copy_defaults(self.class.new(self))
    end
  end
end
