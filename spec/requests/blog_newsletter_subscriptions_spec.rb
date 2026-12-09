# frozen_string_literal: true

require "rails_helper"

RSpec.describe "BlogNewsletterSubscriptions", type: :request do
  include ActiveSupport::Testing::TimeHelpers

  let!(:blog_owner) { create(:user, username: "owner_newsletter") }
  let!(:subscriber) { create(:user, email: "subscriber@example.com") }

  describe "POST /blogs/:blog_slug/newsletter_subscriptions" do
    it "stores an email address without an account" do
      token = NewsletterFormGuard.issue

      expect do
        travel 2.seconds do
          post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
            newsletter_subscription: { email: "Czytelnik@Example.com" },
            newsletter_form_token: token,
            return_to: "/blogs/#{blog_owner.username}/pages/program"
          }
        end
      end.to change(NewsletterSubscription, :count).by(1)

      expect(response).to redirect_to("/blogs/#{blog_owner.username}/pages/program")
      record = NewsletterSubscription.order(:created_at).last
      expect(record.email).to eq("czytelnik@example.com")
      expect(record.user).to be_nil
      expect(record.blog_owner).to eq(blog_owner)
    end

    it "links the subscription when the email already belongs to an account" do
      token = NewsletterFormGuard.issue

      travel 2.seconds do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
          newsletter_subscription: { email: subscriber.email },
          newsletter_form_token: token
        }
      end

      expect(NewsletterSubscription.order(:created_at).last.user).to eq(subscriber)
    end

    it "does not store a submission that fills the hidden field or arrives too fast" do
      token = NewsletterFormGuard.issue

      expect do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
          newsletter_subscription: { email: "bot@example.com" },
          newsletter_form_token: token,
          company: "Acme"
        }
      end.not_to change(NewsletterSubscription, :count)

      expect do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
          newsletter_subscription: { email: "fast@example.com" },
          newsletter_form_token: token
        }
      end.not_to change(NewsletterSubscription, :count)

      expect(response).to redirect_to(blog_path(blog_slug: blog_owner.username))
    end

    it "creates subscription for current user email" do
      sign_in subscriber

      expect do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
          return_to: "/blogs/#{blog_owner.username}/videos"
        }
      end.to change(NewsletterSubscription, :count).by(1)

      expect(response).to redirect_to("/blogs/#{blog_owner.username}/videos")
      record = NewsletterSubscription.order(:created_at).last
      expect(record.blog_owner).to eq(blog_owner)
      expect(record.user).to eq(subscriber)
      expect(record.email).to eq(subscriber.email)
    end

    it "shows the themed success flash only on the redirected render" do
      sign_in subscriber
      message = I18n.t("themes.am.newsletter.subscribed", default: "Zapisano do newslettera.")

      post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username)
      follow_redirect!

      expect(response.body).to include(message)

      get blog_path(blog_slug: blog_owner.username)

      expect(response.body).not_to include(message)
    end

    it "does not duplicate existing subscription for same blog and email" do
      sign_in subscriber
      create(:newsletter_subscription, blog_owner: blog_owner, user: subscriber, email: subscriber.email)

      expect do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username)
      end.not_to change(NewsletterSubscription, :count)

      expect(response).to redirect_to(blog_path(blog_slug: blog_owner.username))
      expect(flash[:notice]).to include("text", "token")
      expect(flash[:notice]["text"]).to eq(I18n.t("themes.am.newsletter.subscribed", default: "Zapisano do newslettera."))
      expect(flash[:notice]["token"]).to be_present
    end

    it "rejects an email that does not look like an address" do
      token = NewsletterFormGuard.issue

      expect do
        travel 2.seconds do
          post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
            newsletter_subscription: { email: "not-an-email" },
            newsletter_form_token: token
          }
        end
      end.not_to change(NewsletterSubscription, :count)

      expect(response).to redirect_to(blog_path(blog_slug: blog_owner.username))
      expect(flash[:alert]["text"]).to be_present
    end

    it "does not store an address that belongs to someone banned from the blog" do
      banned = create(:user, email: "banned-reader@example.com")
      create(:blog_ban, blog_owner: blog_owner, user: banned, banned_by: blog_owner, active: true, permanent: true)
      token = NewsletterFormGuard.issue

      expect do
        travel 2.seconds do
          post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username), params: {
            newsletter_subscription: { email: banned.email },
            newsletter_form_token: token,
            return_to: "//blogs/#{blog_owner.username}"
          }
        end
      end.not_to change(NewsletterSubscription, :count)

      expect(response).to redirect_to(blog_path(blog_slug: blog_owner.username))
      expect(flash[:alert]["text"]).to be_present
    end

    it "blocks banned users from subscribing" do
      sign_in subscriber
      create(:blog_ban, blog_owner: blog_owner, user: subscriber, banned_by: blog_owner, active: true, permanent: true)

      expect do
        post blog_newsletter_subscriptions_path(blog_slug: blog_owner.username)
      end.not_to change(NewsletterSubscription, :count)

      expect(response).to redirect_to(blog_path(blog_slug: blog_owner.username))
      expect(flash[:alert]).to include("text", "token")
      expect(flash[:alert]["text"]).to be_present
      expect(flash[:alert]["token"]).to be_present
    end
  end
end
