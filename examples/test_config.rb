#!/usr/bin/env ruby
# Test your Decolecta API configuration
# Usage: ruby examples/test_config.rb

require "bundler/setup"
require "dni_peru"

puts "=" * 60
puts "DNI Peru Gem - Configuration Test"
puts "=" * 60
puts ""

# Check if API key is set
api_key = ENV.fetch("DECOLECTA_API_KEY", nil)

if api_key.nil? || api_key.empty?
  puts "❌ ERROR: DECOLECTA_API_KEY environment variable not set"
  puts ""
  puts "To fix this:"
  puts "  1. Get your API key from: https://decolecta.com/profile/"
  puts "  2. Set it as environment variable:"
  puts "     export DECOLECTA_API_KEY='your-api-key-here'"
  puts ""
  exit 1
end

puts "✓ API key found in environment"
puts ""

# Configure the gem
DniPeru.configure do |config|
  config.set_api_key(:decolecta, api_key)
  config.timeout = 30
end

puts "✓ Gem configured successfully"
puts ""

# Test with a sample DNI (you can change this)
test_dni = ARGV[0] || "12345678"

puts "Testing with DNI: #{test_dni}"
puts "-" * 60

begin
  response = DniPeru.query(test_dni)

  if response.success?
    puts "✓ API connection successful!"
    puts ""
    puts "Response details:"
    puts "  DNI: #{response.dni}"
    puts "  Nombres: #{response.nombres}"
    puts "  Apellido Paterno: #{response.apellido_paterno}"
    puts "  Apellido Materno: #{response.apellido_materno}"
    puts "  Nombre Completo: #{response.nombre_completo}"
    puts "  Provider: #{response.provider}"
    puts ""
    puts "✓ Everything is working correctly!"
  else
    puts "⚠ API responded but no data found"
  end
rescue DniPeru::UnauthorizedError => e
  puts "❌ Authentication Error"
  puts "   #{e.message}"
  puts ""
  puts "Please check:"
  puts "  1. Your API key is correct"
  puts "  2. Your API key is active at https://decolecta.com/profile/"
rescue DniPeru::NotFoundError
  puts "⚠ DNI not found in database"
  puts "   This is normal if the DNI doesn't exist"
  puts "   Try with a different DNI number"
rescue DniPeru::InvalidDniError => e
  puts "❌ Invalid DNI format"
  puts "   #{e.message}"
  puts "   DNI must be exactly 8 digits"
rescue DniPeru::RateLimitError => e
  puts "⚠ Rate limit exceeded"
  puts "   #{e.message}"
  puts "   Please wait a moment before trying again"
rescue DniPeru::ConnectionError => e
  puts "❌ Connection Error"
  puts "   #{e.message}"
  puts ""
  puts "Please check:"
  puts "  1. Your internet connection"
  puts "  2. Decolecta service status"
rescue DniPeru::ApiError => e
  puts "❌ API Error"
  puts "   #{e.message}"
rescue StandardError => e
  puts "❌ Unexpected Error"
  puts "   #{e.class}: #{e.message}"
  puts ""
  puts "   Please report this issue at:"
  puts "   https://github.com/rubenpazch/dni-peru/issues"
end

puts ""
puts "=" * 60
puts "Test complete"
puts "=" * 60
