# a class with no name made to try a module on
module Helps
  def tags = %w[a b]
end
module Deep
  module More
    def more = tags.size
  end
  class Tries
    def go = Class.new.include(Helps, More).new.more
  end
end
class Named
  def tags = ["named"]
  def x = 1
end
d = Class.new.include(Helps).new
p d.tags, d.is_a?(Helps), d.class.name, d.class.to_s.start_with?("#<Class:0x")
p Deep::Tries.new.go, Class.new(Named).include(Deep::More).new.x
