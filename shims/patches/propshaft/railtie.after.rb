# RuBEAM: an application has one Assembly, which its views, its controllers and
# Propshaft's server ask. As values, each had a copy: the one the railtie makes
# in an initializer never saw the settings completed after it (where the
# manifest is), and what it had looked up, the manifest and the files' names,
# was lost with each request. So it and its LoadPath are shared objects, and
# once the settings are complete the lookups are made, for every request.
require "rubeam/holder"

module Propshaft
  class LoadPath
    include RuBEAM::Holder

    private
      # (after a change on disk, development's cache sweeper: for every request too)
      def seed_cache
        assets_by_path
        __native__(:Holder, :publish, self)
      end
  end

  class Assembly
    include RuBEAM::Holder

    def rubeam_settled(config)
      @config = config
      @load_path = nil
      @resolver = nil
      load_path.__send__(:seed_cache) unless config.manifest_path.exist?
      resolver
      __native__(:Holder, :publish, self)
    end
  end

  class Railtie
    config.after_initialize { |app| app.assets.rubeam_settled(app.config.assets) }
  end
end
