require "faraday"
require "json"

module DniPeru
  module Providers
    class Base
      attr_reader :config

      def initialize(config)
        @config = config
      end

      def query(dni)
        raise NotImplementedError, "Subclasses must implement the query method"
      end

      private

      def connection
        @connection ||= Faraday.new do |f|
          f.request :retry, max: 2, interval: 0.5, backoff_factor: 2
          f.adapter Faraday.default_adapter
          f.options.timeout = config.timeout
          f.options.open_timeout = 10
        end
      end

      def parse_response(response)
        return JSON.parse(response.body, symbolize_names: true) if response.status == 200

        handle_error_response(response)
      end

      def handle_error_response(response)
        case response.status
        when 404
          raise NotFoundError, "DNI not found"
        when 401
          raise UnauthorizedError, "Invalid API key or unauthorized access"
        when 429
          raise RateLimitError, "Rate limit exceeded"
        else
          raise ApiError, "API returned status #{response.status}: #{response.body}"
        end
      end

      def build_response(data)
        Response.new(data, provider: self.class.name.split("::").last)
      end
    end
  end
end
