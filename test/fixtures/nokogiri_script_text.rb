# A script's code is CDATA, not text; attributes with no value stay that way
require "nokogiri"
f = Nokogiri::HTML4::DocumentFragment.parse("<input checked disabled value='' x-y data-a=''><video controls src=a></video><script>al<b>(1)</script><style>a{}</style><b>t</b>")
f.css("input").each { |n| p n.attributes.transform_values(&:value), n["checked"], n["x-y"], n["value"] }
puts f.to_html
s = f.at_css("script")
s.children.each { |c| p c.class, c.text?, c.cdata?, c.node_type, c.name }
f.at_css("style").children.each { |c| p c.class, c.text?, c.cdata?, c.name }
f.at_css("b").children.each { |c| p c.class, c.text?, c.cdata?, c.name }
p f.xml?, f.html?, f.document.html?, f.document.xml?, Nokogiri::XML("<a/>").xml?
i = Nokogiri::HTML4::DocumentFragment.parse("<input>").at_css("input"); i["checked"] = "checked"; i["hidden"] = ""; i["a"] = "b"; puts i.to_html
puts Nokogiri::HTML4::Document.parse("<input checked hidden=''>").to_html
p f.xpath(".//script/text()").size, f.xpath(".//text()").map(&:text), f.css("[controls]").size, f.css("[controls=controls]").size
