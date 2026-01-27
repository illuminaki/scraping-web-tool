# frozen_string_literal: true

# Test script to verify URL import functionality
# Run with: docker compose exec web_scraping_web_tool rails runner test_import.rb

puts "=" * 80
puts "TESTING URL IMPORT SERVICE"
puts "=" * 80

# Find or create a test list
list = List.first || List.create!(name: "Test List", location: "Test Location")
puts "\nUsing list: #{list.name} (ID: #{list.id})"
puts "Initial register count: #{list.registers.count}"

# Simulate file upload
file_path = Rails.root.join('test_urls.txt')
file = File.open(file_path)

puts "\nImporting URLs from: #{file_path}"
puts "-" * 80

# Run the service
service = UrlImportService.new(list: list, file: file)
result = service.call

puts "\nRESULTS:"
puts "-" * 80
puts "Success: #{result.success?}"
puts "Message: #{result.message}"
puts "Imported: #{result.imported_count}"
puts "Skipped: #{result.skipped_count}"

if result.errors.any?
  puts "\nErrors:"
  result.errors.each { |error| puts "  - #{error}" }
end

puts "\nFinal register count: #{list.registers.count}"
puts "\nImported URLs:"
puts "-" * 80
list.registers.order(created_at: :desc).limit(10).each_with_index do |register, index|
  puts "#{index + 1}. #{register.url}"
end

file.close

puts "\n" + "=" * 80
puts "TEST COMPLETED"
puts "=" * 80
