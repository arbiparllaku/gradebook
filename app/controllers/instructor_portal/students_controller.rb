module InstructorPortal
  class StudentsController < BaseController
    before_action :set_student, only: %i[show edit update destroy]

    def index
      @students = Student.order(:surname, :name)
      @students = @students.where("name LIKE :q OR surname LIKE :q OR email LIKE :q", q: "%#{Student.sanitize_sql_like(params[:q])}%") if params[:q].present?
    end

    def show
      @enrollments = @student.enrollments.includes(:course).sort_by { |e| e.course.code }
    end

    def new
      @student = Student.new
    end

    def create
      @student = Student.new(student_params)
      if @student.save
        redirect_to instructor_student_path(@student), notice: "Student #{@student.full_name} was created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      attrs = student_params
      attrs.delete(:password) if attrs[:password].blank?
      if @student.update(attrs)
        redirect_to instructor_student_path(@student), notice: "Student details were updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @student.destroy
      redirect_to instructor_students_path, notice: "Student #{@student.full_name} was deleted."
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
