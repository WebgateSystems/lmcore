ENV["BUNDLE_GEMFILE"] ||= File.expand_path("../Gemfile", __dir__)

require "bundler/setup" # Set up gems listed in the Gemfile.

# Ruby 4 raises when Bootsnap serializes instruction sequences while coverage
# is active. Specs start SimpleCov before Rails boots, so keep Bootsnap out of
# test boot and leave the cache enabled for development/production.
require "bootsnap/setup" unless ENV["RAILS_ENV"] == "test"
