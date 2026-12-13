module InstructorPortal
  class CoursesController < BaseController
    before_action :find_course, only: %i[show edit update destroy]

    def index
      @courses = current_user.courses
        .left_joins(:enrollments).select("courses.*, COUNT(enrollments.id) AS enrolled_count")
        .group("courses.id").sorted
    end

    def show
      @assessment_items = @course.assessment_items
    end

    def new
      @course = current_user.courses.new
    end

    def create
      @course = current_user.courses.new(course_params)
      if @course.save
        redirect_to instructor_course_path(@course), notice: "Course #{@course.code} was created. Now add its assessment items."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @course.update(course_params)
        redirect_to instructor_course_path(@course), notice: "Course was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @course.destroy
      redirect_to instructor_courses_path, notice: "Course #{@course.code} (#{@course.semester}) was deleted."
    end

    private

    def course_params
      params.require(:course).permit(:code, :name, :semester, :catalog_data)
    end
  end
end
