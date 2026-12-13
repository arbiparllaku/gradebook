module InstructorPortal
  class BaseController < ApplicationController
    before_action :require_instructor

    private

    def find_course
      @course = current_user.courses.find(params[:course_id] || params[:id])
    end
  end
end
