module Api
  module V1
    class SubjectsController < ApplicationController
      def index
        render json: Subject.order(:name).map { |subject|
          { id: subject.id, name: subject.name }
        }
      end
    end
  end
end
