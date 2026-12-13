Rails.application.routes.draw do
  root "welcome#index"
  get "welcome", to: "welcome#index", as: :welcome
  get "courses/:id/statistics", to: "welcome#statistics", as: :course_statistics, defaults: { format: :json }
  get "courses/:id/roster", to: "rosters#show", as: :course_roster

  get "login", to: "sessions#new", as: :login
  post "login", to: "sessions#create"
  delete "logout", to: "sessions#destroy", as: :logout

  scope "instructor", module: "instructor_portal", as: "instructor" do
    root "dashboard#show"
    resource :profile, only: %i[show edit update]
    resources :students
    resources :courses do
      resources :assessment_items, except: %i[index show]
      resources :enrollments, only: %i[index create destroy] do
        resources :grades, except: %i[show]
      end
    end
  end

  scope "student", module: "student_portal", as: "student" do
    root "dashboard#show"
    resources :courses, only: %i[show]
  end

  namespace :api, defaults: { format: :json } do
    namespace :v1 do
      resources :students, only: %i[index show create update destroy] do
        get :transcript, on: :member
      end
      resources :grades, only: %i[create]
    end
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
