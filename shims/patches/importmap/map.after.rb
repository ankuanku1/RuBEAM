# RuBEAM: the application's import map keeps its JSON and the paths to preload once
# they're made. It's one object for every request, so what a request made is there
# for the next: each one looked all the assets up again, for the page's ETag alone.
require "rubeam/shared"

class Importmap::Map
  include RuBEAM::Shared
end
