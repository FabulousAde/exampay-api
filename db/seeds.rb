# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end
waec = ExamType.find_or_create_by!(name: "WAEC")
jamb = ExamType.find_or_create_by!(name: "JAMB")

mathematics = Subject.find_or_create_by!(name: "Mathematics")
english = Subject.find_or_create_by!(name: "English")

ExamTypeSubject.find_or_create_by!(exam_type: waec, subject: mathematics)
ExamTypeSubject.find_or_create_by!(exam_type: waec, subject: english)
ExamTypeSubject.find_or_create_by!(exam_type: jamb, subject: mathematics)
ExamTypeSubject.find_or_create_by!(exam_type: jamb, subject: english)

question = Question.find_or_create_by!(
  exam_type: jamb,
  subject: mathematics,
  year: 2024,
  body: "What is 2 + 2?"
) do |record|
  record.save!
end

question.question_options.find_or_create_by!(label: "A", body: "3")
question.question_options.find_or_create_by!(label: "B", body: "4", correct: true)
question.question_options.find_or_create_by!(label: "C", body: "5")
question.question_options.find_or_create_by!(label: "D", body: "6")
