
# RuBEAM: see LookupContext#find (lookup_context.after.rb). Every resolver's
# clear_cache ends here, once its own templates are gone.
module ActionView
  class Resolver
    def __rubeam_key = nil # :nodoc:

    def clear_cache
      __native__(:View, :templates_cleared)
    end
  end

  class FileSystemResolver
    def __rubeam_key # :nodoc:
      @unbound_templates if instance_of?(FileSystemResolver) && !frozen?
    end
  end
end
