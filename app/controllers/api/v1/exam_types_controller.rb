module Api
  module V1
    class ExamTypesController < ApplicationController
      def index
        render json: ExamType.includes(:subjects).order(:name).map { |exam_type|
          exam_type_json(exam_type)
        }
      end

      def show
        exam_type = ExamType.includes(:subjects).find(params[:id])
        render json: exam_type_json(exam_type)
      end

      private

      def exam_type_json(exam_type)
        {
          id: exam_type.id,
          name: exam_type.name,
          subjects: exam_type.subjects.order(:name).map { |subject|
            { id: subject.id, name: subject.name }
          }
        }
      end
    end
  end
end
