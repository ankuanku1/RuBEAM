# What a template search finds is kept (LookupContext#find): it follows the
# details, the view paths and the resolvers' caches as they change. And what
# goes with it: layouts through superclasses, view paths inherited, path
# parameters with an invalid encoding.
require "action_controller"
require "action_view"
require "tmpdir"
require "fileutils"

module Rails
  class Railtie; end
end

I18n.available_locales = [:en, :fi]
VIEWS = File.join(__dir__, "lookup_views")
A = File.join(VIEWS, "a")
B = File.join(VIEWS, "b")

def short(t) = t && t.identifier.delete_prefix(VIEWS + "/")
def twice(label) = puts("#{label}: #{[yield, yield].inspect}")

# (an autoloaded class first used inside a method is mentioned at the top
# level first: docs/limits.md)
ActionView::LookupContext
ActionView::MissingTemplate
ActionDispatch::Request
ActionController::BadRequest

class ApplicationController < ActionController::Base
  self.view_paths = [A]
end

class PostsController < ApplicationController
end

class OtherController < ApplicationController
  self.view_paths = [B]
end

class SpecialController < PostsController
  layout "special"
end

class ChosenController < PostsController
  layout :chosen

  attr_accessor :which

  private
    def chosen = which
end

def context(*dirs) = ActionView::LookupContext.new(ActionView::PathSet.new(ActionView::PathRegistry.cast_file_system_resolvers(dirs)))

lc = context(A)
twice("index") { short(lc.find("index", ["posts"])) }
twice("symbol") { short(lc.find(:index, ["posts"])) }
twice("path in the name") { short(lc.find("posts/index")) }
twice("second prefix") { short(lc.find("index", ["nowhere", "posts"])) }
twice("missing") { lc.find("index", ["nowhere"]) }
twice("partial") { short(lc.find("row", ["posts"], true)) }
twice("not a partial") { lc.find("row", ["posts"], false) }
twice("json") { short(lc.find("index", ["posts"], false, [], { formats: [:json] })) }
twice("text") { lc.find("index", ["posts"], false, [], { formats: [:text] }) }
twice("phone") { short(lc.find("index", ["posts"], false, [], { variants: [:phone] })) }
twice("locals") { [[], [:row]].map { |keys| lc.find("row", ["posts"], true, keys).locals } }
twice("find!") do
  lc.find!("gone", ["posts"])
rescue ActionView::MissingTemplate => e
  e.message.lines.first[0, 30]
end

lc.formats = [:json]
twice("formats=") { short(lc.find("index", ["posts"])) }
lc.formats = [:html]
lc.variants = [:phone]
twice("variants=") { short(lc.find("index", ["posts"])) }
lc.variants = []
lc.locale = :fi
twice("locale=") { short(lc.find("index", ["posts"])) }
lc.locale = :en
twice("back") { short(lc.find("index", ["posts"])) }

twice("b first") { short(context(B, A).find("index", ["posts"])) }
twice("a first") { short(context(A, B).find("index", ["posts"])) }
lc = context(A)
twice("before append") { short(lc.find("only_b", ["posts"])) }
lc.append_view_paths(ActionView::PathRegistry.cast_file_system_resolvers([B]))
twice("after append") { short(lc.find("only_b", ["posts"])) }

# a resolver of the app's own is asked every time
class Counting < ActionView::Resolver
  COUNT = Concurrent::Map.new

  def find_all(name, prefix = nil, partial = false, details = {}, key = nil, locals = [])
    COUNT[:asked] = (COUNT[:asked] || 0) + 1
    []
  end
end
own = ActionView::LookupContext.new(ActionView::PathSet.new([Counting.new]))
3.times { own.find("index", ["posts"]) }
puts "asked: #{Counting::COUNT[:asked]}"

# files that come and go: seen once the caches are cleared, or with no cache
Dir.mktmpdir do |dir|
  dir = File.realpath(dir)
  FileUtils.mkdir_p(File.join(dir, "posts"))
  file = File.join(dir, "posts/new.html.erb")
  found = -> { (t = context(dir).find("new", ["posts"])) && File.basename(t.identifier) }
  twice("no file") { found.call }
  File.write(file, "new")
  twice("a file, still kept") { found.call }
  uncached = context(dir)
  uncached.cache = false
  puts "without the cache: #{!!uncached.find("new", ["posts"])}"
  ActionView::LookupContext::DetailsKey.clear
  twice("cleared") { found.call }
  File.delete(file)
  twice("deleted, still kept") { found.call }
  ActionView::PathRegistry.all_resolvers.each(&:clear_cache)
  twice("resolvers cleared") { found.call }
end
puts "another thread: #{Thread.new { short(context(A).find("index", ["posts"])) }.value}"

# view paths and controller paths
puts [ApplicationController, PostsController, SpecialController, OtherController].map { |c| c.view_paths.map { |r| r.to_s.delete_prefix(VIEWS) } }.inspect
puts [PostsController, SpecialController].map(&:controller_path).inspect

def layout_of(controller, action = "index")
  controller.action_name = action
  found = controller.send(:_layout, controller.lookup_context, [:html], [])
  found.respond_to?(:identifier) ? short(found) : found
end

twice("layout") { layout_of(PostsController.new) }
twice("special") { layout_of(SpecialController.new) }
twice("no layout") { layout_of(OtherController.new) }
[nil, false, "special"].each { |w| twice("chosen #{w.inspect}") { layout_of(ChosenController.new.tap { |c| c.which = w }) } }

# path parameters
def params_of(params)
  r = ActionDispatch::Request.new({ "REQUEST_METHOD" => "GET", "rack.input" => StringIO.new("") })
  r.path_parameters = params
  r.path_parameters
rescue ActionController::BadRequest => e
  "BadRequest: #{e.message}"
end
p params_of({ id: "3", name: "pää" })
p params_of({ id: "3", name: "bad \xFF" })
p params_of({ ids: ["1", ["2", "\xE3\x81"]] })
p params_of({ nested: { deep: ["ok", nil, 3, :sym] } })
