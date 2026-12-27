# A call on an instance variable, or with one as its argument, hands it back
# (its name may mutate): what the call's block, or an argument, set in it
# meanwhile stays. Rack's `fetch_header(name, &block)`, whose block is Rails' `set_header`.
require "rubeam/holder" if RUBY_ENGINE == "rubeam"

# (their `fetch` and `call` change self or an argument, so any may)
class Store
  def initialize = @h = {}
  def fetch(k) = @h[k] ||= yield
end

class Marks
  def call(h) = h[:marked] = true
  def add(h, v) = h[:added] = v
end

class App
  def initialize(req) = @req = req
  def call(env)
    @req.set_header("app", env.key?("a"))
    "called"
  end
end

class Req
  include RuBEAM::Holder if RUBY_ENGINE == "rubeam"
  attr_reader :env

  def initialize(env) = @env = env
  def set_header(k, v) = @env[k] = v
  def fetch_header(name, &block) = @env.fetch(name, &block)

  def formats
    fetch_header("formats") do |k|
      puts "worked out"
      set_header(k, [:html])
    end
  end

  def yielding = @env.fetch(:none) { |k| yield k }
  def safe = @env&.fetch(:none) { |k| yield k }
  def run(app) = app.call(@env)

  def work(k)
    set_header(:worked, k)
    k.to_s
  end

  def index_write(k) = @env[k] = work(k)
  def argument(k) = Marks.new.add(@env, work(k))

  def argument_of_local(k)
    marks = Marks.new
    marks.add(@env, work(k))
  end
end

class Registry
  @all = {}
  class << self
    attr_reader :all
    def note(k) = @all[k] = 1
    def look(k, &block) = @all.fetch(k, &block)
  end
end

p Store.new.fetch(1) { 2 }
h = {}
Marks.new.call(h)
p h

r = Req.new({ "a" => 1 })
p r.formats, r.formats
p r.env

r = Req.new({ "a" => 1 })
p r.run(App.new(r))
p r.env
p r.yielding { |k| r.set_header("yielded", k) }
p r.safe { |k| r.set_header("safe", k) }
p r.env

r = Req.new({})
r.index_write(:x)
p r.env
r = Req.new({})
r.argument(:y)
p r.env
r = Req.new({})
r.argument_of_local(:z)
p r.env

p Registry.look(:q) { |k| Registry.note(k) }
p Registry.all
