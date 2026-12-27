
# RuBEAM: which resolvers these are, for LookupContext#find to keep what it
# finds by: each one's table of templates, an identity. nil when any isn't
# Rails' own resolver over files: another may answer differently each time.
module ActionView
  class PathSet
    attr_reader :__rubeam_key

    alias_method :__rails_initialize, :initialize

    def initialize(paths = [])
      __rails_initialize(paths)
      keys = @paths.map { |path| path.__rubeam_key }
      @__rubeam_key = keys if instance_of?(PathSet) && keys.none?(&:nil?)
    end
  end
end
