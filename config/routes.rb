# Match HTTP methods and URLs to controller actions.
Rails.application.routes.draw do
  root "posts#index"
  get "sign_in", to: "sessions#new", as: :new_session
  post "sign_in", to: "sessions#create", as: :session
  delete "sign_out", to: "sessions#destroy", as: :destroy_session
  get "sign_up", to: "registrations#new", as: :new_registration
  post "sign_up", to: "registrations#create", as: :registration
  get "admin/login", to: "sessions#new", defaults: { admin_portal: "true" }, as: :admin_login
  resources :passwords, param: :token, only: %i[new create edit update]
  get "profile/edit", to: "profiles#edit", as: :edit_profile
  patch "profile", to: "profiles#update", as: :update_profile
  get "people/:username", to: "profiles#show", as: :profile
  resources :users, only: [] do
    resource :follow, only: [:create, :destroy]
  end # End the routes nested under a user.
  resources :posts do
    resources :comments, only: [:create]
    resource :like, only: [:create, :destroy]
    resource :bookmark, only: [:create, :destroy]
  end # End the routes nested under a post.
  resources :comments, only: [:destroy]
  namespace :admin do
    root "dashboard#index"
    patch "posts/:id/moderate", to: "dashboard#moderate", as: :moderate_post
  end # End the admin namespace.
  get "up", to: "rails/health#show", as: :rails_health_check
end # End the route definitions passed to draw.
