Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check
  namespace :api do
    namespace :v1 do
      post "signup", to: "auth#signup"
      post "login", to: "auth#login"
      get "me", to: "auth#me"

      resources :exam_types, only: [ :index, :show ]
      resources :subjects, only: [ :index ]
      resources :questions, only: [ :index ]
      resources :exam_sessions, only: [ :create, :show ] do
        resources :attempts, only: [ :create ]
      end
    end
  end
end
