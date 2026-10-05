Rails.application.routes.draw do
  root "posts#index"
  resource :session, only: [:new, :create, :destroy]
  get "signup", to: "registrations#new"
  post "signup", to: "registrations#create"
  get "admin/login", to: "sessions#new", defaults: { admin_portal: true }, as: :admin_login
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
