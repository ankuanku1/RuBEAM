# a memory store is one object: what's written through one reference, or in
# another thread, is read through every other
require "active_support"
require "active_support/cache"
require "active_support/notifications"

STORE = ActiveSupport::Cache::MemoryStore.new(size: 6_000)

module Cfg
  class << self
    attr_accessor :store
  end
end
Cfg.store = ActiveSupport::Cache.lookup_store(:memory_store)

def store = Cfg.store

p store.equal?(Cfg.store)
store.write("a", [1, { b: "two" }])
Thread.new { Cfg.store.write("c", "x" * 100, expires_in: 60) }.join
p store.read("a"), store.read("c").size, store.exist?("c"), store.read("none")
p store.fetch("a") { :new }, store.fetch("d") { :made }, Cfg.store.read("d")
p store.write_multi("m" => 1, "n" => 2).class, store.read_multi("m", "n", "o"), store.fetch_multi("n", "z") { |k| k * 2 }
p store.increment("count"), store.increment("count", 5), store.decrement("count"), store.read("count")
p store.delete("m"), store.delete("m"), store.read("m")
p store.write("once", 1, unless_exist: true), store.write("once", 2, unless_exist: true), store.read("once")
store.write("old", 1, expires_in: -1)
p store.read("old"), store.delete_matched(/\A[ad]\z/) && store.read("a"), store.read("d"), store.read("n")
s = "text"
store.write("s", s)
s += "!"
p store.read("s"), s
8.times.map { Thread.new { 10.times { store.increment("many") } } }.each(&:join)
p store.read("many")
store.clear
p store.read("n"), store.exist?("s")

# the least recently read go when it's full
10.times { |i| STORE.write("k#{i}", "v" * 400) }
STORE.read("k0")
4.times { |i| STORE.write("l#{i}", "v" * 400) }
p (0..9).map { |i| STORE.exist?("k#{i}") }, (0..3).map { |i| STORE.exist?("l#{i}") }
other = ActiveSupport::Cache::MemoryStore.new
p other.read("l3"), STORE.pruning?
STORE.cleanup
puts STORE.inspect[/entries=\d+, size=\d+/]
