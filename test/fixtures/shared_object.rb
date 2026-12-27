# an object a constant holds, with a lock of its own, is one for every thread
class Store
  class Full < StandardError; end
  LIMIT = 100

  def self.instance
    INSTANCE
  end

  def initialize
    @mutex = Mutex.new
    @entries = {}
    @count = 0
    @locks = Array.new(4) { Mutex.new }
    @on_read = ->(k) { @entries[k] }
  end

  attr_reader :count

  def write(key, value)
    @mutex.synchronize do
      return :there if @entries.key?(key)
      raise Full, "full" if @entries.size >= LIMIT
      @entries[key] = [value, value.size]
      @count += 1
    end
  end

  def read(key) = @mutex.synchronize { @entries[key]&.first }
  def by_block(key) = @on_read.call(key)

  def add
    @mutex.synchronize do
      n = @count
      sleep 0.001
      @count = n + 1
    end
  end

  def on(key, &block) = @locks[key.hash % @locks.length].synchronize(&block)

  def shift
    @mutex.synchronize do
      while @entries.size > 1
        _, (_, size) = @entries.shift
        @count -= size
      end
    end
    @entries.keys
  end

  def clear
    @mutex.synchronize do
      @entries.clear
      @count = 0
      @extra = @gone = nil
    end
  end

  def twice = @mutex.synchronize { @mutex.synchronize { 1 } }
  def locked? = @mutex.locked?
  def extra = [defined?(@extra), defined?(@never)]

  INSTANCE = new
end

s = Store.instance
p s.write("a", "one"), Store.instance.read("a"), Store::INSTANCE.write("a", "two"), s.read("a"), s.by_block("a")
Thread.new { Store.instance.write("b", "two") }.join
p Store.instance.read("b"), s.count, Store.instance.equal?(s), Store.instance.extra

threads = 8.times.map { Thread.new { 5.times { Store.instance.add } } }
threads.each(&:join)
p Store.instance.count
p Store.instance.on("k") { 3 }

begin
  s.twice
rescue ThreadError => e
  p e.message
end
p s.locked?
begin
  s.write("n", nil)
rescue NoMethodError
  p :no_size
end
p s.locked?, s.shift
s.clear
p Store.instance.read("a"), Store.instance.count, Store.instance.extra

# made by the class of another constant, and one that isn't shared
class Counter
  def initialize(from = 0)
    @lock = Monitor.new
    @n = from
  end
  def up = @lock.synchronize { @lock.synchronize { @n += 1 } }
  def n = @n
end
module Counters
  MAIN = Counter.new(5)
end
4.times.map { Thread.new { Counters::MAIN.up } }.each(&:join)
p Counters::MAIN.n
own = Counter.new
own.up
p own.n, Counters::MAIN.n, Counter.new.n
