# Fieldnotes: your Day 4 app

## Start here
1. Open http://localhost:3001 and explore the sample community.
2. Sign up with your own details. Never put a password in chat.
3. Create a post, add a comment, like a post, follow a person, and save a post.
4. Open two different browser profiles to compare two accounts.
5. To grant your own account admin access, run in the project terminal:
   bundle exec rake "fieldnotes:promote[YOUR_USERNAME]"
6. Open /admin/login with that account. Normal members cannot access /admin.

## What each dependency file does
Gemfile declares which libraries the app needs: Rails, SQLite, bcrypt, RSpec, etc.
bundle install resolves those requirements and installs missing gems.
Gemfile.lock records the exact resolved versions for reproducible installs.
RSpec is the testing framework. Run bundle exec rspec.

## The relationships
User has many Posts, Comments, Likes, Bookmarks, and Follow relationships.
Post belongs to User and has many Comments, Likes, and Bookmarks.
Comment belongs to both User and Post.
Like and Bookmark connect one User with one Post; a database unique index prevents duplicates.
Follow connects one follower User with one followed User.
Active Storage stores an uploaded photo on D: and its metadata in SQLite.

## Request trace: view the feed
GET / -> config/routes.rb (root posts#index)
-> PostsController#index builds a visible, filtered Post collection
-> Post / Active Record queries SQLite storage/development.sqlite3
-> app/views/posts/index.html.erb renders each posts/_card partial
-> app/views/layouts/application.html.erb wraps the content
-> browser receives HTML.

## Request trace: create a post
POST /posts -> PostsController#create
-> require_authentication checks the session
-> Current.user.posts.new(post_params) sets ownership from the signed-in user
-> @post.save validates and inserts a database row
-> success redirects to GET /posts/:id; failure renders the form with errors.

Post URLs now use slugs: the route's :id parameter contains the slug, and show finds it with find_by!(slug: params[:id]). Database IDs and foreign keys stay numeric. See FORMS_WALKTHROUGH.md for the next lesson.

## Authentication versus authorization
Authentication: User.authenticate_by checks email/password using has_secure_password and bcrypt. A signed cookie identifies a database Session; the Authentication concern restores Current.session and Current.user on each request.
Authorization: PostsController loads edits through Current.user.posts.
Admin::DashboardController checks Current.user.admin? before every admin action.
Public signup never permits role. The local promotion rake task is the explicit way to grant it.
Both account types share the secure sign-in foundation; the admin portal also checks the role.

## Three tests to explain to your senior
- A member cannot edit another person's post.
- Sending role=admin at signup still creates a member.
- Admin hiding removes a post from public views; restoring brings it back without data loss.

Read spec/requests/social_spec.rb. Each 'it' names a behaviour; 'expect' checks it.
Predict a test result, run it, then explain why it passed.

## Scope and honest limitations
This is a local learning demo, not a deployed production service.
Demo profiles/content are fictional; demo account passwords are random and discarded.
Photos used in the seed feed are credited in PHOTO_CREDITS.md.
Users can upload JPG/PNG/WebP originals up to 5 MB. There is no automatic resizing.
Uploaded files use normal public Active Storage signed URLs; hiding a post is not private-file revocation.
Profiles show the latest 24 posts; feed pages contain eight posts.
Admin lists show the latest 50 records.
Email verification, password recovery delivery, messaging, notifications, private accounts and deployment are not part of this version.
Password-reset routes return 503 until real email delivery is configured; recovery is tested with in-memory mail only.
Use only local learning data until production security and hosting are reviewed.
