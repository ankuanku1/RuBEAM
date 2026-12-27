# Templates compiled as they're rendered (outside app/views, with declared
# locals, of another handler) are compiled once for all requests: each render
# here is a thread's, as a request is. One that changed is compiled again.
require "action_controller"
require "tmpdir"

DIR = Dir.mktmpdir
at_exit { FileUtils.remove_entry(DIR) }

def template(name, text)
  FileUtils.mkdir_p(File.dirname(File.join(DIR, name)))
  File.write(File.join(DIR, name), text)
end

class KeptController < ActionController::Base
  self.view_paths = [DIR]
end

def show(name, **assigns)
  2.times do
    puts Thread.new {
      begin
        KeptController.render(name, assigns: assigns, layout: false, formats: [:html, :xml])
      rescue ActionView::Template::Error => e
        "#{e.class}: #{e.message.lines.first.to_s.sub(/ for .*/, "").strip}"
      end
    }.value
  end
end

def clear = ActionView::LookupContext::DetailsKey.clear
def say_with(handler) = ActionView::Template.register_template_handler(:say, handler)
def annotate(on) = ActionView::Base.annotate_rendered_view_with_filenames = on

puts "-- plain, with other locals each time"
template "kept/page.html.erb", "<%= render 'kept/part', a: 1 %>|<%= render 'kept/part', b: 2 %>|<%= @title %>\n"
template "kept/_part.html.erb", "<%= local_assigns.inspect.size %> <%= local_assigns.key?(:a) ? a : b %>"
show "kept/page", title: "<1>"

puts "-- declared locals"
template "kept/strict.html.erb", "<%= render 'kept/box', title: @title %><%= render 'kept/box', title: 'b', color: 'blue' %>\n"
template "kept/_box.html.erb", "<%# locals: (title:, color: 'red') -%>\n[<%= title %> <%= color %>]"
show "kept/strict", title: "<1>"

puts "-- a collection: its counter and iteration are left out of declared locals"
template "kept/list.html.erb", "<%= render partial: 'kept/item', collection: [1, 2, 3], locals: { unit: 'kg' } %>\n"
template "kept/_item.html.erb", "<%# locals: (item:, unit:) -%>\n(<%= item %> <%= unit %>)"
show "kept/list"

puts "-- none taken, and one missing"
template "kept/none.html.erb", "<%= render 'kept/nolocals', x: 1 %>"
template "kept/_nolocals.html.erb", "<%# locals: () -%>\nnever"
show "kept/none"
template "kept/missing.html.erb", "<%= render 'kept/box' %>"
show "kept/missing"

puts "-- builder, and a partial with a block"
template "kept/feed.xml.builder", "xml.notes { @notes.each { |n| xml.note(n) } }\n"
show "kept/feed", notes: %w(a <b>)
template "kept/wrapped.html.erb", "<%= render('kept/frame', w: 1) { %>in<% } %>\n"
template "kept/_frame.html.erb", "<<%= w %>><%= yield %></>"
show "kept/wrapped"

puts "-- changed files, once the cache is cleared"
template "kept/_box.html.erb", "<%# locals: (title:, color: 'green', size: 3) -%>\n{<%= title %> <%= color %> <%= size %>}"
clear
show "kept/strict", title: "<2>"
template "kept/_box.html.erb", "no longer declared: <%= title %>;"
clear
show "kept/strict", title: "<3>"

puts "-- the first text again"
template "kept/_box.html.erb", "<%# locals: (title:, color: 'red') -%>\n[<%= title %> <%= color %>]"
clear
show "kept/strict", title: "<4>"

puts "-- another handler for the same file"
class Upcase
  def self.call(_template, source) = "@output_buffer.safe_concat(#{source.upcase.inspect}); @output_buffer"
end
class Reverse
  def self.call(_template, source) = "@output_buffer.safe_concat(#{source.reverse.inspect}); @output_buffer"
end
say_with Upcase
template "kept/said.html.say", "abc"
clear
show "kept/said"
say_with Reverse
clear
show "kept/said"

puts "-- a setting changed"
annotate true
clear
2.times { puts Thread.new { KeptController.render("kept/wrapped", layout: false) }.value.gsub(DIR, "DIR").gsub(%r{[^ ]*/kept/}, "kept/") }
annotate false
clear
show "kept/wrapped"
