module DniPeru
  module Providers
    class Decolecta < Base
      BASE_URL = "https://api.decolecta.com/v1/reniec/dni".freeze

      def query(dni)
        api_key = config.get_api_key(:decolecta)
        raise UnauthorizedError, "API key is required for Decolecta provider" unless api_key

        response = connection.get(BASE_URL) do |req|
          req.params["numero"] = dni
          req.headers["Authorization"] = "Bearer #{api_key}"
          req.headers["Accept"] = "application/json"
        end

        data = parse_response(response)
        build_response(normalize_data(data))
      end

      private

      def normalize_data(data)
        {
          dni: data[:document_number] || data[:numeroDocumento] || data[:numero_documento],
          nombres: data[:first_name] || data[:nombres],
          apellido_paterno: data[:first_last_name] || data[:apellidoPaterno] || data[:apellido_paterno],
          apellido_materno: data[:second_last_name] || data[:apellidoMaterno] || data[:apellido_materno]
        }
      end
    end
  end
end
