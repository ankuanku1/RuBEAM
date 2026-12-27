class Look
  attr_accessor :formats
  def initialize = @formats = [1]
end
class C2
  def lookup = @lookup ||= Look.new
  def go = ((lookup).formats = [2]; lookup.formats)
  def go2 = (lookup.formats = [3]; lookup.formats)
end
p C2.new.go, C2.new.go2
a = [1]
(a) << 2
(a).push(3)
p a
