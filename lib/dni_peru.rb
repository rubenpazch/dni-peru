require_relative "dni_peru/version"
require_relative "dni_peru/configuration"
require_relative "dni_peru/errors"
require_relative "dni_peru/response"
require_relative "dni_peru/providers/base"
require_relative "dni_peru/providers/decolecta"
require_relative "dni_peru/providers/api_peru_dev"
require_relative "dni_peru/client"

module DniPeru
  class << self
    attr_accessor :configuration
  end

  def self.configure
    self.configuration ||= Configuration.new
    yield(configuration)
  end

  def self.query(dni, provider: nil)
    client = Client.new(provider: provider)
    client.query(dni)
  end
end
