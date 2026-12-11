class Subject < ApplicationRecord
  has_many :exam_type_subjects, dependent: :destroy
  has_many :exam_types, through: :exam_type_subjects
  has_many :questions, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
