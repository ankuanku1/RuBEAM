# RuBEAM: the gem leaves Rails::HTML5's sanitizers out when Nokogiri has no
# HTML5 parser, as here. Apps read their lists (`Rails::HTML5::SafeListSanitizer
# .allowed_tags + %w[video]`), which need no parser, so the classes are here with
# the lists. Sanitizing with them raises: another parser's tree isn't the one a
# browser builds, and a sanitizer that differs lets markup through.
module Rails
  module HTML5
    module NoParser # :nodoc:
      MESSAGE = "Rails::HTML5's sanitizers need Nokogiri's HTML5 parser, which RuBEAM doesn't have: " \
        "use Rails::HTML::Sanitizer.best_supported_vendor (or Rails::HTML4's)"

      def sanitize(html, options = {}) = raise(NotImplementedError, MESSAGE)
    end

    class FullSanitizer < Rails::HTML::Sanitizer
      include NoParser
    end

    class LinkSanitizer < Rails::HTML::Sanitizer
      include NoParser
    end

    class SafeListSanitizer < Rails::HTML::Sanitizer
      include HTML::Concern::Scrubber::SafeList
      include NoParser

      # (the gem gives the class its lists; an app's own would do nothing here, as
      # the ones `sanitize` in a view uses are Rails::HTML4's)
      def self.allowed_tags=(tags)
        raise NotImplementedError, NoParser::MESSAGE if @allowed_tags
        @allowed_tags = tags
      end

      def self.allowed_attributes=(attributes)
        raise NotImplementedError, NoParser::MESSAGE if @allowed_attributes
        @allowed_attributes = attributes
      end
    end
  end
end
