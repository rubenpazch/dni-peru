require "spec_helper"

RSpec.describe DniPeru::Providers::Decolecta do
  let(:config) do
    DniPeru::Configuration.new.tap do |c|
      c.set_api_key(:decolecta, "test-api-key")
    end
  end

  let(:provider) { described_class.new(config) }

  describe "#query" do
    context "when API key is not configured" do
      let(:config_without_key) { DniPeru::Configuration.new }
      let(:provider_without_key) { described_class.new(config_without_key) }

      it "raises UnauthorizedError" do
        expect do
          provider_without_key.query("12345678")
        end.to raise_error(DniPeru::UnauthorizedError, "API key is required for Decolecta provider")
      end
    end

    context "when API returns success" do
      let(:api_response) do
        {
          document_number: "12345678",
          first_name: "JUAN CARLOS",
          first_last_name: "PEREZ",
          second_last_name: "GARCIA",
          full_name: "PEREZ GARCIA JUAN CARLOS"
        }
      end

      before do
        stub_request(:get, "https://api.decolecta.com/v1/reniec/dni")
          .with(
            query: { numero: "12345678" },
            headers: {
              "Authorization" => "Bearer test-api-key",
              "Accept" => "application/json"
            }
          )
          .to_return(
            status: 200,
            body: api_response.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns a valid response" do
        response = provider.query("12345678")

        expect(response).to be_a(DniPeru::Response)
        expect(response.dni).to eq("12345678")
        expect(response.nombres).to eq("JUAN CARLOS")
        expect(response.apellido_paterno).to eq("PEREZ")
        expect(response.apellido_materno).to eq("GARCIA")
      end
    end

    context "when API returns 404" do
      before do
        stub_request(:get, "https://api.decolecta.com/v1/reniec/dni")
          .with(query: { numero: "99999999" })
          .to_return(status: 404, body: "Not found")
      end

      it "raises NotFoundError" do
        expect do
          provider.query("99999999")
        end.to raise_error(DniPeru::NotFoundError)
      end
    end

    context "when API returns 401" do
      before do
        stub_request(:get, "https://api.decolecta.com/v1/reniec/dni")
          .with(query: { numero: "12345678" })
          .to_return(status: 401, body: "Unauthorized")
      end

      it "raises UnauthorizedError" do
        expect do
          provider.query("12345678")
        end.to raise_error(DniPeru::UnauthorizedError)
      end
    end
  end
end
