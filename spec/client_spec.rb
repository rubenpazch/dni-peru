require "spec_helper"

RSpec.describe DniPeru::Client do
  let(:config) do
    DniPeru::Configuration.new.tap do |c|
      c.default_provider = :decolecta
      c.timeout = 30
      c.set_api_key(:decolecta, "test-api-key")
    end
  end

  before do
    DniPeru.configuration = config
  end

  describe "#initialize" do
    it "uses default provider from config" do
      client = DniPeru::Client.new
      expect(client.provider).to be_a(DniPeru::Providers::Decolecta)
    end

    it "accepts a specific provider" do
      client = DniPeru::Client.new(provider: :api_peru_dev)
      expect(client.provider).to be_a(DniPeru::Providers::ApiPeruDev)
    end

    it "raises error for invalid provider" do
      expect do
        DniPeru::Client.new(provider: :invalid)
      end.to raise_error(DniPeru::InvalidProviderError)
    end
  end

  describe "#query" do
    let(:client) { DniPeru::Client.new }

    it "validates DNI format" do
      expect do
        client.query("")
      end.to raise_error(DniPeru::InvalidDniError, "DNI cannot be empty")
    end

    it "requires 8 digits" do
      expect do
        client.query("123")
      end.to raise_error(DniPeru::InvalidDniError, "DNI must be 8 digits")
    end

    it "rejects non-numeric DNI" do
      expect do
        client.query("1234567a")
      end.to raise_error(DniPeru::InvalidDniError, "DNI must be 8 digits")
    end

    it "accepts numeric string with 8 digits" do
      allow(client.provider).to receive(:query).with("12345678")
      client.query("12345678")
      expect(client.provider).to have_received(:query).with("12345678")
    end

    it "converts integer DNI to string" do
      allow(client.provider).to receive(:query)
      client.query(12_345_678)
      expect(client.provider).to have_received(:query).with("12345678")
    end

    it "delegates to provider" do
      allow(client.provider).to receive(:query).with("12345678")
      client.query("12345678")
      expect(client.provider).to have_received(:query).with("12345678")
    end

    context "when Faraday raises an error" do
      before do
        allow(client.provider).to receive(:query).and_raise(Faraday::Error.new("Connection failed"))
      end

      it "wraps Faraday::Error in ConnectionError" do
        expect do
          client.query("12345678")
        end.to raise_error(DniPeru::ConnectionError, /Failed to connect to provider/)
      end
    end

    context "with no configuration" do
      before do
        DniPeru.configuration = nil
      end

      it "uses default configuration" do
        client = DniPeru::Client.new
        expect(client.provider).to be_a(DniPeru::Providers::Decolecta)
      end
    end
  end
end
