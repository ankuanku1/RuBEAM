class L
  class E < L
    def hi = :e
  end
end
class S < L
  class ES < E
  end
end
p S::ES.new.hi, S::ES.superclass
class A
  def initialize = @x = 1
  def self.k = 1
  class << self
    def j = 2
  end
  private
  def h = 2
  public alias_method :reset, :initialize
  N = (methods(false) + instance_methods(false)).sort
end
p A.new.reset, A.public_method_defined?(:reset), A::N
module Init
  def self.included(base)
    base.extend ClassMethods
  end
  module ClassMethods
    def initializer(name) = (@inits ||= []) << name
    def inits = @inits
  end
end
module Boot
  include Init
  initializer :a
end
p Boot.inits
class Reg
  class << self
    attr_accessor :flag
    Reg.flag = :set
  end
end
p Reg.flag
class Q
  def initialize = @a = nil
end
q = Q.new
p q.instance_variable_defined?(:@a), q.instance_variable_defined?("@b")

# a hook that ends by setting something on the class
module Defaults
  NAMES = %w[a b].freeze
  LIMIT = 3

  def self.included(base)
    base.names = NAMES.dup
    base.limit = LIMIT
  end
end

class WithDefaults
  class << self
    attr_accessor :names, :limit
  end
  include Defaults
end
p WithDefaults.names, WithDefaults.limit
