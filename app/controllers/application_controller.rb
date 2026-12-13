class ApplicationController < ActionController::Base
  include Authentication

  allow_browser versions: :modern

  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from ActiveRecord::InvalidForeignKey, ActiveRecord::DeleteRestrictionError, with: :record_in_use
  rescue_from ActionController::InvalidAuthenticityToken, with: :form_expired

  private

  def require_login
    return if logged_in?
    session[:return_to] = request.fullpath if request.get?
    redirect_to login_path, alert: "Please log in to continue."
  end

  def require_instructor
    require_login
    return if performed? || current_user.instructor?
    redirect_to home_path_for(current_user), alert: "That page is only available to the instructor."
  end

  def require_student
    require_login
    return if performed? || current_user.student?
    redirect_to home_path_for(current_user), alert: "That page is only available to students."
  end

  def record_not_found
    redirect_back_or_to (logged_in? ? home_path_for(current_user) : welcome_path),
                        alert: "Sorry, we couldn't find what you were looking for."
  end

  def form_expired
    redirect_to (logged_in? ? home_path_for(current_user) : login_path),
                alert: "Your session expired or the form was out of date. Please try again."
  end

  def record_in_use
    redirect_back_or_to welcome_path, alert: "This record is still in use and can't be deleted."
  end
end
