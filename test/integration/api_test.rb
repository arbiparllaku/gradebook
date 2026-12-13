require "test_helper"

class ApiTest < ActionDispatch::IntegrationTest
  setup do
    @instructor = create_instructor
    @course = create_course(@instructor)
    @item = @course.assessment_items.create!(title: "Final Exam", weight: 1)
    @student = create_student
    @other = create_student
    @course.enrollments.create!(student: @student)
  end

  test "requires authentication" do
    get api_v1_students_path
    assert_response :unauthorized
  end

  test "students CRUD as instructor" do
    get api_v1_students_path, headers: basic_auth(@instructor)
    assert_response :success
    assert_not response.parsed_body.first.key?("password_digest")

    post api_v1_students_path, params: { student: { name: "Api", surname: "User", email: "api@example.com", password: "Secret123" } },
                               headers: basic_auth(@instructor), as: :json
    assert_response :created
    id = response.parsed_body["id"]

    patch api_v1_student_path(id), params: { student: { surname: "Changed" } }, headers: basic_auth(@instructor), as: :json
    assert_equal "Changed", response.parsed_body["surname"]

    delete api_v1_student_path(id), headers: basic_auth(@instructor)
    assert_response :no_content
  end

  test "students CRUD is forbidden for students" do
    get api_v1_students_path, headers: basic_auth(@student)
    assert_response :forbidden
  end

  test "transcript works for the student themself only" do
    get transcript_api_v1_student_path(@student), headers: basic_auth(@student)
    assert_response :success
    assert_equal "Fall 2025", response.parsed_body["semesters"].first["semester"]

    get transcript_api_v1_student_path(@other), headers: basic_auth(@student)
    assert_response :forbidden
  end

  test "submit grades creates and then updates" do
    entry = { student_id: @student.id, course_code: "CS101", semester: "Fall 2025", assessment_title: "Final Exam", grade: 88 }
    post api_v1_grades_path, params: { grades: [ entry ] }, headers: basic_auth(@instructor), as: :json
    assert_response :created
    post api_v1_grades_path, params: { grades: [ entry.merge(grade: 91) ] }, headers: basic_auth(@instructor), as: :json
    assert_equal 91, Grade.sole.score
  end

  test "an invalid entry rolls back the whole batch" do
    good = { student_id: @student.id, course_code: "CS101", semester: "Fall 2025", assessment_title: "Final Exam", grade: 70 }
    bad = good.merge(grade: 500)
    post api_v1_grades_path, params: { grades: [ good, bad ] }, headers: basic_auth(@instructor), as: :json
    assert_response :unprocessable_entity
    assert_equal 0, Grade.count
  end
end
