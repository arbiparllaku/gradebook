module InstructorPortal
  class GradesController < BaseController
    before_action :find_course
    before_action :set_enrollment
    before_action :set_grade, only: %i[edit update destroy]

    def index
      @grades = @enrollment.grades.includes(:assessment_item).sort_by { |g| g.assessment_item.id }
      @ungraded_items = @course.assessment_items.where.not(id: @enrollment.grades.select(:assessment_item_id))
    end

    def new
      @grade = @enrollment.grades.new(assessment_item_id: params[:assessment_item_id])
      load_item_choices
    end

    def create
      @grade = @enrollment.grades.new(grade_params)
      if @grade.save
        redirect_to grades_path, notice: "Grade saved: #{@student.full_name} scored #{@grade.score} in #{@grade.assessment_item.title}."
      else
        load_item_choices
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @grade.update(grade_params.slice(:score))
        redirect_to grades_path, notice: "Grade updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @grade.destroy
      redirect_to grades_path, notice: "Grade for #{@grade.assessment_item.title} was deleted."
    end

    private

    def set_enrollment
      @enrollment = @course.enrollments.find(params[:enrollment_id])
      @student = @enrollment.student
    end

    def set_grade
      @grade = @enrollment.grades.find(params[:id])
    end

    def load_item_choices
      @item_choices = @course.assessment_items.where.not(id: @enrollment.grades.where.not(id: nil).select(:assessment_item_id))
    end

    def grade_params
      params.require(:grade).permit(:assessment_item_id, :score)
    end

    def grades_path
      instructor_course_enrollment_grades_path(@course, @enrollment)
    end
  end
end
