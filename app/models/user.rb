class User < ApplicationRecord
  has_secure_password

  enum :role, { student: "student", teacher: "teacher", admin: "admin" }

  has_many :exam_sessions, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
end
