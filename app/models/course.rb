class Course < ApplicationRecord
  belongs_to :instructor
  has_many :assessment_items, -> { order(:id) }, dependent: :destroy
  has_many :enrollments, dependent: :destroy
  has_many :students, -> { order(:surname, :name) }, through: :enrollments
  has_many :grades, through: :enrollments

  normalizes :code, with: ->(code) { code.to_s.strip.upcase }
  normalizes :semester, with: ->(s) { s.to_s.squish }

  validates :code, presence: true, length: { in: 5..6 },
                   uniqueness: { scope: :semester, case_sensitive: false,
                                 message: "is already used for this semester" }
  validates :name, presence: true, length: { maximum: 50 }
  validates :semester, presence: true, length: { maximum: 10 }
  validates :catalog_data, length: { maximum: 500 }

  def self.in_recent_semesters(count = 5)
    where(semester: Semester.recent(distinct.pluck(:semester), count))
  end

  def self.sorted
    all.sort_by { |c| year, season = Semester.sort_key(c.semester); [ -year, -season, c.code ] }
  end

  def label
    "#{code} – #{name} (#{semester})"
  end

  def total_weight
    assessment_items.sum(:weight).to_d
  end

  def weights_complete?
    total_weight == 1
  end

  def grade_statistics
    Statistics.new(grades.pluck(:score)).to_h
  end
end
