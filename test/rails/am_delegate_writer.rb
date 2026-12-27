require "active_support"
require "active_support/core_ext/module/delegation"
class Look
  attr_reader :formats
  def initialize = @formats = [1]
  def formats=(v)
    @formats = v
  end
end
module Paths
  extend ActiveSupport::Concern
  delegate :formats, :formats=, to: :lookup
  def lookup
    @_lookup ||= Look.new
  end
end
class C1
  include Paths
  def go
    self.formats = [2]
    [formats, lookup.formats]
  end
  def go2
    self.formats = [2, 3].filter_map { |x| x if x > 2 }
    formats
  end
end
class C2
  delegate :formats, :formats=, to: :lookup
  def lookup = @lookup ||= Look.new
  def go = (self.formats = [2]; formats)
end
p C1.new.go, C1.new.go2, C2.new.go
c = C2.new
c.formats = [5]
p c.formats
