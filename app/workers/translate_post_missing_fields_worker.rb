# frozen_string_literal: true

class TranslatePostMissingFieldsWorker < ApplicationWorker
  sidekiq_options queue: :low

  def perform(user_id, post_id, job_run_id)
    user = User.find_by(id: user_id)
    post = Post.find_by(id: post_id, author_id: user_id)
    return unless user && post

    job_run = DashboardJobRun.find_by(id: job_run_id, user: user, post: post, job_type: "post_translation")
    return unless job_run

    request = job_run.payload.fetch("request")
    target_locales = Array(request["target_locales"])

    job_run.mark_running!(stage: "dispatching_assistant")

    result = Assistant::PostTranslationClient.new.enqueue(
      source_locale: request.fetch("source_locale"),
      target_locales: target_locales,
      content: request.fetch("content"),
      content_format: request["content_format"].presence || "html",
      metadata: {
        post_id: post.id,
        blog_user_id: user.id,
        requested_by_id: request["requested_by_id"],
        dashboard_job_run_id: job_run.id
      }
    )

    job_run.update!(
      stage: "waiting_assistant",
      status: "running",
      payload: job_run.payload.merge("assistant_job_id" => result["job_id"])
    )
  rescue StandardError => e
    job_run&.mark_failed!(error_message: e.message, stage: "failed")
    raise
  end
end
