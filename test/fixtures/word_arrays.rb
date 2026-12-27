# %w and %i: an escaped space belongs to its word; %W and %I interpolate
p %w[a\ b c <font\ color=1> d], %i[a\ b c], %w[x\n \[ \\ y\
z #{x} "q" a[1]], %w[], %w( ), %w(a
  b
	c)
x = "q r"
p %W[a#{x}b c\ d \n e#{1} #{} "s" t[#{%w[u v].join("]")}]], %I[a#{1} b c\ d], %W[a b], %W[]
%w[a\ b c].each { |w| p w }
class Pair
  def initialize = @y = 2
  def words = %W[#@y b#@y]
end
p Pair.new.words
