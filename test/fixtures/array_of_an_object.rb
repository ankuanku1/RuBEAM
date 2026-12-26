# Array() and a splat ask an object for its elements
class Rel
  def to_ary = [1, 2]
end
class Rel2
  def to_a = [3]
end
class Rel3
  def respond_to_missing?(n, all = false) = n == :to_ary
  def method_missing(n, *) = n == :to_ary ? [9] : super
end
module Del
  def to_ary = [4]
end
class Rel4
  include Del
end
class Rel5 < Rel4; end
def g(users) = Array(users).collect { |u| u }
p Array(Rel.new), Array(Rel2.new), Array(Rel3.new), Array(Rel4.new), g(Rel5.new), Array(nil), Array({ a: 1 }), Array(1..2)
class Bad
  def to_a = "x"
end
class Plain; end
class Nope
  def to_ary = nil
end
class Each
  include Enumerable
  def each
    yield 1
    yield 2
  end
end
begin
  Array(Bad.new)
rescue TypeError => e
  puts e.message
end
S = Struct.new(:a, :b)
p Array(Plain.new).size, Array(Nope.new).size, Array(Each.new), Array(S.new(1, 2)), Array("a"), Array(1), Array([nil])
def rest(*a) = a
p rest(*Rel2.new), rest(*Each.new), [*Rel2.new, 0], rest(*Plain.new).size
a, b = Rel.new
p a, b
[Rel.new].each { |x, y| p x, y }
