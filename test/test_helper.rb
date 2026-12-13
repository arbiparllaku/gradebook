ENV["RAILS_ENV"] ||= "test"
require_relative "../config/environment"
require "rails/test_help"

module ActiveSupport
  class TestCase
    parallelize(workers: :number_of_processors)

    PASSWORD = "Secret123".freeze

    def create_instructor(email: "teacher@example.com")
      Instructor.create!(name: "Ada", surname: "Teacher", email: email, password: PASSWORD)
    end

    def create_student(email: "student#{SecureRandom.hex(3)}@example.com")
      Student.create!(name: "Sam", surname: "Student", email: email, password: PASSWORD)
    end

    def create_course(instructor, code: "CS101", semester: "Fall 2025")
      instructor.courses.create!(code: code, name: "Intro to Programming", semester: semester)
    end
  end
end

module LoginHelper
  def log_in_as(user)
    post login_path, params: { email: user.email, password: ActiveSupport::TestCase::PASSWORD }
  end

  def basic_auth(user)
    { "HTTP_AUTHORIZATION" => ActionController::HttpAuthentication::Basic.encode_credentials(user.email, ActiveSupport::TestCase::PASSWORD) }
  end
end

class ActionDispatch::IntegrationTest
  include LoginHelper
end
