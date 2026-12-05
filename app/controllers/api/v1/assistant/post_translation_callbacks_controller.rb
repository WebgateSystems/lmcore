# frozen_string_literal: true

require "openssl"

module Api
  module V1
    module Assistant
      class PostTranslationCallbacksController < ApplicationController
        skip_before_action :verify_authenticity_token

        SIGNATURE_HEADER = "X-LM-Assistant-Signature"

        def create
          body = request.raw_post
          return head :unauthorized unless valid_signature?(body)

          payload = JSON.parse(body)
          run = DashboardJobRun.post_translation.find(payload.dig("metadata", "dashboard_job_run_id"))

          if payload["status"] == "completed"
            mark_completed(run, payload)
          else
            run.mark_failed!(error_message: payload["error_message"].presence || "Assistant translation failed", stage: "failed")
          end

          broadcast(run)
          head :ok
        rescue JSON::ParserError, ActiveRecord::RecordNotFound
          head :not_found
        end

        private

        def mark_completed(run, payload)
          translations = payload.dig("result", "translations") || {}
          run.mark_completed!(
            stage: "finished",
            payload: run.payload.merge(
              "assistant_job_id" => payload["assistant_job_id"],
              "result" => payload["result"] || {},
              "model" => payload["model"]
            ),
            stats: {
              processed: translations.size,
              created: 0,
              updated: translations.size,
              skipped: 0,
              errors: 0
            }
          )
        end

        def broadcast(run)
          Dashboard::PostTranslationChannel.broadcast_to(
            run,
            {
              id: run.id,
              status: run.status,
              stage: run.stage,
              error_message: run.error_message,
              translations: run.payload.dig("result", "translations") || {},
              warnings: run.payload.dig("result", "warnings") || [],
              finished_at: run.finished_at
            }
          )
        end

        def valid_signature?(body)
          secret = Settings.services.assistant.webhook_secret.to_s
          return false if secret.blank?

          expected = OpenSSL::HMAC.hexdigest("SHA256", secret, body)
          provided = request.headers[SIGNATURE_HEADER].to_s
          return false unless provided.bytesize == expected.bytesize

          ActiveSupport::SecurityUtils.secure_compare(expected, provided)
        end

        def skip_authorization?
          true
        end
      end
    end
  end
end
