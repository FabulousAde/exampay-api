module Api
  module V1
    class QuestionsController < ApplicationController
      before_action :authenticate!

      def index
        questions = Question.includes(:question_options, :subject)
          .where(exam_type_id: params[:exam_type_id])
        questions = questions.where(subject_id: params[:subject_id]) if params[:subject_id].present?
        questions = questions.where(year: params[:year]) if params[:year].present?
        questions = questions.limit(params.fetch(:limit, 15).to_i.clamp(1, 50))

        render json: questions.map { |question|
          {
            id: question.id,
            body: question.body,
            year: question.year,
            subject: question.subject.name,
            options: question.question_options.order(:label).map { |option|
              { id: option.id, label: option.label, body: option.body }
            }
          }
        }
      end
    end
  end
end
