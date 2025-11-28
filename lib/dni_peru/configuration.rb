module DniPeru
  class Configuration
    attr_accessor :default_provider, :timeout, :api_keys

    def initialize
      @default_provider = :decolecta
      @timeout = 30
      @api_keys = {}
    end

    def set_api_key(provider, key)
      @api_keys[provider.to_sym] = key
    end

    def get_api_key(provider)
      @api_keys[provider.to_sym]
    end
  end
end
