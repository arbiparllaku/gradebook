require "test_helper"

class CourseTest < ActiveSupport::TestCase
  setup { @instructor = create_instructor }

  test "code must be 5 or 6 characters" do
    assert_not @instructor.courses.new(code: "CS10", name: "N", semester: "Fall 2025").valid?
    assert_not @instructor.courses.new(code: "CS10001", name: "N", semester: "Fall 2025").valid?
    assert @instructor.courses.new(code: "CS101", name: "N", semester: "Fall 2025").valid?
  end

  test "name, semester and catalog data length limits" do
    c = @instructor.courses.new(code: "CS101", name: "n" * 51, semester: "s" * 11, catalog_data: "c" * 501)
    assert_not c.valid?
    assert c.errors[:name].any?
    assert c.errors[:semester].any?
    assert c.errors[:catalog_data].any?
  end

  test "code is unique within a semester" do
    create_course(@instructor)
    assert_not @instructor.courses.new(code: "cs101", name: "Again", semester: "Fall 2025").valid?
    assert @instructor.courses.new(code: "CS101", name: "Again", semester: "Spr 2026").valid?
  end

  test "recent semesters" do
    %w[Fall\ 2023 Spr\ 2024 Fall\ 2024 Spr\ 2025 Fall\ 2025 Spr\ 2026].each_with_index do |sem, i|
      create_course(@instructor, code: "CS10#{i}", semester: sem)
    end
    assert_equal [ "Spr 2026", "Fall 2025", "Spr 2025", "Fall 2024", "Spr 2024" ],
                 Semester.recent(Course.pluck(:semester), 5)
    assert_not_includes Course.in_recent_semesters.pluck(:semester), "Fall 2023"
  end
end
