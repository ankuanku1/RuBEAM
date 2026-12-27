
# RuBEAM: the router checks each request's path parameters, nearly always
# valid: one native pass says so. Anything it doesn't know, or an invalid
# string, goes Rails' way (the rest of the method), which raises.
module ActionDispatch
  module Http
    class Utils
      def self.check_param_encoding(params)
        return if __native__(:View, :all_valid, params)

        case params
        when Array
          params.each { |element| check_param_encoding(element) }
        when Hash
          params.each do |key, value|
            check_param_encoding(key)
            check_param_encoding(value)
          end
        when String
          unless params.valid_encoding?
            raise Rack::Utils::InvalidParameterError, "Invalid encoding for parameter: #{params.scrub}"
          end
        end
      end
    end
  end
end
