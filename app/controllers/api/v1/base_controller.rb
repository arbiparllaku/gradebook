module Api
  module V1
    class BaseController < ActionController::Base
      include Authentication

      protect_from_forgery with: :null_session
      before_action :authenticate!

      rescue_from ActiveRecord::RecordNotFound do
        render_error "Not found", :not_found
      end
      rescue_from ActionController::ParameterMissing do |e|
        render_error e.message, :bad_request
      end

      private

      def current_user
        return @current_user if defined?(@current_user)
        @current_user = super || basic_auth_user
      end

      def basic_auth_user
        authenticate_with_http_basic do |email, password|
          user = User.find_by(email: email.to_s.strip.downcase)
          user if user&.authenticate(password)
        end
      end

      def authenticate!
        return if current_user
        response.headers["WWW-Authenticate"] = %(Basic realm="Gradebook API")
        render_error "Authentication required", :unauthorized
      end

      def require_instructor!
        render_error "Only the instructor can do this", :forbidden unless current_user&.instructor?
      end

      def render_error(message, status, details: nil)
        body = { error: message }
        body[:details] = details if details
        render json: body, status: status
      end
    end
  end
end
