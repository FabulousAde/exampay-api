class ExamType < ApplicationRecord
  has_many :exam_type_subjects, dependent: :destroy
  has_many :subjects, through: :exam_type_subjects
  has_many :exam_sessions, dependent: :destroy
  has_many :questions, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
