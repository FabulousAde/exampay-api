class ExamTypeSubject < ApplicationRecord
  belongs_to :exam_type
  belongs_to :subject
end
