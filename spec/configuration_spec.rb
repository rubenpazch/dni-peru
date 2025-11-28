require "spec_helper"

RSpec.describe DniPeru::Configuration do
  let(:config) { described_class.new }

  describe "#initialize" do
    it "sets default provider to decolecta" do
      expect(config.default_provider).to eq(:decolecta)
    end

    it "sets default timeout to 30 seconds" do
      expect(config.timeout).to eq(30)
    end

    it "initializes empty api_keys hash" do
      expect(config.api_keys).to eq({})
    end
  end

  describe "#set_api_key" do
    it "stores API key for a provider" do
      config.set_api_key(:decolecta, "test-key-123")
      expect(config.get_api_key(:decolecta)).to eq("test-key-123")
    end

    it "stores API key with string provider name" do
      config.set_api_key("api_peru_dev", "another-key")
      expect(config.get_api_key(:api_peru_dev)).to eq("another-key")
    end

    it "allows multiple providers" do
      config.set_api_key(:decolecta, "key1")
      config.set_api_key(:api_peru_dev, "key2")

      expect(config.get_api_key(:decolecta)).to eq("key1")
      expect(config.get_api_key(:api_peru_dev)).to eq("key2")
    end

    it "overwrites existing API key" do
      config.set_api_key(:decolecta, "old-key")
      config.set_api_key(:decolecta, "new-key")

      expect(config.get_api_key(:decolecta)).to eq("new-key")
    end
  end

  describe "#get_api_key" do
    it "returns nil for unconfigured provider" do
      expect(config.get_api_key(:unknown_provider)).to be_nil
    end

    it "retrieves stored API key" do
      config.set_api_key(:decolecta, "my-secret-key")
      expect(config.get_api_key(:decolecta)).to eq("my-secret-key")
    end

    it "accepts string provider name" do
      config.set_api_key(:decolecta, "test-key")
      expect(config.get_api_key("decolecta")).to eq("test-key")
    end
  end

  describe "attribute accessors" do
    it "allows setting default_provider" do
      config.default_provider = :api_peru_dev
      expect(config.default_provider).to eq(:api_peru_dev)
    end

    it "allows setting timeout" do
      config.timeout = 60
      expect(config.timeout).to eq(60)
    end

    it "allows direct access to api_keys hash" do
      config.api_keys[:custom] = "custom-key"
      expect(config.api_keys[:custom]).to eq("custom-key")
    end
  end
end
