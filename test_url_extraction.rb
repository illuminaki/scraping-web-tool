#!/usr/bin/env ruby
# frozen_string_literal: true

# Script to test URL extraction from the test file
# This simulates what UrlImportService does

URL_PATTERN = %r{https?://\S+}
DOMAIN_PATTERN = /\b(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,}\b/i

def normalize_url(domain)
  domain = domain.gsub(/^www\./, '')
  domain.start_with?('http://') || domain.start_with?('https://') ? domain : "https://#{domain}"
end

def clean_url(url)
  cleaned = url.gsub(/[›»«\s]+$/, '').gsub(/[\s›»«]+/, '')
  cleaned = cleaned.gsub(/[.,;:!?]+$/, '')
  return nil if cleaned.empty?
  return nil unless cleaned.match?(/^https?:\/\//) || cleaned.match?(DOMAIN_PATTERN)
  cleaned
end

file_path = File.join(__dir__, 'test_urls.txt')
content = File.read(file_path)

puts "=" * 80
puts "TESTING URL EXTRACTION"
puts "=" * 80
puts "\nOriginal content length: #{content.length} characters"
puts "\n" + "=" * 80

# Extract URLs using the same pattern as UrlImportService
full_urls = content.scan(URL_PATTERN)
domains = content.scan(DOMAIN_PATTERN)
domain_urls = domains.map { |domain| normalize_url(domain) }
all_urls = (full_urls + domain_urls).uniq
urls = all_urls.map { |url| clean_url(url) }.compact

puts "\nExtracted Full URLs (#{full_urls.length}):"
puts "-" * 80
full_urls.each_with_index do |url, index|
  puts "#{index + 1}. #{url}"
end

puts "\n\nExtracted Domains (#{domains.length}):"
puts "-" * 80
domains.uniq.each_with_index do |domain, index|
  puts "#{index + 1}. #{domain}"
end

puts "\n\nFinal Cleaned URLs (#{urls.length}):"
puts "=" * 80
urls.each_with_index do |url, index|
  puts "#{index + 1}. #{url}"
end

puts "\n" + "=" * 80
puts "SUMMARY"
puts "=" * 80
puts "Full URLs found: #{full_urls.length}"
puts "Domains found: #{domains.length}"
puts "Total unique URLs after cleaning: #{urls.length}"
puts "=" * 80
