
# RuBEAM: a loop: Rails' call of itself for the superclass wrote the paths
# back through each class on the way (1.3 us a request).
module ActionView
  module PathRegistry
    def self.get_view_paths(klass)
      found = @view_paths_by_class[klass]
      until found
        klass = klass.superclass
        found = @view_paths_by_class[klass]
      end
      found
    end
  end
end
