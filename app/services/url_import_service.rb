# frozen_string_literal: true

# Service responsible for importing URLs from a text file
# Filters out excluded domains and ensures uniqueness
class UrlImportService
  include UrlValidator

  URL_PATTERN = %r{https?://\S+}
  # Pattern to match domain names (e.g., "example.com", "subdomain.example.com")
  DOMAIN_PATTERN = /\b(?:[a-z0-9](?:[a-z0-9-]{0,61}[a-z0-9])?\.)+[a-z]{2,}\b/i

  attr_reader :list, :file, :errors, :imported_count, :skipped_count

  def initialize(list:, file:)
    @list = list
    @file = file
    @errors = []
    @imported_count = 0
    @skipped_count = 0
  end

  def call
    return failure("No file provided") unless file_valid?

    urls = extract_urls
    filtered_urls = filter_and_deduplicate(urls)

    import_urls(filtered_urls)

    self
  end

  def success?
    @errors.empty?
  end

  def message
    if success?
      "Imported #{@imported_count} URLs. Skipped #{@skipped_count} (duplicates or excluded)."
    else
      @errors.join(", ")
    end
  end

  private

  def file_valid?
    @file.present? && @file.respond_to?(:read)
  end

  def failure(message)
    @errors << message
    self
  end

  def extract_urls
    content = @file.read

    # Extract full URLs (with http/https)
    full_urls = content.scan(URL_PATTERN)

    # Extract domain names and convert to URLs
    domains = content.scan(DOMAIN_PATTERN)
    domain_urls = domains.map { |domain| normalize_url(domain) }

    # Combine and deduplicate
    all_urls = (full_urls + domain_urls).uniq

    # Clean up URLs (remove trailing punctuation, etc.)
    all_urls.map { |url| clean_url(url) }.compact
  end

  def filter_and_deduplicate(urls)
    # Remove excluded domains
    valid_urls = self.class.filter_urls(urls)

    # Get existing URLs in this list
    existing_urls = @list.registers.pluck(:url)

    # Remove already existing URLs
    new_urls = valid_urls - existing_urls

    @skipped_count = urls.length - new_urls.length

    new_urls
  end

  def normalize_url(domain)
    # Remove common prefixes that might be captured
    domain = domain.gsub(/^www\./, "")

    # Add https:// if not present
    domain.start_with?("http://") || domain.start_with?("https://") ? domain : "https://#{domain}"
  end

  def clean_url(url)
    # Remove trailing punctuation and special characters
    cleaned = url.gsub(/[›»«\s]+$/, "").gsub(/[\s›»«]+/, "")

    # Remove trailing dots, commas, etc.
    cleaned = cleaned.gsub(/[.,;:!?]+$/, "")

    # Validate that it's a proper URL
    return nil if cleaned.blank?
    return nil unless cleaned.match?(/^https?:\/\//) || cleaned.match?(DOMAIN_PATTERN)

    cleaned
  end

  def import_urls(urls)
    urls.each do |url|
      register = @list.registers.build(url: url)
      if register.save
        @imported_count += 1
      else
        @errors << "Failed to import: #{url}"
      end
    end
  end
end
