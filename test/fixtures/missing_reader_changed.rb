# an answer of method_missing that changes itself: there is no writer to give it back to
class Q
  def initialize(n) = @n = n
  def to_sql = @sql ||= "sql #{@n}"
end
class Dyn
  def method_missing(name, *args)
    return super unless name.to_s.start_with?("not_") && !name.to_s.end_with?("=")
    Q.new(name)
  end
  def respond_to_missing?(n, p = false) = n.to_s.start_with?("not_")
  def made = Q.new("made")
end
class Top
  def self.all = Dyn.new
end
d = Dyn.new
p d.made.to_sql, Top.all.made.to_sql
p d.not_a.to_sql
p Top.all.not_a.to_sql
puts Top.all.not_a.to_sql, d.not_b.to_sql
begin
  d.other.to_sql
rescue NoMethodError => e
  puts e.message
end
