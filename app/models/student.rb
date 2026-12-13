class Student < User
  PERMITTED_ATTRIBUTES = %i[name surname email password].freeze

  has_many :enrollments, dependent: :destroy
  has_many :courses, through: :enrollments
  has_many :grades, through: :enrollments

  def as_json(*)
    { id: id, name: name, surname: surname, email: email,
      created_at: created_at, updated_at: updated_at }
  end
end
