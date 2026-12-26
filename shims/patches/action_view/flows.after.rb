# RuBEAM: what `content_for` gives is kept in one object, which the page's
# templates, its layout and the renderer all have: the renderer sets the page
# in it (`view.view_flow.set(:layout, <the page, rendered>)`) after the page has
# added to it. As a value, that would be the flow from before the page.
require "rubeam/holder"

module ActionView
  class OutputFlow
    include RuBEAM::Holder
  end
end
