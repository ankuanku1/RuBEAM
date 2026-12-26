# a class reopened with another nesting: each body finds names in its own scopes
module Out
  module Help; end
end
module Out::Help
  class B
    def z = 1
  end
end
module Out
  LIMIT = 7
  module Naming
    def named = "named"
  end
  module Extra
    def extra = "extra"
  end
  module Pre
    def lim = "pre #{super}"
  end
  class Base; end
  module Help
    class B
      include Naming
      extend Extra
      prepend Pre
      TOP = LIMIT + 1
      def lim = LIMIT
      def base = Base
      def self.l = [LIMIT, TOP]
    end
  end
end
b = Out::Help::B.new
p b.named, Out::Help::B.extra, b.lim, b.base, Out::Help::B.l, b.z, b.is_a?(Out::Naming)
