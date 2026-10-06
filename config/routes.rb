Rails.application.routes.draw do
  root "posts#index"
  devise_for :users, path: "", path_names: { sign_in: "sign_in", sign_out: "sign_out", registration: "sign_up", sign_up: "" },
    controllers: { sessions: "users/sessions", registrations: "users/registrations", passwords: "users/passwords" }
  devise_scope :user do
    get "admin/login", to: "users/sessions#new", defaults: { admin_portal: "true" }, as: :admin_login
  end
  get "profile/edit", to: "profiles#edit", as: :edit_profile
  patch "profile", to: "profiles#update", as: :update_profile
  get "people/:username", to: "profiles#show", as: :profile
  resources :users, only: [] do
    resource :follow, only: [:create, :destroy]
  end
  resources :posts do
    resources :comments, only: [:create]
    resource :like, only: [:create, :destroy]
    resource :bookmark, only: [:create, :destroy]
  end
  resources :comments, only: [:destroy]
  namespace :admin do
    root "dashboard#index"
    patch "posts/:id/moderate", to: "dashboard#moderate", as: :moderate_post
  end
  get "up", to: "rails/health#show", as: :rails_health_check
end
