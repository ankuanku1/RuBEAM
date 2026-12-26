# RuBEAM: a form's builder learns from the fields its block makes: a file_field
# (a nested builder's too) makes the form multipart, and fields_for counts the
# children it numbers. The block gets the same object the form asks after it.
require "rubeam/holder"

module ActionView
  module Helpers
    class FormBuilder
      include RuBEAM::Holder
    end
  end
end
