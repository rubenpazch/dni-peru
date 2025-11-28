require "spec_helper"

RSpec.describe DniPeru do
  it "has a version number" do
    expect(DniPeru::VERSION).not_to be nil
  end

  describe ".configure" do
    it "allows configuration" do
      DniPeru.configure do |config|
        config.default_provider = :api_peru_dev
        config.timeout = 60
        config.set_api_key(:decolecta, "test-key")
      end

      expect(DniPeru.configuration.default_provider).to eq(:api_peru_dev)
      expect(DniPeru.configuration.timeout).to eq(60)
      expect(DniPeru.configuration.get_api_key(:decolecta)).to eq("test-key")
    end
  end

  describe ".query" do
    before do
      DniPeru.configure do |config|
        config.default_provider = :decolecta
      end
    end

    it "delegates to Client" do
      client = instance_double(DniPeru::Client)
      allow(DniPeru::Client).to receive(:new).and_return(client)
      allow(client).to receive(:query).with("12345678")

      DniPeru.query("12345678")

      expect(client).to have_received(:query).with("12345678")
    end
  end
end
