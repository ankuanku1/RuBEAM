require "action_view/helpers/tags/placeholderable"


module Pane::FrameHelper
  def pane_frame(id, &block) = tag.section(id: "pane_#{id}", &block)
end

# (as Action Text has it)
module ActionView::Helpers
  class Tags::PaneField < Tags::Base
    include Tags::Placeholderable

    def render
      options = @options.stringify_keys
      add_default_name_and_field(options)
      @template_object.tag.pane_field(value, **options.symbolize_keys)
    end
  end

  module FormHelper
    def pane_field(object_name, method, options = {})
      Tags::PaneField.new(object_name, method, self, options).render
    end
    alias_method :old_pane_field, :pane_field
  end

  class FormBuilder
    def pane_field(method, options = {})
      @template.pane_field(@object_name, method, objectify_options(options))
    end
    alias_method :old_pane_field, :pane_field
  end
end
