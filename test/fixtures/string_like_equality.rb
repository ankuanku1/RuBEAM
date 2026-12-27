# a String and an object that stands for one (it has to_str): the object is asked
class Kind
  def initialize(s) = @s = s
  def to_str = @s
  def to_s = @s
  def ==(o) = o.is_a?(Kind) ? to_s == o.to_s : @s == o
end
class Plain
  def ==(o) = true
end
k = Kind.new("text/plain")
p "text/plain" == k, "text/html" == k, ["text/plain"].include?(k), ["x", "text/plain"].index(k), "text/plain" != k
p "a" == Plain.new, ["a"].include?(Plain.new), "text/plain".eql?(k), "text/plain".equal?(k), "text/plain" === k
p (case k when "text/plain" then 1 else 2 end), ["text/plain"] == [k], ["text/plain"].count(k), ["text/plain", "b"].delete(k), [["text/plain", 1]].assoc(k)
class Named
  def initialize(s) = @s = s
  def ==(o) = @s == o
end
class Shout < String; end
n = Named.new("a")
p "a" == n, n == "a", ["a"].include?(n), "a" == Shout.new("a"), ["a"].include?(Shout.new("a")), Shout.new("a") == "a", "b" == Shout.new("a")
def kind(k) = case k when "text/html", "text/css" then :html when "text/plain" then :text else :other end
p kind(k), kind(n), kind("text/css"), kind(nil), kind(Shout.new("text/plain")), kind({ a: 1 })
x = "text/plain"
p x == k, x != k, x == nil, (case k when x then 1 end)
