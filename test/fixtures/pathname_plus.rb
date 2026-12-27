# Pathname#+: what each `..` takes off
require "pathname"
%w[. .. / a a/b ../a /a /a/b ./a a/.. a//b a/].push("").each do |x|
  puts [x.inspect, *["", ".", "..", "/", "/c", "c", "../c", "../../c", "./c", "c/../d", "c/", "../"].map { |y| (Pathname(x) + y).to_s }].join("  ")
end
begin
  Pathname(nil)
rescue TypeError => e
  puts e.message
end
