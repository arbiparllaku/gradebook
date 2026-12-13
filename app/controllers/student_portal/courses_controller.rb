module StudentPortal
  class CoursesController < BaseController
    def show
      @enrollment = current_user.enrollments.includes(:course, grades: :assessment_item).find_by!(course_id: params[:id])
      @course = @enrollment.course
      @grades_by_item = @enrollment.grades.index_by(&:assessment_item_id)
    end
  end
end
