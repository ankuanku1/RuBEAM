# a reader is the class's own method: it comes before an included module's
module Tagging
  def object
    @wrapped ||= begin
      object = super
      "wrapped #{object}"
    end
  end
  def show = "shows #{object}"
end
class Base
  include Tagging
  attr_reader :object
  def initialize(o) = @object = o
end
class Field < Base
  def r = "#{show} #{object}"
end
p Base.new(1).object, Field.new(2).r, Base.new(3).show, Base.new(nil).show
# the include after the reader, a writer, a reader after a method, a method after a reader, a prepended module
module Loud
  def name = "loud"
  def name=(v)
    @name = "loud #{v}"
  end
end
class Early
  attr_accessor :name
  include Loud
end
e = Early.new
e.name = "x"
p e.name
class Twice
  attr_writer :name
  include Loud
  def size = 1
  attr_reader :size
  attr_reader :late
  def late = "method"
  def initialize = (@size = 5; @late = 6)
end
t = Twice.new
t.name = "y"
p t.name, t.instance_variable_get(:@name), t.size, t.late
class First
  prepend Loud
  attr_reader :name
end
p First.new.name
class Reopened
  include Loud
  def initialize = @name = "own"
end
class Reopened
  attr_reader :name
end
p Reopened.new.name
