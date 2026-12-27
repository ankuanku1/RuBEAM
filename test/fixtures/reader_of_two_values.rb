# a reader that gives its variable's value or another: only the first is stored
# back when the caller changes what it was given
class Attribute
  def initialize(name) = @name = name

  def name
    return @name.split(":").last if @name.include?(":")
    @name
  end

  def full = @name
  def list = @list || [0]
  def list=(l)
    @list = l
  end
end

class Scrubber
  attr_reader :allowed
  def initialize(allowed) = @allowed = allowed

  # (`name` is one that may be changed, going by the other class's)
  def scrub?(name) = !@allowed.include?(name)

  def scrub(attributes)
    attributes.map do |a|
      out = scrub?(a.name)
      [a.name, a.full, out]
    end
  end
end

class Shouter
  def scrub?(name)
    name << "!"
    true
  end
end

p Scrubber.new(%w[k]).scrub([Attribute.new("x:h"), Attribute.new("k")])
a = Attribute.new("plain".dup)
Shouter.new.scrub?(a.name)
p a.name, a.full
b = Attribute.new("q")
b.list = [1]
b.list << 2
p b.list
