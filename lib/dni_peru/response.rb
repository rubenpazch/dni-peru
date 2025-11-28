module DniPeru
  class Response
    attr_reader :dni, :nombres, :apellido_paterno, :apellido_materno,
                :nombre_completo, :raw_data, :provider

    def initialize(data, provider:)
      @provider = provider
      @raw_data = data
      parse_data(data)
    end

    def success?
      !@dni.nil?
    end

    def to_h
      {
        dni: @dni,
        nombres: @nombres,
        apellido_paterno: @apellido_paterno,
        apellido_materno: @apellido_materno,
        nombre_completo: @nombre_completo,
        provider: @provider
      }
    end

    private

    def parse_data(data)
      @dni = extract_field(data, :dni, "dni")
      @nombres = extract_field(data, :nombres, "nombres")
      @apellido_paterno = extract_field(data, :apellido_paterno, "apellidoPaterno", "apellido_paterno")
      @apellido_materno = extract_field(data, :apellido_materno, "apellidoMaterno", "apellido_materno")
      @nombre_completo = extract_field(data, :nombre_completo, "nombreCompleto") || build_full_name
    end

    def extract_field(data, *keys)
      keys.each do |key|
        value = data[key]
        return value if value
      end
      nil
    end

    def build_full_name
      return nil unless @nombres && @apellido_paterno && @apellido_materno

      "#{@apellido_paterno} #{@apellido_materno}, #{@nombres}"
    end
  end
end
