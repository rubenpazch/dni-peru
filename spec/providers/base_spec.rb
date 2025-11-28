require "spec_helper"

RSpec.describe DniPeru::Providers::Base do
  let(:config) { DniPeru::Configuration.new }
  let(:provider) { described_class.new(config) }

  describe "#initialize" do
    it "stores the configuration" do
      expect(provider.config).to eq(config)
    end
  end

  describe "#query" do
    it "raises NotImplementedError" do
      expect do
        provider.query("12345678")
      end.to raise_error(NotImplementedError, "Subclasses must implement the query method")
    end
  end

  describe "#connection" do
    it "creates a Faraday connection" do
      connection = provider.send(:connection)
      expect(connection).to be_a(Faraday::Connection)
    end

    it "configures timeout from config" do
      config.timeout = 45
      connection = provider.send(:connection)
      expect(connection.options.timeout).to eq(45)
    end

    it "configures open timeout" do
      connection = provider.send(:connection)
      expect(connection.options.open_timeout).to eq(10)
    end

    it "memoizes the connection" do
      connection1 = provider.send(:connection)
      connection2 = provider.send(:connection)
      expect(connection1).to be(connection2)
    end
  end

  describe "#parse_response" do
    let(:response_body) { { dni: "12345678", nombres: "TEST" }.to_json }

    context "when response is 200" do
      let(:response) { double(status: 200, body: response_body) }

      it "parses JSON response" do
        result = provider.send(:parse_response, response)
        expect(result).to eq({ dni: "12345678", nombres: "TEST" })
      end

      it "symbolizes keys" do
        result = provider.send(:parse_response, response)
        expect(result.keys).to all(be_a(Symbol))
      end
    end

    context "when response is 404" do
      let(:response) { double(status: 404, body: "Not found") }

      it "raises NotFoundError" do
        expect do
          provider.send(:parse_response, response)
        end.to raise_error(DniPeru::NotFoundError, "DNI not found")
      end
    end

    context "when response is 401" do
      let(:response) { double(status: 401, body: "Unauthorized") }

      it "raises UnauthorizedError" do
        expect do
          provider.send(:parse_response, response)
        end.to raise_error(DniPeru::UnauthorizedError, "Invalid API key or unauthorized access")
      end
    end

    context "when response is 429" do
      let(:response) { double(status: 429, body: "Too many requests") }

      it "raises RateLimitError" do
        expect do
          provider.send(:parse_response, response)
        end.to raise_error(DniPeru::RateLimitError, "Rate limit exceeded")
      end
    end

    context "when response is 500" do
      let(:response) { double(status: 500, body: "Internal server error") }

      it "raises ApiError with status and body" do
        expect do
          provider.send(:parse_response, response)
        end.to raise_error(DniPeru::ApiError, /API returned status 500/)
      end
    end
  end

  describe "#build_response" do
    let(:data) do
      {
        dni: "12345678",
        nombres: "JUAN",
        apellido_paterno: "PEREZ",
        apellido_materno: "GARCIA"
      }
    end

    it "creates a Response object" do
      response = provider.send(:build_response, data)
      expect(response).to be_a(DniPeru::Response)
    end

    it "passes provider name to response" do
      response = provider.send(:build_response, data)
      expect(response.provider).to eq("Base")
    end

    it "passes data to response" do
      response = provider.send(:build_response, data)
      expect(response.dni).to eq("12345678")
      expect(response.nombres).to eq("JUAN")
    end
  end
end
