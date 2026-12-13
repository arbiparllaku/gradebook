module InstructorPortal
  class AssessmentItemsController < BaseController
    before_action :find_course
    before_action :set_item, only: %i[edit update destroy]

    def new
      @item = @course.assessment_items.new
    end

    def create
      @item = @course.assessment_items.new(item_params)
      if @item.save
        redirect_to instructor_course_path(@course), notice: "Assessment item \"#{@item.title}\" was added."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      if @item.update(item_params)
        redirect_to instructor_course_path(@course), notice: "Assessment item was updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @item.destroy
      redirect_to instructor_course_path(@course), notice: "Assessment item \"#{@item.title}\" and its grades were deleted."
    end

    private

    def set_item
      @item = @course.assessment_items.find(params[:id])
    end

    def item_params
      permitted = params.require(:assessment_item).permit(:title, :weight_percent)
      attrs = { title: permitted[:title] }
      if permitted[:weight_percent].present?
        attrs[:weight] = (BigDecimal(permitted[:weight_percent].to_s) / 100 rescue permitted[:weight_percent])
      else
        attrs[:weight] = nil
      end
      attrs
    end
  end
end
