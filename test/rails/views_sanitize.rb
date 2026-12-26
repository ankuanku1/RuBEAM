# The view helpers over rails-html-sanitizer: `sanitize` with the default lists,
# an app's own, and a call's; strip_tags and strip_links; the lists apps extend
require "action_view"
require "action_view/helpers"

class Page
  include ActionView::Helpers::SanitizeHelper
end
PAGE = Page.new

HTML = [
  "<b onclick='x()'>hi</b> <script>alert(1)</script>",
  "<a href='/ok' title='t' target='_blank' style='color: red' id='i' data-x='1'>link</a>",
  "<a href='javascript:alert(1)'>bad</a><a href=\"java\nscript:alert(1)\">worse</a>",
  "<img src='x.png' alt='a' onerror='x()' width='3'>",
  "<p class='c'>one<br>two &amp; three &lt;b&gt;</p><!-- note --><iframe src='x'></iframe>",
  "<video src='v.mp4' controls></video><mark>m</mark><custom-tag>kept text</custom-tag>",
  "no tags at all",
  ""
]

HTML.each { |html| puts PAGE.sanitize(html).inspect }
puts PAGE.sanitize(HTML[1], tags: %w[a], attributes: %w[id style]).inspect
puts PAGE.sanitize(HTML[5], tags: %w[video], attributes: %w[src controls]).inspect
p PAGE.sanitize(nil), PAGE.sanitize("<b>x</b>").html_safe?
HTML.first(5).each { |html| puts PAGE.strip_tags(html).inspect, PAGE.strip_links(html).inspect }
puts PAGE.sanitize_css("color: red; background: url(javascript:x); width: 3px")

list = Rails::HTML4::SafeListSanitizer
p list.allowed_tags.size, list.allowed_attributes.sort
p Rails::HTML5::SafeListSanitizer.allowed_tags == list.allowed_tags, (Rails::HTML5::SafeListSanitizer.allowed_attributes + %w[controls]).size

list.allowed_attributes = %w[id]
puts PAGE.sanitize(HTML[1]).inspect
