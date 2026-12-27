ENV["RB_ONE"] = "1"
p ENV["RB_ONE"], ENV["RB_NONE"], ENV.fetch("RB_ONE"), ENV.fetch("RB_NONE", "d"), ENV.fetch("RB_NONE", nil)
p ENV.fetch("RB_NONE") { |k| k + "!" }, ENV.fetch("RB_ONE") { 5 }, ENV.key?("RB_ONE"), ENV.include?("RB_NONE")
begin
  ENV.fetch("RB_NONE")
rescue KeyError => e
  p e.message
end
n = 0
ENV.fetch("RB_NONE") { n += 1 }
p n, ENV.fetch("RB_ONE", 1 + 1), (ENV["RB_NONE"] || "or").size
ENV.delete("RB_ONE")
p ENV["RB_ONE"], ENV.key?("RB_ONE")
ENV["RB_ONE"] ||= "again"
p ENV["RB_ONE"], Thread.new { ENV["RB_ONE"] }.value
def port = ENV.fetch("RB_PORT", 80).to_i
p port
ENV["RB_PORT"] = "81"
p port
