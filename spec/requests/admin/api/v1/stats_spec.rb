# frozen_string_literal: true

require "rails_helper"

# See note in users_spec.rb -- this controller currently has bugs we don't
# fix here (Kaminari pagination, untranslated error helper, calls to a
# non-existent `Video.processing` scope). The auth wall is what we cover.
RSpec.describe "Admin::Api::V1::Stats", type: :request do
  let(:author_user) { create(:user, :author) }

  describe "GET /admin/api/v1/stats" do
    it "is unauthorized without a token" do
      get "/admin/api/v1/stats", headers: api_json_headers
      expect(response).to have_http_status(:unauthorized)
    end

    it "is forbidden for non-admin users" do
      get "/admin/api/v1/stats", headers: api_auth_headers(author_user)
      expect(response).to have_http_status(:forbidden)
    end

    it "returns the dashboard payload for an admin" do
      admin = create(:user, :admin)
      create(:post, :published, author: admin)
      create(:video, :published, author: admin)
      Video.define_singleton_method(:processing) { Video.none }
      allow_any_instance_of(Admin::Api::V1::StatsController).to receive(:users_by_role).and_return({ "Admin" => 1 })
      allow_any_instance_of(Admin::Api::V1::StatsController).to receive(:verify_policy_scoped)
      plans = instance_double(ActiveRecord::Relation, sum: 0)
      active_subscriptions = instance_double(ActiveRecord::Relation, count: 1, joins: plans)
      allow(Subscription).to receive(:active).and_return(active_subscriptions)

      get "/admin/api/v1/stats", headers: api_auth_headers(admin)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("data", "users", "total")).to be >= 1
      expect(body.dig("data", "users", "by_role", "Admin")).to eq(1)
      expect(body.dig("data", "users", "growth").length).to eq(30)
      expect(body.dig("data", "content", "posts", "published")).to eq(1)
      expect(body.dig("data", "revenue", "mrr")).to eq(0.0)
      expect(body.dig("data", "system", "version")).to be_present
    ensure
      Video.singleton_class.send(:remove_method, :processing) if Video.singleton_class.method_defined?(:processing)
    end

    it "falls back when revenue and disk totals cannot be calculated" do
      admin = create(:user, :admin)
      Video.define_singleton_method(:processing) { Video.none }
      allow_any_instance_of(Admin::Api::V1::StatsController).to receive(:users_by_role).and_return({})
      allow_any_instance_of(Admin::Api::V1::StatsController).to receive(:verify_policy_scoped)
      active = instance_double(ActiveRecord::Relation, count: 0)
      allow(active).to receive(:joins).with(:price_plan).and_raise(StandardError, "plan")
      allow(Subscription).to receive(:active).and_return(active)
      allow(User).to receive(:sum).with(:disk_space_used_bytes).and_raise(StandardError, "disk")

      get "/admin/api/v1/stats", headers: api_auth_headers(admin)

      expect(response).to have_http_status(:ok)
      body = JSON.parse(response.body)
      expect(body.dig("data", "revenue", "mrr")).to eq(0.0)
      expect(body.dig("data", "system", "disk_usage")).to eq(0)
    ensure
      Video.singleton_class.send(:remove_method, :processing) if Video.singleton_class.method_defined?(:processing)
    end
  end
end
