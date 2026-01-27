# frozen_string_literal: true

# Test script to verify Scraping functionality
# Run with: docker compose exec web_scraping_web_tool rails runner test_scraping.rb

puts "=" * 80
puts "TESTING SCRAPING FUNCTIONALITY"
puts "=" * 80

# Find the list
list = List.first
unless list
  puts "No list found. Please run test_import.rb first."
  exit
end

puts "Using list: #{list.name} (ID: #{list.id})"
registers = list.registers.where("title IS NULL OR title = ''")
puts "Registers to scrape: #{registers.count}"

if registers.empty?
  puts "No registers to scrape. All registers already have data."
  exit
end

puts "\nStarting scraping jobs..."
puts "-" * 80

registers.each do |register|
  puts "Enqueuing job for: #{register.url}"
  ScrapeWebsiteJob.perform_later(register.id)
end

puts "\nJobs enqueued. Waiting for processing..."
puts "-" * 80

# Wait for jobs to process (simple polling)
max_retries = 30
retries = 0

while retries < max_retries
  sleep 2
  scraped_count = list.registers.where.not(title: nil).count
  puts "Scraped registers: #{scraped_count} / #{list.registers.count}"

  if scraped_count == list.registers.count
    puts "\nAll registers scraped successfully!"
    break
  end

  retries += 1
end

if retries >= max_retries
  puts "\nTimeout waiting for scraping to complete."
end

puts "\nRESULTS:"
puts "-" * 80
list.registers.each do |register|
  puts "URL: #{register.url}"
  puts "Title: #{register.title}"
  puts "Description: #{register.description&.truncate(50)}"
  puts "-" * 40
end

puts "\n" + "=" * 80
puts "TEST COMPLETED"
puts "=" * 80
