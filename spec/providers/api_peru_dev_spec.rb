require "spec_helper"

RSpec.describe DniPeru::Providers::ApiPeruDev do
  let(:config) do
    DniPeru::Configuration.new.tap do |c|
      c.set_api_key(:api_peru_dev, "test-api-key")
    end
  end

  let(:provider) { described_class.new(config) }

  describe "#query" do
    context "when API returns success with nested data" do
      let(:api_response) do
        {
          success: true,
          data: {
            numero: "12345678",
            nombres: "MARIA ELENA",
            apellido_paterno: "RODRIGUEZ",
            apellido_materno: "LOPEZ"
          }
        }
      end

      before do
        stub_request(:get, "https://apiperu.dev/api/dni/12345678")
          .with(
            headers: {
              "Authorization" => "Bearer test-api-key",
              "Content-Type" => "application/json"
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
        expect(response.nombres).to eq("MARIA ELENA")
        expect(response.apellido_paterno).to eq("RODRIGUEZ")
        expect(response.apellido_materno).to eq("LOPEZ")
      end
    end

    context "when API returns success without nested data" do
      let(:api_response) do
        {
          dni: "87654321",
          nombres: "CARLOS",
          apellido_paterno: "PEREZ",
          apellido_materno: "GARCIA"
        }
      end

      before do
        stub_request(:get, "https://apiperu.dev/api/dni/87654321")
          .to_return(
            status: 200,
            body: api_response.to_json,
            headers: { "Content-Type" => "application/json" }
          )
      end

      it "returns a valid response" do
        response = provider.query("87654321")

        expect(response).to be_a(DniPeru::Response)
        expect(response.dni).to eq("87654321")
        expect(response.nombres).to eq("CARLOS")
      end
    end

    context "when API key is not provided" do
      let(:config_without_key) { DniPeru::Configuration.new }
      let(:provider_without_key) { described_class.new(config_without_key) }

      before do
        stub_request(:get, "https://apiperu.dev/api/dni/12345678")
          .to_return(status: 200, body: {}.to_json)
      end

      it "still makes the request without authorization header" do
        provider_without_key.query("12345678")

        expect(WebMock).to(have_requested(:get, "https://apiperu.dev/api/dni/12345678")
          .with { |req| req.headers["Content-Type"] == "application/json" })
      end
    end

    context "when API returns 404" do
      before do
        stub_request(:get, "https://apiperu.dev/api/dni/99999999")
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
        stub_request(:get, "https://apiperu.dev/api/dni/12345678")
          .to_return(status: 401, body: "Unauthorized")
      end

      it "raises UnauthorizedError" do
        expect do
          provider.query("12345678")
        end.to raise_error(DniPeru::UnauthorizedError)
      end
    end

    context "when API returns 429" do
      before do
        stub_request(:get, "https://apiperu.dev/api/dni/12345678")
          .to_return(status: 429, body: "Rate limit exceeded")
      end

      it "raises RateLimitError" do
        expect do
          provider.query("12345678")
        end.to raise_error(DniPeru::RateLimitError)
      end
    end
  end
end
