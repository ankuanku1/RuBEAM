# fragment caching: `cache` in a view, collections with `cached:`, and what a
# later request reads of them
require "action_controller"
require "action_view"

Item = Struct.new(:id, :title, :version) do
  def cache_key = "items/#{id}-#{version}"
  def to_partial_path = "items/item"
end

STORE = ActiveSupport::Cache::MemoryStore.new
ActionView::CollectionRenderer.collection_cache = STORE

class Drawn
  class_attribute :ids, default: []
end

module CountHelper
  def drawn(item)
    Drawn.ids += [item.id]
    item.title
  end
end

class ItemsController < ActionController::Base
  self.view_paths = [File.join(__dir__, "cache_views")]
  self.cache_store = STORE
  self.perform_caching = true
  helper CountHelper
  layout false

  ITEMS = [Item.new(1, "one <b>", 1), Item.new(2, "two", 1), Item.new(3, "three", 1)]

  def show = @item = item(params[:id].to_i)
  def index = @items = items
  def keyed = @items = items
  def fragment = render(plain: [fragment_exist?("a"), write_fragment("a", "x"), read_fragment("a"), fragment_exist?("a"), expire_fragment("a"), read_fragment("a")].inspect)

  private
    def items = ITEMS.map { |i| item(i.id) }

    def item(id)
      i = ITEMS[id - 1].dup
      i.version = params[:v].to_i if params[:v] && params[:changed].to_i == id
      i.title = params[:title] if params[:title] && params[:changed].to_i == id
      i
    end
end

def get(action, query = "")
  Drawn.ids = []
  status, _, body = ItemsController.action(action).call(Rack::MockRequest.env_for("/?#{query}"))
  puts "#{action} #{query}: #{status}, drew #{Drawn.ids.inspect}", body.each.to_a.join.gsub(/\n\s*\n/, "\n")
end

get(:show, "id=1")
get(:show, "id=1")
get(:show, "id=1&changed=1&title=new")
get(:show, "id=1&changed=1&title=new&v=2")
get(:index)
get(:index)
get(:index, "changed=2&title=second&v=2")
get(:keyed)
get(:keyed)
get(:keyed, "changed=3&title=third&v=3")
get(:fragment)
