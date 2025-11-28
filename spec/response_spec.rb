require "spec_helper"

RSpec.describe DniPeru::Response do
  describe "#initialize" do
    it "parses data with symbol keys" do
      data = {
        dni: "12345678",
        nombres: "JUAN",
        apellido_paterno: "PEREZ",
        apellido_materno: "GARCIA"
      }

      response = DniPeru::Response.new(data, provider: "TestProvider")

      expect(response.dni).to eq("12345678")
      expect(response.nombres).to eq("JUAN")
      expect(response.apellido_paterno).to eq("PEREZ")
      expect(response.apellido_materno).to eq("GARCIA")
      expect(response.nombre_completo).to eq("PEREZ GARCIA, JUAN")
    end

    it "parses data with string keys" do
      data = {
        "dni" => "12345678",
        "nombres" => "MARIA",
        "apellidoPaterno" => "LOPEZ",
        "apellidoMaterno" => "RODRIGUEZ"
      }

      response = DniPeru::Response.new(data, provider: "TestProvider")

      expect(response.nombres).to eq("MARIA")
      expect(response.apellido_paterno).to eq("LOPEZ")
      expect(response.apellido_materno).to eq("RODRIGUEZ")
    end
  end

  describe "#success?" do
    it "returns true when DNI is present" do
      data = { dni: "12345678", nombres: "TEST" }
      response = DniPeru::Response.new(data, provider: "Test")
      expect(response.success?).to be true
    end

    it "returns false when DNI is missing" do
      data = { nombres: "TEST" }
      response = DniPeru::Response.new(data, provider: "Test")
      expect(response.success?).to be false
    end
  end

  describe "#to_h" do
    it "returns hash representation" do
      data = {
        dni: "12345678",
        nombres: "CARLOS",
        apellido_paterno: "SANTOS",
        apellido_materno: "DIAZ"
      }

      response = DniPeru::Response.new(data, provider: "TestProvider")
      hash = response.to_h

      expect(hash).to include(
        dni: "12345678",
        nombres: "CARLOS",
        apellido_paterno: "SANTOS",
        apellido_materno: "DIAZ",
        provider: "TestProvider"
      )
    end
  end

  describe "#raw_data" do
    it "stores the original data" do
      data = { dni: "12345678", nombres: "TEST", custom_field: "value" }
      response = DniPeru::Response.new(data, provider: "Test")

      expect(response.raw_data).to eq(data)
    end
  end

  describe "#provider" do
    it "stores the provider name" do
      data = { dni: "12345678" }
      response = DniPeru::Response.new(data, provider: "CustomProvider")

      expect(response.provider).to eq("CustomProvider")
    end
  end

  describe "nombre_completo generation" do
    it "builds full name when not provided" do
      data = {
        nombres: "JUAN CARLOS",
        apellido_paterno: "LOPEZ",
        apellido_materno: "MARTINEZ"
      }

      response = DniPeru::Response.new(data, provider: "Test")
      expect(response.nombre_completo).to eq("LOPEZ MARTINEZ, JUAN CARLOS")
    end

    it "uses provided nombre_completo if available" do
      data = {
        nombres: "JUAN",
        apellido_paterno: "LOPEZ",
        apellido_materno: "MARTINEZ",
        nombre_completo: "CUSTOM NAME FORMAT"
      }

      response = DniPeru::Response.new(data, provider: "Test")
      expect(response.nombre_completo).to eq("CUSTOM NAME FORMAT")
    end

    it "returns nil when data is incomplete" do
      data = { nombres: "JUAN" }
      response = DniPeru::Response.new(data, provider: "Test")

      expect(response.nombre_completo).to be_nil
    end
  end
end
