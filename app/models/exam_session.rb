class ExamSession < ApplicationRecord
  belongs_to :user
  belongs_to :exam_type
  belongs_to :subject, optional: true
  has_many :attempts, dependent: :destroy

  validates :started_at, presence: true
end
