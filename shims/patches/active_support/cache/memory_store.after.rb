# RuBEAM: a memory store is one for the whole program, as in Ruby (Rails.cache and a
# controller's cache_store are one that every request writes to): a copy of it lost
# what was written. Its entries are a SharedHash's, so that reading one copies one.
require "rubeam/shared"

module ActiveSupport
  module Cache
    class MemoryStore
      include RuBEAM::Shared

      alias_method :__rails_initialize, :initialize

      def initialize(options = nil)
        __rails_initialize(options)
        @data = RuBEAM::SharedHash.new
      end
    end
  end
end
