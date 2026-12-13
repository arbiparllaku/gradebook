class Enrollment < ApplicationRecord
  belongs_to :student
  belongs_to :course
  has_many :grades, dependent: :destroy

  validates :student_id, uniqueness: { scope: :course_id, message: "is already registered on this course" }

  def overall_grade
    scored = grades.includes(:assessment_item).to_a
    return nil if scored.empty?
    scored.sum { |g| g.assessment_item.weight.to_d * g.score }.round(2).to_f
  end

  def graded_weight
    grades.includes(:assessment_item).sum { |g| g.assessment_item.weight.to_d }.round(4).to_f
  end

  def complete?
    graded_weight >= 1
  end
end
