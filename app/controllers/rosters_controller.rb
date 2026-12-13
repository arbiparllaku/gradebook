class RostersController < ApplicationController
  before_action :require_instructor

  def show
    course = current_user.courses.find(params[:id])
    redirect_to instructor_course_enrollments_path(course)
  end
end
