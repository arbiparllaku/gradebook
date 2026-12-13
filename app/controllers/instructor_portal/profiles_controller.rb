module InstructorPortal
  class ProfilesController < BaseController
    def show; end

    def edit
      @instructor = current_user
    end

    def update
      @instructor = current_user
      if @instructor.update(profile_params)
        redirect_to instructor_profile_path, notice: "Your details were updated."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    private

    def profile_params
      permitted = params.require(:instructor).permit(:name, :surname, :email, :password)
      permitted.delete(:password) if permitted[:password].blank?
      permitted
    end
  end
end
