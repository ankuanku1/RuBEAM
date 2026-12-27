# RuBEAM: a model's enum methods go in an anonymous module, made at run time,
# instead of an instance of EnumMethods, a subclass of Module (which can't be
# included at run time). And the hash of values is complete before anything is
# given it: Rails fills it in after `statuses` and the attribute's type have
# it, and here each would keep the empty one.
module ActiveRecord
  module Enum
    private
      def _enum(enum_name, values, prefix: nil, suffix: nil, scopes: true, instance_methods: true, validate: false, **options)
        values = assert_valid_enum_definition_values(values)
        assert_valid_enum_options(options)

        name = enum_name.to_s
        pairs = values.is_a?(Hash) ? values.to_a : values.each_with_index.to_a
        enum_values = ActiveSupport::HashWithIndifferentAccess.new(pairs.to_h)

        detect_enum_conflict!(name, name.pluralize, true)
        singleton_class.define_method(name.pluralize) { enum_values }
        self.defined_enums = defined_enums.merge(name => enum_values)
        descendants.each do |subclass|
          subclass.defined_enums = subclass.defined_enums.merge(name => enum_values) unless subclass.defined_enums.key?(name)
        end

        detect_enum_conflict!(name, name)
        detect_enum_conflict!(name, "#{name}=")

        attribute(name, **options)

        decorate_attributes([name]) do |_name, subtype|
          if subtype == ActiveModel::Type.default_value
            raise "Undeclared attribute type for enum '#{name}' in #{self.name}. Enums must be" \
              " backed by a database column or declared with an explicit type" \
              " via `attribute`."
          end

          subtype = subtype.subtype if EnumType === subtype
          EnumType.new(name, enum_values, subtype, raise_on_invalid_values: !validate)
        end

        before = prefix ? (prefix == true ? "#{name}_" : "#{prefix}_") : ""
        after = suffix ? (suffix == true ? "_#{name}" : "_#{suffix}") : ""
        methods = _enum_method_names(pairs, before, after)
        _define_enum_predicates(name, methods) if instance_methods
        if scopes
          methods.each { |method_name, value| _define_enum_scopes(name, method_name, value) }
          detect_negative_enum_conditions!(methods.map(&:first))
        end

        if validate
          validation_options = Hash === validate ? validate : {}
          validates_inclusion_of name, in: enum_values.keys, **validation_options
        end

        enum_values
      end

      # [["in progress", 1], ["in_progress", 1]]: a label that isn't a name has
      # one that is as well, unless that's taken
      def _enum_method_names(pairs, before, after)
        names = {}
        out = []
        pairs.each do |label, value|
          [label.to_s, label.to_s.gsub(/[\W&&[:ascii:]]+/, "_")].uniq.each_with_index do |text, i|
            method_name = "#{before}#{text}#{after}"
            next if i == 1 && names.key?(method_name)
            names[method_name] = true
            out << [method_name, value]
          end
        end
        out
      end

      def _define_enum_predicates(name, methods)
        mod = _enum_methods_module
        methods.each do |method_name, value|
          detect_enum_conflict!(name, "#{method_name}?")
          mod.define_method("#{method_name}?") do
            attribute = @attributes[resolve_alias(name)]
            attribute.type.value_for_enum_predicate(attribute) == value
          end

          detect_enum_conflict!(name, "#{method_name}!")
          mod.define_method("#{method_name}!") { update!(name => value) }
        end
      end

      def _define_enum_scopes(name, method_name, value)
        detect_enum_conflict!(name, method_name, true)
        scope method_name, -> { where(name => value) }

        detect_enum_conflict!(name, "not_#{method_name}", true)
        scope "not_#{method_name}", -> { where(predicate_builder[name, value, :is_distinct_from]) }
      end

      def _enum_methods_module
        unless @_enum_methods_module
          @_enum_methods_module = Module.new
          include @_enum_methods_module
        end
        @_enum_methods_module
      end
  end
end
