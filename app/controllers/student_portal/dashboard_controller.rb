module StudentPortal
  class DashboardController < BaseController
    def show
      @transcript = Transcript.new(current_user)
    end
  end
end
