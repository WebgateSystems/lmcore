# frozen_string_literal: true

class NewsletterSubscription < ApplicationRecord
  belongs_to :blog_owner, class_name: "User", inverse_of: :newsletter_subscriptions_received
  belongs_to :user, inverse_of: :newsletter_subscriptions, optional: true

  before_validation :normalize_email

  validates :email, presence: true, length: { maximum: 254 }, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :email, uniqueness: { scope: :blog_owner_id, case_sensitive: false }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
