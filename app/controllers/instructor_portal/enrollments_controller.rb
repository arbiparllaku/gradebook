module InstructorPortal
  class EnrollmentsController < BaseController
    before_action :find_course

    def index
      @enrollments = @course.enrollments.includes(:student, grades: :assessment_item)
                            .sort_by { |e| [ e.student.surname, e.student.name ] }
      @available_students = Student.where.not(id: @course.enrollments.select(:student_id)).order(:surname, :name)
    end

    def create
      enrollment = @course.enrollments.new(student_id: params[:student_id])
      if enrollment.save
        redirect_to instructor_course_enrollments_path(@course), notice: "#{enrollment.student.full_name} was added to #{@course.code}."
      else
        message = params[:student_id].blank? ? "Please choose a student to add." : enrollment.errors.full_messages.to_sentence
        redirect_to instructor_course_enrollments_path(@course), alert: message
      end
    end

    def destroy
      enrollment = @course.enrollments.find(params[:id])
      enrollment.destroy
      redirect_to instructor_course_enrollments_path(@course),
                  notice: "#{enrollment.student.full_name} was removed from #{@course.code} (their grades for it were deleted)."
    end
  end
end
