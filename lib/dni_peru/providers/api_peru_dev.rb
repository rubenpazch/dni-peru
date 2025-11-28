module DniPeru
  module Providers
    class ApiPeruDev < Base
      BASE_URL = "https://apiperu.dev/api/dni".freeze

      def query(dni)
        api_key = config.get_api_key(:api_peru_dev)

        response = connection.get("#{BASE_URL}/#{dni}") do |req|
          req.headers["Authorization"] = "Bearer #{api_key}" if api_key
          req.headers["Content-Type"] = "application/json"
        end

        data = parse_response(response)
        build_response(normalize_data(data))
      end

      private

      def normalize_data(data)
        # Extract from nested structure if present
        person_data = data[:data] || data

        {
          dni: person_data[:numero] || person_data[:dni],
          nombres: person_data[:nombres],
          apellido_paterno: person_data[:apellido_paterno],
          apellido_materno: person_data[:apellido_materno]
        }
      end
    end
  end
end
