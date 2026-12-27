# Enumerable#to_h: of what each yields
class P
  include Enumerable
  def initialize(v) = @c = v
  def each(&b) = @c.each(&b)
  alias :to_hash :to_h
end
j = P.new({ "x" => "1", "y" => "2" })
p j.to_h, j.to_hash, j.to_h { |k, v| [k, v * 2] }, P.new([[1, 2]]).to_h
class Plain
  def initialize = @a = 1
end
begin
  Plain.new.to_h
rescue NoMethodError => e
  puts e.message
end
S = Struct.new(:a, :b)
p S.new(1, 2).to_h, S.new(1, 2).to_h { |k, v| [k.to_s, v] }
