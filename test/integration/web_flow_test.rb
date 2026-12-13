require "test_helper"

class WebFlowTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = create_instructor
    @course = create_course(@instructor)
    @student = create_student
    @course.enrollments.create!(student: @student)
  end

  test "welcome page is public and lists courses" do
    get welcome_path
    assert_response :success
    assert_select "td", text: "CS101"
    assert_select ".login-status", /Not logged in\./
  end

  test "statistics endpoint is public" do
    get course_statistics_path(@course)
    assert_response :success
    assert_equal 0, response.parsed_body["statistics"]["count"]
  end

  test "protected pages redirect to login" do
    [ instructor_root_path, instructor_courses_path, student_root_path, course_roster_path(@course) ].each do |path|
      get path
      assert_redirected_to login_path
    end
  end

  test "instructor login goes to instructor page and shows header" do
    log_in_as @instructor
    assert_redirected_to instructor_root_path
    follow_redirect!
    assert_select ".login-status", /Logged as instructor: Ada Teacher/
  end

  test "student login goes to student page; student can't open instructor pages" do
    log_in_as @student
    assert_redirected_to student_root_path
    get instructor_courses_path
    assert_redirected_to student_root_path
  end

  test "logout returns to welcome" do
    log_in_as @student
    delete logout_path
    assert_redirected_to welcome_path
  end

  test "instructor creates a student and sees errors for bad input" do
    log_in_as @instructor
    post instructor_students_path, params: { student: { name: "", surname: "X", email: "bad", password: "x" } }
    assert_response :unprocessable_entity
    assert_select ".alert li", minimum: 3
    assert_difference("Student.count") do
      post instructor_students_path, params: { student: { name: "New", surname: "Kid", email: "new.kid@example.com", password: "Secret123" } }
    end
  end

  test "instructor enters a grade" do
    log_in_as @instructor
    item = @course.assessment_items.create!(title: "Final Exam", weight: 1)
    enrollment = @course.enrollments.first
    post instructor_course_enrollment_grades_path(@course, enrollment), params: { grade: { assessment_item_id: item.id, score: 85 } }
    assert_redirected_to instructor_course_enrollment_grades_path(@course, enrollment)
    assert_equal 85, enrollment.grades.first.score
  end
end
