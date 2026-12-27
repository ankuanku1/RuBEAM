# URI::MailTo, and its regexp for email addresses
require "uri"

["a@b.co", "a.b+c@x-y.example.com", "a@localhost", "a b@c.d", "a@-b.c", "@b.c", "a@b..c", "", "a@b.co\n"].each { |s| p [s, URI::MailTo::EMAIL_REGEXP.match?(s)] }

m = URI.parse("mailto:joe@example.com?subject=Hi%20you&cc=ann@example.com")
p m.class, m.scheme, m.to, m.headers, m.to_s, m.opaque, m.host, m.to_mailtext
p URI("mailto:?subject=x").headers, URI("mailto:a@b.c,d@e.f").to
m.to = "bob@example.com"
m.headers = "a=b"
puts m

puts URI::MailTo.build(["joe@example.com", "subject=Ruby"]), URI::MailTo.build(["j@e.com", [["Subject", "Ruby"], ["Cc", "jack@example.com"]]]),
     URI::MailTo.build(to: "l@example.com", headers: [["subject", "subscribe"]]), URI::MailTo.build(to: ["a@b.c", "d@e.f"])

[-> { URI.parse("mailto:nobody") }, -> { URI::MailTo.build(["a@b@c", nil]) }, -> { URI::MailTo.build(["a@b", "nothing"]) },
 -> { URI::MailTo.build(["a@-b", nil]) }].each do |f|
  f.call
rescue URI::InvalidComponentError => e
  puts e.message
end
p URI.scheme_list.key?("MAILTO")
