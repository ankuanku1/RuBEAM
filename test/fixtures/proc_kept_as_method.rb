# a proc made in a class method and kept as a method: self is the class it is called on
module Scopes
  def one(n)
    body = proc { who }
    singleton_class.define_method(n, &body)
  end
  def two(n, x)
    body = if x.is_a?(Integer)
      proc { "#{who} #{x}" }
    else
      proc { |*a, **k| "#{who} #{a} #{k}" }
    end
    body = Pass.it(&body)
    singleton_class.define_method(n, &body)
  end
  def three(n)
    define_singleton_method(n) { who }
  end
  def who = "who #{name}"
end
class Pass
  def self.it(&b) = b
end
class A
  extend Scopes
  one :a
  two :b, 1
  two :c, nil
  three :d
end
class B < A; end
p A.a, B.a, B.b, B.c(1, z: 2), B.d
