# `**nil`: a method, block or lambda that takes no keywords.
def try
  yield
rescue ArgumentError => e
  e.message
end

def none(a, **nil) = a
p none(1), try { none(1, x: 2) }

def bare(**nil) = :ok
p bare, try { bare(y: 1) }

# a Hash in braces is a value, and so is one after an optional parameter
def pos(a, b = 0, **nil) = [a, b]
p pos(1), pos(1, { "k" => 2 }), pos({ k: 1 })

def blk(a, **nil, &b) = b.call(a)
p blk(3) { |x| x + 1 }, try { blk(3, z: 1) { |x| x } }

class Box
  def initialize(v, **nil) = @v = v
  def set(v, **nil)
    @v = v
    self
  end
  def v = @v
end
b = Box.new(1)
b.set(5)
p b.v, try { Box.new(1, w: 2) }, try { b.set(1, w: 2) }

opts = {}
p none(4, **opts)

f = ->(x, **nil) { x }
p f.(3), try { f.(3, k: 1) }
p f.parameters, Box.instance_method(:set).parameters, Box.instance_method(:set).arity
