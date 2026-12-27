# a change to what a reader of an element gives (`@parts[i].body << s`) goes back to the element
class MrPart
  attr_accessor :body, :sub
  def initialize(b) = (@body = b; @sub = nil)
  def <<(x)
    @body += x
    self
  end
  def add(x) = @body = @body + x
end
class MrBox
  attr_reader :list
  def initialize = (@list = [MrPart.new("a")]; @h = { k: MrPart.new("h") }; @list[0].sub = MrPart.new("s"))
  def t1(i) = @list[i] << "1"
  def t2(i) = @list[i].add("2")
  def t3 = @h[:k].add("3")
  def t4(i) = @list[i].sub.add("4")
  def t5(i) = @list[i].body << "5"
  def t6(i) = @list[i].sub << "6"
  def all = p(@list[0].body, @list[0].sub&.body, @h[:k].body)
end
x = MrBox.new
begin; x.t1(0); x.all; rescue => e; puts e.message; end
begin; x.t2(0); x.all; rescue => e; puts e.message; end
begin; x.t3; x.all; rescue => e; puts e.message; end
begin; x.t4(0); x.all; rescue => e; puts e.message; end
begin; x.t5(0); x.all; rescue => e; puts e.message; end
begin; x.t6(0); x.all; rescue => e; puts e.message; end
l = [MrPart.new("z".dup)]
l[0].body << "q"
p l[0].body
class MqPart < Struct.new(:body, :name); end
class MqBox
  attr_accessor :list
  attr_reader :ro
  def initialize = (@list = [MqPart.new(+"", "a")]; @one = MqPart.new(+"", "b"); @h = { a: MqPart.new([], "c") }; @ro = [1])
  def a(c) = @one.body << c
  def b(c) = @h[:a].body << c
  def c(c) = @h[:a].body.push(c)
  def d(i, c)
    @list[i].body << c
  end
  def all = [@one, @h, @list]
end
x = MqBox.new
x.a("1")
x.b("2")
x.c("3")
x.d(0, "4")
p x.all
l = [MqPart.new(+"", "z")]
l[0].body << "q"
l.first.body << "r"
p l
x.list[0].body << "5"
p x.list
class MpCol
  class MpPart < Struct.new(:body, :name)
    def get_data
      data = body
      yield data
    end
  end
  class MpBPart < MpPart
    def file? = false
    def close; end
  end
  class MpTPart < MpPart
    def file? = true
    def close = body.close
  end
  include Enumerable
  def initialize = @parts = []
  def each = @parts.each { |x| yield x }
  def head(i, n)
    klass = n == "f" ? MpTPart : MpBPart
    @parts[i] = klass.new(String.new, n)
  end
  def body(i, c) = @parts[i].body << c
end
class MpPr
  def initialize = (@c = MpCol.new; @i = 0)
  def run
    @c.head(@i, "a")
    @c.body(@i, "xx")
    @c.body(@i, "yy")
    @c.each { |x| x.get_data { |d| p d } }
  end
end
MpPr.new.run
class FiPart; attr_accessor :body; def initialize(b) = @body = b; end
l = [FiPart.new("a".dup)]
l.first.body << "r"
p l[0].body
l.last.body = "n".dup
p l[0].body
def change(l) = l.first.body << "x"
change(l)
p l[0].body
n = [["a".dup]]
n.first.first << "b"
n.first << "c"
p n
