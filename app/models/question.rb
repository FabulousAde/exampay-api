class Question < ApplicationRecord
  belongs_to :exam_type
  belongs_to :subject
  has_many :question_options, dependent: :destroy
  has_many :attempts, dependent: :destroy

  validates :body, presence: true
  accepts_nested_attributes_for :question_options, allow_destroy: true
end
