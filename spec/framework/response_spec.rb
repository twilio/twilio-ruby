require 'spec_helper'

describe Twilio::Response do
  let(:html_body) { '<html><head><title>403 Forbidden</title></head><body><h1>Forbidden</h1></body></html>' }

  describe 'JSON bodies' do
    it 'parses the body' do
      response = Twilio::Response.new(200, '{"message": "hello", "code": 20001}')
      expect(response.status_code).to eq(200)
      expect(response.body).to eq('message' => 'hello', 'code' => 20_001)
    end

    it 'defaults nil and empty bodies to an empty object' do
      expect(Twilio::Response.new(204, nil).body).to eq({})
      expect(Twilio::Response.new(204, '').body).to eq({})
    end

    it 'parses a JSON body on a 4XX response' do
      response = Twilio::Response.new(404, '{"code": 20404, "message": "The requested resource was not found"}')
      expect(response.body).to eq('code' => 20_404, 'message' => 'The requested resource was not found')
    end
  end

  describe 'non-JSON bodies' do
    [400, 403, 404, 408, 429].each do |status_code|
      it "falls back to an empty body on a #{status_code} response" do
        response = Twilio::Response.new(status_code, html_body, headers: { 'content-type' => 'text/html' })
        expect(response.status_code).to eq(status_code)
        expect(response.body).to eq({})
        expect(response.headers).to eq('content-type' => 'text/html')
      end
    end

    it 'falls back to an empty body on a 4XX plain-text response' do
      expect(Twilio::Response.new(429, 'Too Many Requests').body).to eq({})
    end

    [200, 201, 204, 301, 307, 500].each do |status_code|
      it "raises on a #{status_code} response" do
        expect { Twilio::Response.new(status_code, html_body) }.to raise_error(JSON::ParserError)
      end
    end
  end
end
