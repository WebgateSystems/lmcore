# frozen_string_literal: true

# Invisible checks for the public newsletter form: a signed timestamp so a
# submission cannot be instant, plus a short per-address ceiling.
class NewsletterFormGuard
  PURPOSE = "newsletter-form"
  MIN_AGE = 1
  MAX_AGE = 6.hours
  HOURLY_LIMIT = 10

  def self.issue
    Rails.application.message_verifier(PURPOSE).generate(Time.current.to_i, expires_in: MAX_AGE)
  end

  def self.human?(token, ip:)
    return false if token.blank? || throttled?(ip)

    issued_at = Rails.application.message_verifier(PURPOSE).verified(token)
    return false if issued_at.nil?

    age = Time.current.to_i - issued_at.to_i
    age >= MIN_AGE
  end

  def self.throttled?(ip)
    return false if ip.blank?

    count = Rails.cache.increment("newsletter-form:#{ip}", 1, expires_in: 1.hour)
    count.to_i > HOURLY_LIMIT
  rescue StandardError
    false
  end
end
