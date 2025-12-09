#!/usr/bin/env ruby
# Test the gem with real Decolecta API
# Usage: ruby test_gem.rb YOUR_API_KEY DNI_NUMBER

require_relative "lib/dni_peru"

api_key = ARGV[0]
dni = ARGV[1] || "45603792"

if api_key.nil? || api_key.empty?
  puts "❌ Usage: ruby test_gem.rb YOUR_API_KEY [DNI_NUMBER]"
  puts "   Example: ruby test_gem.rb sk_xxx 45603792"
  exit 1
end

puts "=" * 80
puts "Testing DniPeru Gem with Decolecta"
puts "=" * 80
puts ""

# Configure the gem
DniPeru.configure do |config|
  config.set_api_key(:decolecta, api_key)
  config.default_provider = :decolecta
  config.timeout = 30
end

puts "Configuration:"
puts "  Provider: #{DniPeru.configuration.default_provider}"
puts "  API Key: #{api_key[0..10]}..."
puts "  DNI: #{dni}"
puts ""
puts "-" * 80

begin
  puts "Querying DNI: #{dni}..."
  response = DniPeru.query(dni)

  if response.success?
    puts "✅ Success!"
    puts ""
    puts "Results:"
    puts "  DNI: #{response.dni}"
    puts "  Nombres: #{response.nombres}"
    puts "  Apellido Paterno: #{response.apellido_paterno}"
    puts "  Apellido Materno: #{response.apellido_materno}"
    puts "  Nombre Completo: #{response.nombre_completo}"
    puts "  Provider: #{response.provider}"
    puts ""
    puts "Hash format:"
    puts "  #{response.to_h.inspect}"
    puts ""
    puts "Raw data:"
    puts "  #{response.raw_data.inspect}"
  else
    puts "⚠️  No data found"
  end
rescue DniPeru::InvalidDniError => e
  puts "❌ Invalid DNI: #{e.message}"
rescue DniPeru::UnauthorizedError => e
  puts "❌ Authentication Error: #{e.message}"
  puts "   Check your API key at https://decolecta.com/profile/"
rescue DniPeru::NotFoundError => e
  puts "❌ DNI Not Found: #{e.message}"
rescue DniPeru::ConnectionError => e
  puts "❌ Connection Error: #{e.message}"
rescue DniPeru::Error => e
  puts "❌ Error: #{e.message}"
  puts "   #{e.class}"
end

puts ""
puts "=" * 80
puts "Test complete!"
puts "=" * 80
