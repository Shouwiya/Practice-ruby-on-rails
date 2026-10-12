# Routes match an HTTP method + URL to a controller action; the action does the work.
# get/post/patch/delete are routing methods named after HTTP methods.
# `post` here means HTTP POST, not the Post model or specifically an image upload.
# `to: "sessions#new"` means SessionsController's new action.
# `as: :new_session` names helpers such as new_session_path; it does not name the action.
# Rails is a module; application, routes and draw are methods. do/end surround a block.
Rails.application.routes.draw do
  # GET / -> PostsController#index: display the homepage feed.
  root "posts#index"
  # GET /sign_in -> show the login form. new_session_path gives this URL.
  get "sign_in", to: "sessions#new", as: :new_session
  # POST /sign_in -> submit login details to create a login session.
  post "sign_in", to: "sessions#create", as: :session
  # DELETE /sign_out -> end the current login session (sign out).
  delete "sign_out", to: "sessions#destroy", as: :destroy_session
  # GET /sign_up -> show the account registration form.
  get "sign_up", to: "registrations#new", as: :new_registration
  # POST /sign_up -> submit registration details to create an account.
  post "sign_up", to: "registrations#create", as: :registration
  # GET /admin/login -> use the login form with a default admin_portal parameter.
  # This parameter selects the login flow; it does not give someone admin permissions.
  get "admin/login", to: "sessions#new", defaults: { admin_portal: "true" }, as: :admin_login
  # Generate only password-reset routes: new/create request a reset; edit/update set a password.
  # param: :token uses a reset token instead of :id in member URLs (e.g. /passwords/TOKEN/edit).
  # %i[new create edit update] is an array of symbols, like [:new, :create, :edit, :update].
  resources :passwords, param: :token, only: %i[new create edit update]
  # GET /profile/edit -> show the signed-in user's profile form.
  get "profile/edit", to: "profiles#edit", as: :edit_profile
  # PATCH /profile -> submit changes to the signed-in user's profile.
  patch "profile", to: "profiles#update", as: :update_profile
  # GET /people/sara -> show Sara's public profile; params[:username] is "sara".
  get "people/:username", to: "profiles#show", as: :profile
  # Provide /users/:user_id as a parent URL for follow routes.
  # only: [] means generate no standalone user routes here.
  resources :users, only: [] do
    # POST /users/:user_id/follow follows that user; DELETE unfollows.
    # Singular resource: no separate :id for the current user's follow relationship.
    resource :follow, only: [:create, :destroy]
  end # End the routes nested under a user.
  # Plural resources generates seven standard actions in PostsController:
  # GET /posts -> index (list); GET /posts/new -> new (show creation form).
  # POST /posts -> create (save the form, including an optional uploaded photo).
  # GET /posts/:id -> show; GET /posts/:id/edit -> edit (show editing form).
  # PATCH/PUT /posts/:id -> update; DELETE /posts/:id -> destroy.
  # This app uses a post's slug in generated :id URLs. The controller looks it up.
  # Routes do not store image bytes: the controller/model and Active Storage handle that.
  resources :posts do
    # POST /posts/:post_id/comments -> CommentsController#create: add a comment to this post.
    resources :comments, only: [:create]
    # POST /posts/:post_id/like adds your like; DELETE removes it.
    # Singular resource means no extra like-id segment; the controller identifies your like.
    resource :like, only: [:create, :destroy]
    # POST /posts/:post_id/bookmark saves this post to your collection; DELETE unsaves it.
    resource :bookmark, only: [:create, :destroy]
  end # End the routes nested under a post.
  # DELETE /comments/:id -> CommentsController#destroy: delete a comment.
  # Ownership checks happen in the controller, not in this route declaration.
  resources :comments, only: [:destroy]
  # Prefix these URLs with /admin and look for controllers in the Admin module.
  namespace :admin do
    # GET /admin -> Admin::DashboardController#index: display the admin dashboard.
    root "dashboard#index"
    # PATCH /admin/posts/:id/moderate -> hide or unhide a post through the admin controller.
    patch "posts/:id/moderate", to: "dashboard#moderate", as: :moderate_post
  end # End the admin namespace.
  # GET /up -> Rails' built-in health endpoint, used to check whether the app boots.
  get "up", to: "rails/health#show", as: :rails_health_check
end # End the route definitions passed to draw.
