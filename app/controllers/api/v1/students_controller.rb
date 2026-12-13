module Api
  module V1
    class StudentsController < BaseController
      before_action :require_instructor!, except: :transcript
      before_action :set_student, only: %i[show update destroy transcript]

      def index
        render json: Student.order(:surname, :name)
      end

      def show
        render json: @student
      end

      def create
        student = Student.new(student_params)
        if student.save
          render json: student, status: :created
        else
          render_error "Student could not be created", :unprocessable_entity, details: student.errors.full_messages
        end
      end

      def update
        if @student.update(student_params)
          render json: @student
        else
          render_error "Student could not be updated", :unprocessable_entity, details: @student.errors.full_messages
        end
      end

      def destroy
        @student.destroy
        head :no_content
      end

      def transcript
        unless current_user.instructor? || current_user == @student
          return render_error "You can only view your own transcript", :forbidden
        end
        render json: Transcript.new(@student, start_semester: params[:start_semester], end_semester: params[:end_semester])
      end

      private

      def set_student
        @student = Student.find(params[:id])
      end

      def student_params
        params.require(:student).permit(*Student::PERMITTED_ATTRIBUTES)
      end
    end
  end
end
