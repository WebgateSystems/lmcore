# frozen_string_literal: true

class BlogNewsletterSubscriptionsController < ApplicationController
  skip_after_action :verify_authorized
  skip_after_action :verify_policy_scoped

  before_action :set_blog_owner
  before_action :ensure_not_banned_for_blog!

  def create
    if bot_submission?
      set_blog_flash(:notice, subscribed_message)
      redirect_to return_path and return
    end

    email = submitted_email
    subscriber = matched_user(email)
    if subscriber&.banned_from_blog?(@blog_owner)
      set_blog_flash(:alert, t("themes.am.comments.banned_from_blog", default: "You are permanently banned from this blog."))
      redirect_to return_path and return
    end

    subscription = NewsletterSubscription.where(blog_owner: @blog_owner).where("LOWER(email) = ?", email).first_or_initialize
    subscription.email = email
    subscription.user = subscriber if subscriber

    if subscription.save
      set_blog_flash(:notice, subscribed_message)
    else
      set_blog_flash(:alert, subscription.errors.full_messages.to_sentence)
    end

    redirect_to return_path
  end

  private

  def set_blog_owner
    @blog_owner = User.active.find_by!(username: params[:blog_slug])
  end

  def return_path
    candidate = params[:return_to].to_s
    if candidate.start_with?("/") && !candidate.start_with?("//")
      candidate
    else
      blog_path(blog_slug: @blog_owner.username)
    end
  end

  def ensure_not_banned_for_blog!
    return unless current_user&.banned_from_blog?(@blog_owner)

    set_blog_flash(:alert, t("themes.am.comments.banned_from_blog", default: "You are permanently banned from this blog."))
    redirect_to return_path
  end

  def submitted_email
    raw = params.dig(:newsletter_subscription, :email).to_s
    raw = current_user.email.to_s if raw.blank? && current_user
    raw.strip.downcase
  end

  def matched_user(email)
    return if email.blank?
    return current_user if current_user&.email.to_s.casecmp?(email)

    User.find_by("LOWER(email) = ?", email)
  end

  # Guests only. A filled honeypot or a missing/instant token looks like a
  # person who subscribed, and nothing is stored.
  def bot_submission?
    return false if current_user

    params[:company].present? || !NewsletterFormGuard.human?(params[:newsletter_form_token], ip: request.remote_ip)
  end

  def subscribed_message
    t("themes.am.newsletter.subscribed", default: "Zapisano do newslettera.")
  end
end
