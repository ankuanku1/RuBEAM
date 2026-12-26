# a constant's object with methods of its own
class Wrap
  Null = Object.new
  def Null.complete! = "null done"
  def Null.run!(x = 1)
    "null run #{x}"
  end
  def complete! = "done"
  def self.get(x) = x ? Null : new
end
p Wrap::Null.complete!, Wrap.get(true).complete!, Wrap.get(false).complete!, Wrap.get(true).run!(3)
p Wrap::Null.respond_to?(:run!), Wrap::Null.class, Wrap::Null == Wrap.get(true)

# (constants are looked up where the method is written)
module Tools
  LIMIT = 4
  class Box
    def initialize(n = 0) = @n = n
    def show = "box #{@n}"
  end
  BIG = Box.new(9)
  def BIG.show = "big " + super + " of #{LIMIT}"
  BIG.freeze
end
p Tools::BIG.show, Tools::Box.new.show, Tools::BIG.is_a?(Tools::Box), Tools::BIG.class
