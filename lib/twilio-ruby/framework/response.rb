# frozen_string_literal: true

module Twilio
  class Response
    attr_accessor :status_code, :body, :headers

    def initialize(status_code, body, headers: nil)
      @status_code = status_code
      body = '{}' if !body || body.empty?
      @body = parse_body(body)
      @headers = !headers ? {} : headers.to_hash
    end

    def to_s
      "[#{status_code}] #{body}"
    end

    private

    # A 4XX response is not guaranteed to carry JSON: proxies, WAFs and load balancers answer with HTML or
    # plain-text error pages. Fall back to an empty body so the status code surfaces as a
    # Twilio::REST::RestError. Every other status still rejects a malformed payload.
    def parse_body(body)
      JSON.parse(body)
    rescue JSON::ParserError
      raise unless client_error?

      {}
    end

    def client_error?
      status_code.is_a?(Integer) && status_code >= 400 && status_code < 500
    end
  end
end
