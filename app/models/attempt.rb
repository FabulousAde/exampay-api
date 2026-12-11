class Attempt < ApplicationRecord
  belongs_to :exam_session
  belongs_to :question
  belongs_to :question_option, optional: true

  before_save :mark_correctness

  private

  def mark_correctness
    self.is_correct = question_option&.correct == true
  end
end
