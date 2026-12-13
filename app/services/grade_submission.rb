class GradeSubmission
  Result = Struct.new(:success?, :grades, :errors, keyword_init: true)

  def initialize(entries, instructor: nil)
    @entries = Array(entries)
    @instructor = instructor
  end

  def call
    return Result.new(success?: false, grades: [], errors: [ { index: nil, message: "No grade entries given" } ]) if @entries.empty?

    errors = []
    saved = []
    ActiveRecord::Base.transaction do
      @entries.each_with_index do |raw, index|
        entry = raw.respond_to?(:to_unsafe_h) ? raw.to_unsafe_h : raw.to_h
        entry = entry.with_indifferent_access
        grade, message = build_grade(entry)
        if grade&.save
          saved << grade
        else
          errors << { index: index, entry: entry.slice(:student_id, :course_code, :semester, :assessment_title, :grade),
                      message: message || grade.errors.full_messages.to_sentence }
        end
      end
      raise ActiveRecord::Rollback if errors.any?
    end

    errors.any? ? Result.new(success?: false, grades: [], errors: errors) : Result.new(success?: true, grades: saved, errors: [])
  end

  private

  def build_grade(entry)
    student = Student.find_by(id: entry[:student_id])
    return [ nil, "Student #{entry[:student_id].inspect} not found" ] unless student

    courses = @instructor ? @instructor.courses : Course.all
    course = courses.find_by(code: entry[:course_code].to_s.strip.upcase, semester: entry[:semester].to_s.squish)
    return [ nil, "Course #{entry[:course_code]} (#{entry[:semester]}) not found" ] unless course

    enrollment = course.enrollments.find_by(student: student)
    return [ nil, "#{student.full_name} is not registered on #{course.code} (#{course.semester})" ] unless enrollment

    item = course.assessment_items.find_by(title: entry[:assessment_title].to_s.strip)
    return [ nil, "Assessment item #{entry[:assessment_title].inspect} not found in #{course.code}" ] unless item

    grade = enrollment.grades.find_or_initialize_by(assessment_item: item)
    grade.score = entry[:grade]
    [ grade, nil ]
  end
end
