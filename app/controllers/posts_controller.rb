class PostsController < ApplicationController
  allow_unauthenticated_access only: %i[index show]
  before_action :set_owned_post, only: %i[edit update destroy]

  def index
    @tab = params[:tab].in?(%w[following saved]) ? params[:tab] : "discover"
    return require_authentication if @tab != "discover" && !authenticated?
    @query = params[:q].to_s.strip.first(100)
    @topic = params[:topic].presence
    posts = Post.visible.for_feed.recent
    posts = posts.where(user_id: Current.user.following.select(:id)) if @tab == "following"
    posts = posts.where(id: Current.user.bookmarks.select(:post_id)) if @tab == "saved"
    posts = posts.where(topic: @topic) if @topic.in?(Post::TOPICS)
    if @query.present?
      term = "%#{Post.sanitize_sql_like(@query)}%"
      posts = posts.where("posts.title LIKE :term OR posts.caption LIKE :term OR posts.location LIKE :term", term: term)
    end
    @page = [params[:page].to_i, 1].max
    @posts = posts.offset((@page - 1) * 8).limit(9).to_a
    @has_more = @posts.length > 8
    @posts = @posts.first(8)
    @suggested_users = User.where.not(id: Current.user&.id).order(:id).limit(3)
    @post_count = Post.visible.count
    @member_count = User.count
    respond_to do |format|
      format.html
      format.json { render json: { posts: @posts.map { |post| public_post_data(post) }, page: @page, has_more: @has_more } }
    end
  end

  def show
    if params[:id].to_s.match?(/\A\d+\z/)
      return redirect_to post_path(Post.visible.find(params[:id]), format: request.format.json? ? :json : nil), status: :moved_permanently
    end
    @post = Post.visible.for_feed.find_by!(slug: params[:id])
    @comments = @post.comments.includes(:user).order(:created_at)
    @comment = Comment.new
    respond_to do |format|
      format.html
      format.json { render json: { post: public_post_data(@post) } }
    end
  end

  def new
    @post = Current.user.posts.new
  end

  def create
    @post = Current.user.posts.new(post_params)
    if @post.save
      redirect_to @post, notice: "Your fieldnote is out in the world."
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
  end

  def update
    if @post.update(post_params)
      redirect_to @post, notice: "Changes saved.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    @post.destroy!
    redirect_to root_path, notice: "Your post was deleted.", status: :see_other
  end

  private

  # Explicit public fields: never serialize an entire User record.
  def public_post_data(post)
    post.as_json(only: %i[slug title caption location topic created_at updated_at]).merge(
      "author" => { "username" => post.user.username, "display_name" => post.user.display_name }
    )
  end

  def set_owned_post
    @post = Current.user.posts.find_by!(slug: params[:id])
  end

  def post_params
    params.expect(post: [:title, :caption, :location, :topic, :photo])
  end
end

