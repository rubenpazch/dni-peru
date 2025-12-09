#!/usr/bin/env ruby
# Diagnostic script to test Decolecta API
# Usage: ruby debug_api.rb YOUR_API_KEY DNI_NUMBER

require "bundler/setup"
require "faraday"
require "json"

api_key = ARGV[0]
dni = ARGV[1] || "12345678"

if api_key.nil? || api_key.empty?
  puts "❌ Usage: ruby debug_api.rb YOUR_API_KEY [DNI_NUMBER]"
  puts "   Example: ruby debug_api.rb abc123xyz 12345678"
  exit 1
end

puts "=" * 80
puts "Decolecta API Diagnostic Test"
puts "=" * 80
puts "API Key: #{api_key[0..10]}..."
puts "DNI: #{dni}"
puts "=" * 80
puts ""

# Test 1: Direct API call
puts "Test 1: Direct API Request"
puts "-" * 80

base_url = "https://api.decolecta.com/v1/reniec/dni"

begin
  conn = Faraday.new do |f|
    f.adapter Faraday.default_adapter
    f.options.timeout = 30
  end

  puts "Request URL: #{base_url}?numero=#{dni}"
  puts "Authorization: Bearer #{api_key[0..10]}..."
  puts ""

  response = conn.get(base_url) do |req|
    req.params["numero"] = dni
    req.headers["Authorization"] = "Bearer #{api_key}"
    req.headers["Accept"] = "application/json"
  end

  puts "Response Status: #{response.status}"
  puts "Response Headers:"
  response.headers.each do |key, value|
    puts "  #{key}: #{value}"
  end
  puts ""
  puts "Response Body:"
  puts response.body
  puts ""

  if response.status == 200
    begin
      data = JSON.parse(response.body, symbolize_names: true)
      puts "✅ Success! Parsed JSON:"
      puts JSON.pretty_generate(data)
    rescue JSON::ParserError => e
      puts "⚠️  Warning: Response is not valid JSON"
      puts "Error: #{e.message}"
    end
  else
    puts "❌ Error Response:"
    case response.status
    when 401
      puts "   - Invalid or missing API key"
      puts "   - Check your API key at: https://decolecta.com/profile/"
    when 404
      puts "   - DNI not found in database"
      puts "   - Try a different DNI number"
    when 429
      puts "   - Rate limit exceeded"
      puts "   - Wait a moment and try again"
    when 500, 502, 503
      puts "   - Server error"
      puts "   - The API service might be down"
    else
      puts "   - Unexpected error code: #{response.status}"
    end
  end
rescue Faraday::ConnectionFailed => e
  puts "❌ Connection Failed"
  puts "Error: #{e.message}"
  puts "Check your internet connection and API service status"
rescue Faraday::TimeoutError => e
  puts "❌ Request Timeout"
  puts "Error: #{e.message}"
  puts "The API is taking too long to respond"
rescue StandardError => e
  puts "❌ Unexpected Error"
  puts "Error: #{e.class}: #{e.message}"
  puts e.backtrace.first(5)
end

puts ""
puts "=" * 80

# Test 2: Try alternative endpoint format
puts "Test 2: Testing Alternative Endpoint Formats"
puts "-" * 80

alternative_urls = [
  "https://api.decolecta.com/v1/reniec/dni?numero=#{dni}",
  "https://api.decolecta.com/v1/dni?numero=#{dni}",
  "https://api.decolecta.com/reniec/dni?numero=#{dni}"
]

alternative_urls.each_with_index do |url, index|
  puts "\n#{index + 1}. Testing: #{url}"

  begin
    conn = Faraday.new
    response = conn.get(url) do |req|
      req.headers["Authorization"] = "Bearer #{api_key}"
      req.headers["Accept"] = "application/json"
    end

    puts "   Status: #{response.status}"
    if response.status == 200
      puts "   ✅ This endpoint works!"
      puts "   Body: #{response.body[0..100]}..."
    end
  rescue StandardError => e
    puts "   ❌ Error: #{e.message}"
  end
end

puts ""
puts "=" * 80
puts "Diagnostic complete!"
puts ""
puts "Next steps:"
puts "1. If 401: Check your API key at https://decolecta.com/profile/"
puts "2. If 404: Try a real DNI number (8 digits)"
puts "3. If connection error: Check API status or try later"
puts "4. If successful: Use that exact endpoint format in the gem"
puts "=" * 80
