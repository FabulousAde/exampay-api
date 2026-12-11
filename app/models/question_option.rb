class QuestionOption < ApplicationRecord
  belongs_to :question

  validates :label, :body, presence: true
end
