require "test_helper"

class GradingTest < ActiveSupport::TestCase
  setup do
    @course = create_course(create_instructor)
    @midterm = @course.assessment_items.create!(title: "Midterm", weight: 0.25)
    @project = @course.assessment_items.create!(title: "Project", weight: 0.35)
    @final = @course.assessment_items.create!(title: "Final Exam", weight: 0.40)
    @enrollment = @course.enrollments.create!(student: create_student)
  end

  test "overall grade is the weighted average (example from the brief)" do
    { @midterm => 80, @project => 70, @final => 90 }.each { |item, score| @enrollment.grades.create!(assessment_item: item, score: score) }
    assert_in_delta 80.5, @enrollment.overall_grade, 0.001
  end

  test "graded weight shows how much of the course is graded" do
    @enrollment.grades.create!(assessment_item: @midterm, score: 80)
    assert_in_delta 0.25, @enrollment.graded_weight, 0.0001
    assert_not @enrollment.complete?
  end

  test "overall grade is nil without grades" do
    assert_nil @enrollment.overall_grade
  end

  test "weights may not exceed 100% in total" do
    item = @course.assessment_items.new(title: "Bonus", weight: 0.05)
    assert_not item.valid?
  end

  test "weight between 0 and 1 and unique title per course" do
    other = create_course(@course.instructor, code: "CS102")
    assert_not other.assessment_items.new(title: "Quiz", weight: 1.5).valid?
    assert_not other.assessment_items.new(title: "Quiz", weight: 0).valid?
    assert_not @course.assessment_items.new(title: "midterm", weight: 0).valid?
    assert_not other.assessment_items.new(title: "t" * 31, weight: 0.1).valid?
  end

  test "grade must be an integer from 0 to 120" do
    [ -1, 121, 85.5, nil ].each do |bad|
      assert_not @enrollment.grades.new(assessment_item: @midterm, score: bad).valid?, "#{bad.inspect} should be invalid"
    end
    assert @enrollment.grades.new(assessment_item: @midterm, score: 120).valid?
  end

  test "statistics" do
    stats = Statistics.new([ 80, 70, 90 ]).to_h
    assert_equal({ count: 3, min: 70.0, max: 90.0, mean: 80.0, std_dev: 8.16 }, stats)
  end
end
