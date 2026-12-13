class User < ApplicationRecord
  has_secure_password

  EMAIL_FORMAT = /\A[a-zA-Z0-9.!#$%&'*+\/=?^_`{|}~-]+@[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)*\.[a-zA-Z]{2,}\z/
  PASSWORD_FORMAT = /\A(?=.*[a-z])(?=.*[A-Z])(?=.*\d).{8,}\z/

  normalizes :email, with: ->(email) { email.to_s.strip.downcase }
  normalizes :name, :surname, with: ->(value) { value.to_s.strip }

  validates :name, :surname, presence: true, length: { maximum: 30 }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: EMAIL_FORMAT, message: "is not a valid email address" }
  validates :password, presence: true, if: :password_required?
  validates :password, format: {
    with: PASSWORD_FORMAT,
    message: "must be at least 8 characters and include an uppercase letter, a lowercase letter and a number"
  }, allow_nil: true, if: :password_required?
  validate :full_name_length

  def full_name
    "#{name} #{surname}"
  end

  def instructor?
    is_a?(Instructor)
  end

  def student?
    is_a?(Student)
  end

  def role
    self.class.name.downcase
  end

  private

  def password_required?
    new_record? || !password.nil?
  end

  def full_name_length
    return if name.blank? || surname.blank?
    if (name + surname).length > 50
      errors.add(:base, "Name and surname together must not exceed 50 characters")
    end
  end
end
