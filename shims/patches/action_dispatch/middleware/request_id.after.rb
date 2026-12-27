# RuBEAM: Rails puts the id in `env` through a Request made from it. `env` is a
# value, so the app and what's between (the logger's request_id tag) wouldn't
# see it: they're given the env it's in.
module ActionDispatch
  class RequestId
    def call(env)
      request = ActionDispatch::Request.new(env)
      id = make_request_id(request.get_header(@env_header))
      request.request_id = id
      status, headers, body = @app.call(request.env)
      headers[@header] = id
      [status, headers, body]
    end
  end
end
