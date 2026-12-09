# frozen_string_literal: true

class AllowAnonymousNewsletterSubscriptions < ActiveRecord::Migration[8.1]
  def change
    change_column_null :newsletter_subscriptions, :user_id, true
  end
end
