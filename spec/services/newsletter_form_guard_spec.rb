# frozen_string_literal: true

require "rails_helper"

RSpec.describe NewsletterFormGuard do
  include ActiveSupport::Testing::TimeHelpers

  it "rejects a missing or forged token" do
    expect(described_class.human?(nil, ip: "203.0.113.4")).to be(false)
    expect(described_class.human?("not-a-token", ip: "203.0.113.4")).to be(false)
  end

  it "accepts a token only after it has aged, and ignores a blank address" do
    token = described_class.issue

    expect(described_class.human?(token, ip: "203.0.113.5")).to be(false)

    travel 2.seconds do
      expect(described_class.human?(token, ip: nil)).to be(true)
      expect(described_class.human?(token, ip: "203.0.113.5")).to be(true)
    end
  end

  it "stops accepting submissions from one address after the hourly limit" do
    cache = ActiveSupport::Cache::MemoryStore.new
    allow(Rails).to receive(:cache).and_return(cache)
    token = described_class.issue

    travel 2.seconds do
      10.times { expect(described_class.human?(token, ip: "203.0.113.6")).to be(true) }
      expect(described_class.human?(token, ip: "203.0.113.6")).to be(false)
    end
  end

  it "treats a cache failure as not throttled" do
    allow(Rails.cache).to receive(:increment).and_raise(StandardError)
    token = described_class.issue

    travel 2.seconds do
      expect(described_class.human?(token, ip: "203.0.113.7")).to be(true)
    end
  end
end
