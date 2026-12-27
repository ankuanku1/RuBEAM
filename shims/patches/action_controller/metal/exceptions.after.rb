
# RuBEAM: Rails gives it the backtrace of `$!`, and there are no global
# variables: it keeps its own. (An invalid path or query parameter raised a
# NameError, a 500, instead of this, a 400.)
module ActionController
  class BadRequest
    def initialize(msg = nil)
      super(msg)
    end
  end
end
