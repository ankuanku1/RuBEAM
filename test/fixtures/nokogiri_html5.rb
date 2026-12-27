# Nokogiri::HTML5: trees, namespaces, serialization, limits and editing (gumbo there, lexbor here)
require "nokogiri"
def t(n)
  case
  when n.text? then n.text
  when n.cdata? then [:cdata, n.text]
  when n.comment? then [:comment, n.text]
  when n.element? then [n.name, n.namespace&.href.to_s[/[^\/]*$/], n.attribute_nodes.map { |a| [a.namespace&.prefix, a.name, a.value] }, n.children.map { t(_1) }]
  else n.class
  end
end
["<p>a<b>b<i>c</b>d</i>", "<table>x<b>y</b><tr><td>1", "<tr><td>1</td></tr>", "<template><p>in</p></template>", "<svg viewBox='0 0 1 1' xlink:href='#a'><foreignobject><p>x</p></foreignobject><title><b>q</b></title></svg>", "<!-- c --><!x><?php a ?>", "a &amp; &lt; &nbsp; &notit; &#0;", "<a href=1 HREF=2 b>x</a>", "<body class=q>z</body>", "<noscript><p>n</p></noscript>", "<textarea>\n\n<b>x</textarea>","<pre>\nq</pre>", "<script>a<b</script>", "x\0y\r\nz", "<math><mtext><table><mglyph><style><!--</style><input>q", "<math><mtext><mglyph><style>a&lt;<!--</style>q",
  "<math><annotation-xml><svg><title><b>x</b></title></svg></annotation-xml><annotation-xml encoding=text/html><p>y</p></annotation-xml></math>"].each do |s|
  f = Nokogiri::HTML5.fragment(s)
  puts s.inspect, "  F #{f.children.map { t(_1) }.inspect}", "  S #{f.to_s.inspect}"
  d = Nokogiri::HTML5(s)
  puts "  D #{d.children.map { t(_1) }.inspect}", "  S #{d.to_s.inspect}"
end
H=Nokogiri::HTML5
def H(*a)=Nokogiri::HTML5(*a)
def e
  x = yield
  x.is_a?(String) ? x : x.class
rescue => err
end

[397,398,399,400,401].each { |n| p [n, e { H.fragment("<i>"*n); 1 }, e { H("<i>"*n) ;1 }] }
[397,398,399,400,401].each { |n| p [n, e { H("<div>"*n) ;1 }] }
["<!DOCTYPE html>x", " <!-- a --><!doctype HTML><!-- b -->x", '<!DOCTYPE html PUBLIC "-//W3C//DTD HTML 4.01//EN" "http://www.w3.org/TR/html4/strict.dtd">x', "x<!DOCTYPE html>"].each { |s| d = H(s); p d.to_s, d.children.map(&:class), 1 }
f = H.fragment("<p title='a&amp;b\"<>&nbsp;'>x&nbsp;<!-- q --><br/>y<input checked></p><svg xmlns:xlink='x' xmlns='q'><a xlink:href=1 xml:lang=e>s</a></svg><table><tr><td>1")
p f.to_s, f.to_html, f.inner_html, f.at_css("p").inner_html, f.at_css("svg").to_s
p f.at_css("svg a").attribute_nodes.map { |a| [a.name, a.node_name, a.namespace&.prefix, a.namespace&.href, a.value] }, f.at_css("svg a")["xlink:href"], f.at_css("svg a")["href"], f.at_css("svg a").attributes.keys, f.at_css("svg a").to_h
pn = f.at_css("p"); pn.inner_html = "<b>1<li>2"; p f.at_css("p").to_s
p e { f.at_css("td").add_child("<i>z"); f.at_css("table").to_s }
p e { f.at_css("td").inner_html = "<td>q"; f.at_css("table").to_s }
p e { f.at_css("td").first_element_child; f.at_css("td").children.first.replace("<u>r</u>t"); f.at_css("table").to_s }
p H.fragment("<td>1", context: "div").to_s
p f.class, f.document.class, f.document.class.superclass, H("x").at_css("body").children.first.class
d = H("<p>a</p>"); p d.fragment("<b>q").class, d.fragment("<b>q").to_s, d.title, d.encoding, d.errors.class, f.errors.class, d.html?, d.type, f.type, d.root.name, d.dup.to_s, d.dup.class
p H.parse("<p>x").to_s, H::Document.parse("<p>x", nil, "UTF-8").to_s, H::DocumentFragment.parse("<p>x").to_html
p H.fragment("<style>a<b&amp;</style><xmp>a<b</xmp><iframe><p></iframe><noembed>&lt;</noembed><plaintext>x<y>").to_s
p H.fragment("<image src=x><isindex><keygen>q<col><frame><param>").to_s
p H.fragment(nil).to_s, H.fragment("").to_s, H("").to_s
