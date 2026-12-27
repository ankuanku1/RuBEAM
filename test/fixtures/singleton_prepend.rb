# `class << self; prepend M; end`: M first, super to the class's own, or to what it extends or inherits

module Jobs
  class << self
    def all(*xs) = xs.sum { |x| x + 1 }
  end
  module Own
    def later(x) = "own #{x}"
  end
  extend Own
end
module Late
  def all(*xs)
    big, small = xs.partition { |x| x > 10 }
    r = super(*small)
    [r, big.any? ? super(*big) : nil]
  end
  def later(x) = "late " + super
end
module Jobs
  class << self
    prepend Late
  end
end
p Jobs.all(1, 2, 30), Jobs.later(1)
class K
  def self.make(x) = [x]
end
module Two
  def make(x) = super(x) + [:two]
end
class K
  class << self
    prepend Two
  end
end
class Sub < K; end
p K.make(1), Sub.make(2)
