class WelcomeController < ApplicationController
  def index
    @courses = Course.in_recent_semesters(5)
      .left_joins(:enrollments)
      .select("courses.*, COUNT(enrollments.id) AS enrolled_count")
      .group("courses.id")
      .sorted
    @semesters = Semester.recent(@courses.map(&:semester), 5)
  end

  def statistics
    course = Course.find(params[:id])
    render json: { course: course.label, statistics: course.grade_statistics }
  rescue ActiveRecord::RecordNotFound
    render json: { error: "Course not found" }, status: :not_found
  end
end
