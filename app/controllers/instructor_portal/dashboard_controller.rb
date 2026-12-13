module InstructorPortal
  class DashboardController < BaseController
    def show
      @course_count = current_user.courses.count
      @student_count = Student.count
      @recent_courses = current_user.courses.sorted.first(5)
    end
  end
end
