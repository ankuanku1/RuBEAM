
module ActionView
  class Template
    def self.mime_types_implementation=(implementation)
      Types.implementation = implementation
    end
  end
end

# RuBEAM: an ERB template of the program's view directories was compiled with
# the program (RuBEAM.Views) into a method of ActionView::Base: rendering it
# runs that method instead of compiling the source. Its locals are read from
# local_assigns, so it's one method whatever locals it's given.
require "rubeam/views"

module ActionView
  class Template
    def strict_locals?
      RuBEAM::Views::METHODS.key?(@identifier) ? false : strict_locals!
    end
  end
end

module ActionView
  class Template
    private
      def compile!(view)
        return if @compiled

        if (m = RuBEAM::Views::METHODS[@identifier])
          @method_name = m.to_s
          @compiled_method_container = view.compiled_method_container
          @compiled = true
          return
        end

        # What compiling leaves in the template is lost with the request: its
        # template is a copy. The method is every process's, so its name and the
        # template's strict locals are kept, by all that went into the source.
        # (Read before compiling: what a change overtakes isn't used. An inline
        # template's source can be made from anything, so those aren't kept)
        unless is_a?(Inline)
          key = [@identifier, @source, @handler, @locals, @virtual_path, view.compiled_method_container.name, Template.frozen_string_literal]
          at = [__native__(:View, :templates_version), __native__(:Notify, :version)]
          kept = __native__(:Memo, :get, :compiled_template, key)
          if kept != :__missing__ && kept[0] == at
            @method_name, @strict_locals, @strict_local_keys = kept[1], kept[2], kept[3]
            @compiled_method_container = view.compiled_method_container
            @compiled = true
            return
          end
        end

        # (as Rails)
        @compile_mutex.synchronize do
          return if @compiled

          mod = view.compiled_method_container

          instrument("!compile_template") do
            compile(mod)
          end

          @compiled_method_container = mod
          @compiled = true
        end
        __native__(:Memo, :put, :compiled_template, key, [at, method_name, @strict_locals, @strict_local_keys]) if key
      end
  end
end

# RuBEAM: Template::Error takes the error it wraps from `$!`, and there are no
# global variables (template/error.after.rb): the rescued error is passed.
module ActionView
  class Template
    private
      def handle_render_error(e)
        if e.is_a?(Template::Error)
          e.sub_template_of(self)
          raise e
        else
          raise Template::Error.new(self, e)
        end
      end
  end
end
