# RuBEAM: a hook runs on what it's given. ActionCable's are given the server's
# settings, a value here, so what they set was set on a copy. They run on
# ActionCable::Configuration::Shared instead.
module ActiveSupport
  module LazyLoadHooks
    def run_load_hooks(name, base = Object)
      base = base.rubeam_hook_base if name == :action_cable
      @loaded[name] << base
      @load_hooks[name].each do |hook, options|
        execute_hook(name, base, options, hook)
      end
    end
  end
end
