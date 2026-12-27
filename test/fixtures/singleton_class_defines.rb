# methods defined at run time on `mod.singleton_class`, each way there is
module A; end
module B; end
module C; end
module D; end
module F; end
def one(m, v) = m.singleton_class.define_method(:x) { v }
def two(m, v) = m.singleton_class.class_eval { define_method(:x) { v } }
def three(m, v) = m.singleton_class.instance_eval { define_method(:x) { v } }
def four(m, v) = m.singleton_class.class_eval("def x; #{v}; end")
def five(m, v) = m.singleton_class.instance_eval { class_eval "def x; #{v}; end" }
one(A, 5)
p A.x, A.respond_to?(:x)
two(B, 5)
p B.x, B.respond_to?(:x)
three(C, 5)
p C.x, C.respond_to?(:x)
four(D, 5)
p D.x, D.respond_to?(:x)
five(F, 5)
p F.x, F.respond_to?(:x)
class Eng
  def self.isolate(mod, name)
    unless mod.respond_to?(:ns)
      railtie = self
      mod.singleton_class.instance_eval do
        define_method(:ns) { railtie }
        unless mod.respond_to?(:table_name_prefix)
          define_method(:table_name_prefix) { "#{name}_" }
        end
        unless mod.respond_to?(:rel?)
          class_eval "def rel?; true; end", __FILE__, __LINE__
        end
        define_method(:urls) { |inc = true| [name, inc] }
      end
    end
  end
end
module AT; end
module BT
  def self.table_name_prefix = "own_"
end
class E1 < Eng
  isolate AT, "at"
end
class E2 < Eng
  isolate BT, "bt"
end
[AT, BT].each { |m| p m.ns, m.table_name_prefix, m.rel?, m.urls, m.urls(false), m.respond_to?(:table_name_prefix) }
p AT.table_name_prefix
