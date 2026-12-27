class Work
  def initialize(x) = @x = x
  def perform = @x * 2
  def add(y) = @x + y
end
p Thread.new(Work.new(3), &:perform).value
double = ->(x) { x * 2 }
p Thread.new(4, &double).value
p Thread.new(5, &Work.new(1).method(:add)).value
p Thread.new { 6 }.value, Thread.new([7, 8]) { |a, b| [a, b] }.value
