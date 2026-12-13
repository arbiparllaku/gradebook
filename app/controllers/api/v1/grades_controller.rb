module Api
  module V1
    class GradesController < BaseController
      before_action :require_instructor!

      def create
        result = GradeSubmission.new(grade_entries, instructor: current_user).call
        if result.success?
          render json: { saved: result.grades.size, grades: result.grades.map { |g| grade_json(g) } }, status: :created
        else
          render_error "No grades were saved", :unprocessable_entity, details: result.errors
        end
      end

      private

      def grade_entries
        entries = params.require(:grades)
        entries = [ entries ] unless entries.is_a?(Array)
        entries.map { |e| e.permit(:student_id, :course_code, :semester, :assessment_title, :grade).to_h }
      end

      def grade_json(grade)
        {
          student_id: grade.student.id,
          course_code: grade.course.code,
          semester: grade.course.semester,
          assessment_title: grade.assessment_item.title,
          grade: grade.score
        }
      end
    end
  end
end
