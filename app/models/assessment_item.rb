class AssessmentItem < ApplicationRecord
  belongs_to :course
  has_many :grades, dependent: :destroy

  normalizes :title, with: ->(t) { t.to_s.strip }

  validates :title, presence: true, length: { maximum: 30 },
                    uniqueness: { scope: :course_id, case_sensitive: false,
                                  message: "is already used in this course" }
  validates :weight, presence: true,
                     numericality: { greater_than: 0, less_than_or_equal_to: 1,
                                     message: "must be between 0 and 1 (i.e. between 0% and 100%)" }
  validate :course_total_within_limit

  def percent
    (weight.to_d * 100).round(2).to_s("F").sub(/\.0\z/, "")
  end

  private

  def course_total_within_limit
    return if course.nil? || weight.nil?
    others = course.assessment_items.where.not(id: id).sum(:weight).to_d
    if others + weight.to_d > 1
      remaining = ((1 - others) * 100).round(2).to_s("F").sub(/\.0\z/, "")
      errors.add(:weight, "would bring the course total above 100% (#{remaining}% left)")
    end
  end
end
