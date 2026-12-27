# Rails' sanitizers on Nokogiri::HTML5, given markup made to get past one
require "action_view"
require "action_view/helpers"

X = [
 "<script>alert(1)</script>ok", "<img src=x onerror=alert(1)>", "<a href='java\nscript:alert(1)'>x</a>", "<a href=\"&#106;avascript:alert(1)\">x</a>", "<a href=' javascript:x'>x</a>",
 "<svg><style><img src=x onerror=alert(1)></style></svg>", "<math><mtext><table><mglyph><style><!--</style><img title=\"--&gt;&lt;img src=1 onerror=alert(1)&gt;\">",
 "<noscript><p title=\"</noscript><img src=x onerror=alert(1)>\">", "<svg></p><style><a id=\"</style><img src=1 onerror=alert(1)>\">",
 "<form><math><mtext></form><form><mglyph><style></math><img src onerror=alert(1)>", "<select><template><style><!--</style><a rel=\"--></style></template></select><img id=x onerror=alert(1)>\">",
 "<select<style/>W<xmp<script>alert(1)</script>", "<svg><a xlink:href=\"javascript:alert(1)\">x</a></svg>", "<svg><use href=\"data:image/svg+xml,x\"/></svg>",
 "<a href=\"data:text/html,x\">x</a>", "<p style=\"background:url(javascript:x);color:red\">x</p>", "<iframe src=x></iframe>y", "<!--><img src=x onerror=alert(1)>-->", "<![CDATA[<img src=x onerror=alert(1)>]]>",
 "<title>&lt;/title&gt;&lt;img src=x onerror=alert(1)&gt;</title>", "<textarea>&lt;/textarea&gt;&lt;img src=x onerror=alert(1)&gt;</textarea>", "<b><i>x</b>y</i>", "a < b & c > d", "<p>1<p>2", "<strong class=q data-x=1 title='\"<'>k</strong>", "<table><tr><td>x</table>", "<div>a&nbsp;b</div>", "<a href=/x?a=1&b=2>l</a>",
]
W = { none: {}, more: { tags: %w[svg math style mtext mglyph a img p select option textarea template form table tr td noscript title use b i desc foreignObject], attributes: %w[href xlink:href src title style id class] } }
[Rails::HTML5].each do |v|
  puts v.name
  X.each do |x|
    W.each { |k, o| r = begin; v::SafeListSanitizer.new.sanitize(x, **o); rescue => e; "#{e.class} #{e.message}"; end; puts "#{k} #{x[0, 50].inspect} => #{r.inspect}" }
    puts "full #{v::FullSanitizer.new.sanitize(x).inspect} link #{v::LinkSanitizer.new.sanitize(x).inspect}"
  end
end
p Rails::HTML::Sanitizer.best_supported_vendor
