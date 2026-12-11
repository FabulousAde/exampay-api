module Api
  module V1
    class AttemptsController < ApplicationController
      before_action :authenticate!

      def create
        session = current_user.exam_sessions.find(params[:exam_session_id])
        question = Question.find(params[:question_id])

        unless question.exam_type_id == session.exam_type_id
          return render json: { error: "Question does not belong to this exam" }, status: :unprocessable_entity
        end

        option = params[:question_option_id].present? ?
          question.question_options.find(params[:question_option_id]) : nil

        Attempt.transaction do
          attempt = session.attempts.find_or_initialize_by(question_id: question.id)
          attempt.question_option = option
          attempt.save!

          total = session.attempts.count
          correct = session.attempts.where(is_correct: true).count
          session.update!(finished_at: params[:finished] ? Time.current : nil,
                          score: total.positive? ? ((correct.to_f / total) * 100).round : 0)

          render json: {
            id: attempt.id,
            is_correct: attempt.is_correct,
            score: session.score
          }, status: :created
        end
      end
    end
  end
end
