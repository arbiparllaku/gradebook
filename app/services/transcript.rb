class Transcript
  attr_reader :student, :start_semester, :end_semester

  def initialize(student, start_semester: nil, end_semester: nil)
    @student = student
    @start_semester = start_semester.presence
    @end_semester = end_semester.presence
  end

  def enrollments
    @enrollments ||= student.enrollments
      .includes(course: :assessment_items, grades: :assessment_item)
      .select { |e| Semester.between?(e.course.semester, start_semester, end_semester) }
  end

  def semesters
    enrollments
      .group_by { |e| e.course.semester }
      .sort_by { |label, _| Semester.sort_key(label) }
      .reverse
      .map { |label, list| { semester: label, courses: list.sort_by { |e| e.course.code }.map { |e| course_entry(e) } } }
  end

  def as_json(*)
    {
      student: { id: student.id, name: student.name, surname: student.surname, email: student.email },
      start_semester: start_semester,
      end_semester: end_semester,
      semesters: semesters
    }
  end

  private

  def course_entry(enrollment)
    course = enrollment.course
    by_item = enrollment.grades.index_by(&:assessment_item_id)
    {
      course_id: course.id,
      code: course.code,
      name: course.name,
      semester: course.semester,
      overall_grade: enrollment.overall_grade,
      graded_weight: enrollment.graded_weight,
      assessments: course.assessment_items.map do |item|
        { title: item.title, weight: item.weight.to_f, grade: by_item[item.id]&.score }
      end
    }
  end
end
