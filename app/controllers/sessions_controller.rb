class SessionsController < ApplicationController
  def new
    redirect_to home_path_for(current_user) if logged_in?
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      return_to = session[:return_to]
      log_in(user)
      redirect_to safe_return_path(return_to, user) || home_path_for(user),
                  notice: "Welcome back, #{user.name}!"
    else
      flash.now[:alert] = "Incorrect email or password."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    log_out
    redirect_to welcome_path, notice: "You have been logged out."
  end

  private

  def safe_return_path(path, user)
    return nil if path.blank?
    allowed = user.instructor? ? %r{\A/(instructor|courses)/} : %r{\A/student/}
    path if path.match?(allowed)
  end
end
