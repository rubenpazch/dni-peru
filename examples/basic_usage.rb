# Example usage of dni_peru gem

require "bundler/setup"
require "dni_peru"

# Configure the gem with your Decolecta API key
# Get your API key from: https://decolecta.com/profile/
DniPeru.configure do |config|
  config.default_provider = :decolecta
  config.timeout = 30

  # Option 1: Use environment variable (recommended)
  config.set_api_key(:decolecta, ENV.fetch("DECOLECTA_API_KEY", nil))

  # Option 2: Hard-code (not recommended for production)
  # config.set_api_key(:decolecta, "your-api-key-here")
end

# Example 1: Simple query
puts "Example 1: Simple DNI Query"
puts "-" * 50

begin
  response = DniPeru.query("12345678")

  if response.success?
    puts "DNI encontrado!"
    puts "DNI: #{response.dni}"
    puts "Nombres: #{response.nombres}"
    puts "Apellido Paterno: #{response.apellido_paterno}"
    puts "Apellido Materno: #{response.apellido_materno}"
    puts "Nombre Completo: #{response.nombre_completo}"
    puts "Proveedor: #{response.provider}"
  else
    puts "No se encontró información"
  end
rescue DniPeru::InvalidDniError => e
  puts "Error: DNI inválido - #{e.message}"
rescue DniPeru::UnauthorizedError => e
  puts "Error: API key inválida - #{e.message}"
rescue DniPeru::NotFoundError => e
  puts "Error: DNI no encontrado - #{e.message}"
rescue DniPeru::Error => e
  puts "Error: #{e.message}"
end

puts "\n"

# Example 2: Using specific provider
puts "Example 2: Using Specific Provider"
puts "-" * 50

begin
  client = DniPeru::Client.new(provider: :decolecta)
  response = client.query("87654321")

  puts response.to_h.inspect
rescue DniPeru::Error => e
  puts "Error: #{e.message}"
end

puts "\n"

# Example 3: Validate DNI before querying
puts "Example 3: DNI Validation"
puts "-" * 50

invalid_dnis = ["", "123", "1234567a", "123456789"]

invalid_dnis.each do |dni|
  DniPeru.query(dni)
rescue DniPeru::InvalidDniError => e
  puts "DNI '#{dni}': #{e.message}"
end

puts "\n"

# Example 4: Error handling
puts "Example 4: Comprehensive Error Handling"
puts "-" * 50

def query_dni_safely(dni)
  response = DniPeru.query(dni)
  {
    success: true,
    data: response.to_h
  }
rescue DniPeru::InvalidDniError => e
  { success: false, error: "Formato inválido", message: e.message }
rescue DniPeru::NotFoundError => e
  { success: false, error: "No encontrado", message: e.message }
rescue DniPeru::UnauthorizedError => e
  { success: false, error: "No autorizado", message: e.message }
rescue DniPeru::RateLimitError => e
  { success: false, error: "Límite excedido", message: e.message }
rescue DniPeru::ConnectionError => e
  { success: false, error: "Error de conexión", message: e.message }
rescue DniPeru::ApiError => e
  { success: false, error: "Error de API", message: e.message }
end

result = query_dni_safely("12345678")
puts result.inspect
