# Constants read by a name made at run time, set at run time, and set again.
module Shop
  LIMIT = 3
  RATES = (1..20).to_h { |i| ["k#{i}", i] }
  class Base; NAME = "base"; end
  class Item < Base; end
end

def look(mod, name)
  mod.const_get(name)
rescue NameError => e
  e.message
end

p look(Shop, "LIM" + "IT")
p look(Shop::Item, "na".upcase + "ME")
p look(Shop, "NoSuch" + "Constant#{1 + 1}")
p Shop.const_defined?("LIMIT"), Shop.const_defined?("Never" + "Set")

Shop.const_set("ADDED" + "_LATER", [1, 2])
p look(Shop, "ADDED_LATER")
p Shop.const_defined?("ADDED_LATER")

# a large Hash has an index beside it: gone with the old value
p Shop::RATES["k7"], Shop::RATES.fetch("k20")
$stderr = File.open(File::NULL, "w") if defined?(RUBY_ENGINE) && RUBY_ENGINE == "ruby"
Shop.const_set(:RATES, (1..20).to_h { |i| ["k#{i}", i * 100] })
p Shop::RATES["k7"], Shop::RATES.fetch("k20"), Shop::RATES.key?("k21")
