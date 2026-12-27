# a String subclass (Rails' SafeBuffer is one) where core methods take a String
class Safe < String; end
S = Safe.new("a")
t = ->(name, &b) { puts "#{name}: #{begin; b.call.inspect; rescue Exception => e; "#{e.class} #{e.message[0, 60].tr("
", " ")}"; end}" }
t.call(%q{Regexp.union(S, "x")}) { Regexp.union(S, "x") }
t.call(%q{"zz".sub("z", S)}) { "zz".sub("z", S) }
t.call(%q{"a b".tr(S,"b")}) { "a b".tr(S,"b") }
t.call(%q{"x".concat(S)}) { "x".concat(S) }
t.call(%q{"x".prepend(S)}) { "x".prepend(S) }
t.call(%q{"aXb".split(S)}) { "aXb".split(S) }
t.call(%q{"ab".include?(S)}) { "ab".include?(S) }
t.call(%q{"ab".start_with?(S)}) { "ab".start_with?(S) }
t.call(%q{"ab".index(S)}) { "ab".index(S) }
t.call(%q{"ab".casecmp?(S)}) { "ab".casecmp?(S) }
t.call(%q{"ab".delete(S)}) { "ab".delete(S) }
t.call(%q{"ab".count(S)}) { "ab".count(S) }
t.call(%q{"x".insert(0,S)}) { "x".insert(0,S) }
t.call(%q{["a",S].join(S)}) { ["a",S].join(S) }
t.call(%q{"ab".center(5,S)}) { "ab".center(5,S) }
t.call(%q{"x".ljust(3,S)}) { "x".ljust(3,S) }
t.call(%q{"ab".partition(S)}) { "ab".partition(S) }
t.call(%q{"ab".unpack(S)}) { "ab".unpack(S) }
t.call(%q{"x".encode(S)}) { "x".encode(S) }
t.call(%q{format("%5s",S)}) { format("%5s",S) }
t.call(%q{format("%s",S)}) { format("%s",S) }
t.call(%q{S % []}) { S % [] }
t.call(%q{[S,"a"].sort}) { [S,"a"].sort }
t.call(%q{1.respond_to?(S)}) { 1.respond_to?(S) }
t.call(%q{1.send(S,2)}) { 1.send(S,2) }
t.call(%q{ENV.fetch(S,1)}) { ENV.fetch(S,1) }
t.call(%q{ENV[S]}) { ENV[S] }
t.call(%q{Time.at(0).utc.strftime(S)}) { Time.at(0).utc.strftime(S) }
t.call(%q{Regexp.escape(S)}) { Regexp.escape(S) }
t.call(%q{Regexp.new(S)}) { Regexp.new(S) }
t.call(%q{"b"=~Regexp.new(S)}) { "b"=~Regexp.new(S) }
t.call(%q{[S].pack("a*")}) { [S].pack("a*") }
t.call(%q{S.to_sym}) { S.to_sym }
t.call(%q{"ab".end_with?(S)}) { "ab".end_with?(S) }
t.call(%q{"ab".delete_prefix(S)}) { "ab".delete_prefix(S) }
t.call(%q{"ab".rjust(4,S)}) { "ab".rjust(4,S) }
t.call(%q{"ab".rindex(S)}) { "ab".rindex(S) }
t.call(%q{"ab".gsub(S,S)}) { "ab".gsub(S,S) }
t.call(%q{"ab".squeeze(S)}) { "ab".squeeze(S) }
t.call(%q{"ab".each_line(S).to_a}) { "ab".each_line(S).to_a }
t.call(%q{"ab"<=>S}) { "ab"<=>S }
t.call(%q{"ab".eql?(S)}) { "ab".eql?(S) }
t.call(%q{"ab".replace(S)}) { "ab".replace(S) }
t.call(%q{"ab".tr_s(S,S)}) { "ab".tr_s(S,S) }
t.call(%q{"ab".rpartition(S)}) { "ab".rpartition(S) }
t.call(%q{"ab"[S]}) { "ab"[S] }
t.call(%q{"ab".byteindex(S)}) { "ab".byteindex(S) }
t.call(%q{"ab".sum}) { "ab".sum }
t.call(%q{{"a"=>1}.key?(S)}) { {"a"=>1}.key?(S) }
t.call(%q{S.hash=="a".hash}) { S.hash=="a".hash }
t.call(%q{["a"].include?(S)}) { ["a"].include?(S) }
t.call(%q{["a"].index(S)}) { ["a"].index(S) }
t.call(%q{[S].uniq+["a"]}) { [S].uniq+["a"] }
t.call(%q{"a"===S}) { "a"===S }
t.call(%q{S==="a"}) { S==="a" }
t.call(%q{case S when "a" then 1 end}) { case S when "a" then 1 end }
t.call(%q{"%s" % S}) { "%s" % S }
t.call(%q{"%s" % [S]}) { "%s" % [S] }
t.call(%q{"ab".chomp(S)}) { "ab".chomp(S) }
t.call(%q{"ab".ljust(5,S)}) { "ab".ljust(5,S) }
t.call(%q{"ab".upto(S).to_a.size}) { "ab".upto(S).to_a.size }
t.call(%q{"ab".scan(S)}) { "ab".scan(S) }
t.call(%q{"ab".match?(S)}) { "ab".match?(S) }
t.call(%q{"ab".match(S).to_a}) { "ab".match(S).to_a }
t.call(%q{"ab".slice(S)}) { "ab".slice(S) }
t.call(%q{"ab".byteslice(0,1)}) { "ab".byteslice(0,1) }
t.call(%q{"ab".then{S}}) { "ab".then{S} }
t.call(%q{Symbol===S.to_sym}) { Symbol===S.to_sym }
t.call(%q{Comparable===S}) { Comparable===S }
t.call(%q{S.is_a?(String)}) { S.is_a?(String) }
t.call(%q{S.unpack("a")}) { S.unpack("a") }
t.call(%q{S+S}) { S+S }
t.call(%q{S*2}) { S*2 }
t.call(%q{S.frozen?}) { S.frozen? }
t.call(%q{"ab".encode("UTF-8", undef: :replace, replace: S)}) { "ab".encode("UTF-8", undef: :replace, replace: S) }
t.call(%q{Dir.exist?(S)}) { Dir.exist?(S) }
t.call(%q{File.join(S,S)}) { File.join(S,S) }
t.call(%q{File.dirname(S)}) { File.dirname(S) }
t.call(%q{"a".to_i(16)}) { "a".to_i(16) }
t.call(%q{S.instance_variable_get("@a")}) { S.instance_variable_get("@a") }
t.call(%q{"ab".casecmp(S)}) { "ab".casecmp(S) }
t.call(%q{"a".ord}) { "a".ord }
t.call(%q{Encoding.find("UTF-8").name}) { Encoding.find("UTF-8").name }
t.call(%q{"ab".start_with?("z",S)}) { "ab".start_with?("z",S) }
p "ab".match?("a")
p "ab".scan("a")
p "ab".match("a").to_a
x = "a"
p "ab".match?(x), "ab".scan(x), "a.b".scan("."), "a+b".match?("a+b")
p "ab
cd".each_line("b").to_a
p "a,b,c".each_line(",", chomp: true).to_a

require "digest"
require "zlib"
require "strscan"
# (as SafeBuffer: its to_s is itself)
class Own < String
  def to_s = self
end
o = Own.new("a")
p Digest::SHA256.hexdigest(o), Zlib.gunzip(Zlib.gzip(o)), StringScanner.new(o).scan(/a/), [o].pack("m0")
