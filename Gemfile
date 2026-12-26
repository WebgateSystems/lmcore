source "https://rubygems.org"

ruby "4.0.10"

gem "rails", "~> 8.1.2", ">= 8.1.2.1" # CVE-2026-33658 (Active Storage proxy DoS)
gem "rails-i18n"
gem "propshaft"
gem "pg", "~> 1.1"
gem "puma", "~> 7.2", ">= 7.2.4"
gem "jsbundling-rails"
gem "turbo-rails"
gem "stimulus-rails"
gem "jbuilder"
gem "bootsnap", ">= 1.27.1", require: false
gem "mjml-rails", "~> 4.12"
gem "mrml", "~> 1.10" # Rust MJML parser - faster, no Node.js required

# Action Text's own constraint still allows Trix releases with stored XSS.
gem "action_text-trix", ">= 2.1.20"

# Configuration
gem "config"

# Authentication & Authorization
gem "devise", ">= 5.0.4" # CVE-2026-32700 / CVE-2026-40295
gem "devise-jwt"
gem "omniauth", ">= 2.4.3"
gem "omniauth-rails_csrf_protection"
gem "omniauth-google-oauth2"
gem "omniauth-facebook"
gem "omniauth-apple"
gem "doorkeeper", ">= 5.9.10"
gem "doorkeeper-openid_connect", ">= 2.1.1"
gem "pundit"
gem "bcrypt", "~> 3.1.7", ">= 3.1.22" # CVE-2026-33306 (zero-iteration overflow on JRuby)

# API Documentation
gem "rswag-api"
gem "rswag-ui"

# Background Jobs
gem "redis", ">= 4.0.1"
gem "sidekiq", "~> 8.1"
gem "connection_pool", "~> 3.0"

# File Uploads
gem "carrierwave", "~> 3.0", ">= 3.1.5"
gem "mini_magick"
gem "rubyzip", ">= 3.9.0"

# Views & Templates
gem "slim-rails"
gem "liquid"

# Markdown rendering for post content
gem "redcarpet", "~> 3.6"

# I18n & Translations
gem "mobility", "~> 1.3"
gem "mobility-ransack"

# Search
gem "pg_search"
gem "elasticsearch", "~> 9.3"
gem "searchkick"

# Caching & Performance
gem "oj", ">= 3.17.8"
gem "multi_json"

# UUID support for PostgreSQL
gem "pgcrypto"

# Pagination
gem "pagy", "~> 43.5"

# Soft delete
gem "discard", "~> 1.3"

# State machines
gem "aasm"

# HTTP clients
gem "faraday", ">= 2.15.1" # CVE-2026-25765 / CVE-2026-33637 / CVE-2026-54297
gem "faraday-retry"

# Pinned transitive dependencies — these are pulled in by Rails / Sidekiq /
# Nokogiri etc., but we hard-pin minimum versions here so `bundler-audit`
# stays green on CI without waiting for an upstream release.
gem "rack", ">= 3.2.5" # CVE-2026-22860 (directory traversal), CVE-2026-25500 (XSS)
gem "nokogiri", ">= 1.19.1" # GHSA-wx95-c6cv-8532 (xmlC14NExecute return value)
gem "loofah", ">= 2.25.1" # GHSA-46fp-8f5p-pf2m (allowed_uri? bypass)
gem "json", ">= 2.19.2" # CVE-2026-33210 (format string injection)
gem "crass", ">= 1.0.10", require: false
gem "psych", ">= 5.5.4", require: false
gem "rdoc", ">= 8.2.0", require: false

# Observability
gem "lograge"
gem "semantic_logger"

# Security
gem "rack-attack"
gem "secure_headers", ">= 7.3.0"
gem "factory_bot_rails"
gem "faker"

group :development, :test do
  gem "debug", platforms: %i[mri windows], require: "debug/prelude"
  gem "bundler-audit", require: false
  gem "brakeman", require: false
  gem "rubocop-rails-omakase", require: false

  # Testing
  gem "rspec-rails", "~> 7.0"
  gem "rswag-specs"
  gem "shoulda-matchers"
  gem "database_cleaner-active_record"
end

group :development do
  # 1.1.2 writes the health report to stderr. 1.2.0 uses Kernel#warn, which stays silent when warnings are off.
  gem "i18n-tasks", "1.1.2", require: false
  gem "web-console"
  gem "annotaterb"
  gem "letter_opener", github: "ryanb/letter_opener"
  gem "bullet"
  gem "rack-mini-profiler", ">= 5.0.2"

  # Deployment
  gem "capistrano", "~> 3.20", require: false
  gem "capistrano-rails", "~> 1.6", require: false
  gem "capistrano-bundler", require: false
  gem "capistrano3-puma", github: "seuros/capistrano-puma"
  gem "capistrano-hook", require: false
  gem "capistrano-nvm", require: false
  gem "capistrano-rvm"
end

group :test do
  gem "simplecov", ">= 1.3.3", require: false
  gem "webmock"
  gem "vcr"
  gem "timecop"
  gem "pundit-matchers"
  gem "capybara"
  gem "selenium-webdriver"
end
