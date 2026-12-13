Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resource :register, only: [ :new, :create ]
  resources :movies, only: [ :index, :show ]
  resources :lists, only: [ :index ]
  resources :members, only: [ :index ]
  resources :reviews, only: [ :show ] do
    resources :comments, only: [ :create, :edit, :update, :destroy ], controller: "review_comments"
  end
  resources :users, only: [ :show ], param: :username

  # Follow/unfollow routes
  post "/users/:username/follow", to: "follows#create", as: :follow_user
  delete "/users/:username/follow", to: "follows#destroy", as: :unfollow_user

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Render dynamic PWA files from app/views/pwa/* (remember to link manifest in application.html.erb)
  # get "manifest" => "rails/pwa#manifest", as: :pwa_manifest
  # get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  # Defines the root path route ("/")
  root "home#index"
end
