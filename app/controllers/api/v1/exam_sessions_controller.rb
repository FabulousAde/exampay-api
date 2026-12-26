module Api
  module V1
    class ExamSessionsController < ApplicationController
      before_action :authenticate!

      def create
        session = current_user.exam_sessions.create!(
          exam_type_id: params[:exam_type_id],
          subject_id: params[:subject_id],
          year: params[:year],
          started_at: Time.current
        )
        render json: exam_session_json(session), status: :created
      end

      def show
        session = current_user.exam_sessions.includes(attempts: [ :question, :question_option ]).find(params[:id])
        render json: exam_session_json(session)
      end

      private

      def exam_session_json(session)
        {
          id: session.id,
          exam_type: session.exam_type.name,
          subject: session.subject&.name,
          year: session.year,
          score: session.score,
          started_at: session.started_at,
          finished_at: session.finished_at,
          attempts: session.attempts.map { |attempt|
            {
              id: attempt.id,
              question_id: attempt.question_id,
              selected_option_id: attempt.question_option_id,
              is_correct: attempt.is_correct
            }
          }
        }
      end
    end
  end
end
