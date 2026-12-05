# frozen_string_literal: true

require "rails_helper"

RSpec.describe Assistant::PostTranslationClient do
  subject(:client) { described_class.new(base_url: "http://assistant.test", token: "secret") }

  describe "#enqueue" do
    it "posts async translation payload to the assistant service" do
      request = Struct.new(:headers, :body).new({}, nil)
      response = instance_double(Faraday::Response,
        success?: true,
        body: { data: { job_id: "assistant-job-id", status: "queued" } }.to_json)
      allow(Faraday).to receive(:post).and_yield(request).and_return(response)

      result = client.enqueue(
        source_locale: "pl",
        target_locales: %w[en],
        content_format: "markdown",
        content: { title: "Cześć" },
        metadata: { post_id: 1 }
      )

      expect(Faraday).to have_received(:post).with("http://assistant.test/api/v1/assistant/translations")
      expect(request.headers["Authorization"]).to eq("Bearer secret")
      expect(JSON.parse(request.body).dig("translation", "target_locales")).to eq([ "en" ])
      expect(JSON.parse(request.body).dig("translation", "callback", "url")).to eq("http://core.test/api/v1/assistant/post_translation_callbacks")
      expect(result["job_id"]).to eq("assistant-job-id")
    end

    it "raises a readable error when token is missing" do
      missing_token_client = described_class.new(base_url: "http://assistant.test", token: nil)

      expect do
        missing_token_client.enqueue(
          source_locale: "pl",
          target_locales: %w[en],
          content_format: "markdown",
          content: { title: "Cześć" }
        )
      end.to raise_error(described_class::Error, /LM_ASSISTANT_TOKEN/)
    end

    it "raises a readable error for non-success responses" do
      response = instance_double(Faraday::Response, success?: false, body: { errors: [ "not authorized" ] }.to_json)
      allow(Faraday).to receive(:post).and_return(response)

      expect do
        client.enqueue(
          source_locale: "pl",
          target_locales: %w[en],
          content_format: "markdown",
          content: { title: "Cześć" }
        )
      end.to raise_error(described_class::Error, /not authorized/)
    end
  end
end
