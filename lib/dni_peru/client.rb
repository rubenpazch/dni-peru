require "faraday"
require "faraday/retry"

module DniPeru
  class Client
    attr_reader :provider

    PROVIDERS = {
      decolecta: Providers::Decolecta,
      api_peru_dev: Providers::ApiPeruDev
    }.freeze

    def initialize(provider: nil)
      @provider_name = provider || config.default_provider
      @provider = load_provider(@provider_name)
    end

    def query(dni)
      dni_string = validate_dni!(dni)
      provider.query(dni_string)
    rescue Faraday::Error => e
      raise ConnectionError, "Failed to connect to provider: #{e.message}"
    end

    private

    def load_provider(provider_name)
      provider_class = PROVIDERS[provider_name.to_sym]
      raise InvalidProviderError, "Unknown provider: #{provider_name}" unless provider_class

      provider_class.new(config)
    end

    def validate_dni!(dni)
      dni_string = dni.to_s
      raise InvalidDniError, "DNI cannot be empty" if dni_string.empty?
      raise InvalidDniError, "DNI must be 8 digits" unless dni_string.match?(/^\d{8}$/)

      dni_string
    end

    def config
      DniPeru.configuration || Configuration.new
    end
  end
end
