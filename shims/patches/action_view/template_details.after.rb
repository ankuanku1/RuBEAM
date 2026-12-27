
# RuBEAM: DetailsKey makes one of these for each set of details and keeps it:
# its number stands for them in LookupContext#find's key, instead of the four
# hashes (35 formats).
module ActionView
  class TemplateDetails
    class Requested
      attr_reader :__rubeam_id

      alias_method :__rails_initialize, :initialize

      def initialize(locale:, handlers:, formats:, variants:)
        __rails_initialize(locale: locale, handlers: handlers, formats: formats, variants: variants)
        @__rubeam_id = __native__(:Pool, :token)
      end
    end
  end
end
