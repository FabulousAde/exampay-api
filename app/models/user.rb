class User < ApplicationRecord
  attr_accessor :password, :password_confirmation

  before_validation :hash_password, if: :password
  validate :password_confirmation_matches, if: :password_confirmation

  enum :role, { student: "student", teacher: "teacher", admin: "admin" }

  has_many :exam_sessions, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password_digest, presence: true

  def authenticate(candidate)
    return false if password_digest.blank? || candidate.blank?

    salt, stored_hash = password_digest.split("$", 2)
    return false if salt.blank? || stored_hash.blank?

    candidate_hash = OpenSSL::KDF.pbkdf2_hmac(
      candidate,
      salt: salt,
      iterations: 100_000,
      length: 32,
      hash: "sha256"
    ).unpack1("H*")

    ActiveSupport::SecurityUtils.secure_compare(stored_hash, candidate_hash)
  end

  private

  def hash_password
    salt = SecureRandom.hex(16)
    digest = OpenSSL::KDF.pbkdf2_hmac(
      password,
      salt: salt,
      iterations: 100_000,
      length: 32,
      hash: "sha256"
    ).unpack1("H*")
    self.password_digest = "#{salt}$#{digest}"
  end

  def password_confirmation_matches
    errors.add(:password_confirmation, "doesn't match Password") if password != password_confirmation
  end
end
