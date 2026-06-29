# frozen_string_literal: true

class HelloHandler
  def hello(req, _env)
    MailDelivery::Hello::HelloResponse.new(message: "Hello, #{req.name}!")
  end
end
