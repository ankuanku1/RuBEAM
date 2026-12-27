class It
  include Enumerable
  def initialize(a) = @a = a
  def each(&b)
    return to_enum(:each) { 2 } unless b
    @a.each(&b)
    self
  end
end
p [1, 2].each_with_object([{}, []]) { |i, (h, k)| k << i; h[i] = 1 }
p It.new([1, 2]).each_with_object([{}, []]) { |i, (h, k)| k << i; h[i] = 1 }
p({ a: 1 }.each_with_object([{}, []]) { |(x, y), (h, k)| k << x; h[x] = y })
p It.new([3]).each_with_index.each_with_object([[], {}]) { |(v, i), (l, h)| l << v; h[i] = v }
p [1, 2, 3].each_with_object([[], [], :more]) { |i, (odd, even)| next odd << i if i.odd?; even << i }
def split(list)
  list.each_with_object([[], 0]) { |i, (kept, _)| kept << i if i > 1 }.first
end
p split([1, 2, 3])
p [1, 2, 3].each_with_object([]) { |i, a| next a << i if i.odd?; a << 0 }
