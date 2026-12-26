# define_method on another class or module: in the block, self is the object
module Maker
  def make(name, v)
    define_method("#{name}!") { change!(name => v) }
    define_method("#{name}_self!") { self.change!(name => v) }
    define_method("#{name}_kw!") { change!(k: v) }
    m = Module.new
    m.define_method("#{name}_mod!") { change!(name => v) }
    include m
  end
  def change!(id = :all, attributes) = "class #{id} #{attributes}"
end
class Rec
  extend Maker
  def change!(attributes) = "record #{attributes}"
  make "a", 1
end
p Rec.new.a!, Rec.new.a_self!, Rec.new.a_kw!, Rec.new.a_mod!
class Rec
  def helper = "helper of #{self.class}"
end
Rec.define_method(:plain) { helper }
Rec.define_method(:given) { |a, b = 2, *c, k: 3, &d| [a, b, c, k, d&.call, helper] }
String.define_method(:shout) { upcase + "!" }
[:x, :y].each { |n| Rec.define_method(n) { "#{n} #{helper}" } }
p Rec.new.plain, Rec.new.given(1), Rec.new.given(1, 5, 6, k: 7) { 8 }, "hi".shout, Rec.new.x, Rec.new.y
