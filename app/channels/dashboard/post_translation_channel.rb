# frozen_string_literal: true

module Dashboard
  class PostTranslationChannel < ApplicationCable::Channel
    def subscribed
      run = current_user.dashboard_job_runs.post_translation.find(params[:run_id])
      stream_for run
    rescue ActiveRecord::RecordNotFound
      reject
    end
  end
end
