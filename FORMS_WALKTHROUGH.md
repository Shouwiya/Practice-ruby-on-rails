# Forms, partials, layouts, helpers, and nested routes

Use your running Fieldnotes app at http://localhost:3001.
Start with one post you create yourself.

## 1. Form: collect input
Open app/views/posts/_form.html.erb.
form_with model: post builds a form for that Post object.
Fields collect title, caption, location, topic, and an optional photo.
A new Post submits POST /posts. An existing Post submits PATCH /posts/its-slug.

Try it: open /posts/new, enter a title and caption, then click Share your moment.
Prediction: which controller action receives POST /posts?

## 2. Partial: reuse a piece of a view
Open app/views/posts/new.html.erb and app/views/posts/edit.html.erb.
Both call render "form", post: @post.
Rails finds app/views/posts/_form.html.erb.
The argument passes @post into the partial under the local variable name post.
One template supplies the fields on both pages.

Try it: visit Edit post on the post you just created. Notice the same fields, already filled in.
Do not create a second form file.

## 3. Layout: the outer page
Open app/views/layouts/application.html.erb.
It supplies the sidebar, search bar, styles, and footer.
The yield expression is where Rails inserts the current view.
Changing between New Post and a post page changes the inside while reusing the outer layout.

## 4. Helpers: Ruby that writes HTML
Open app/views/posts/_card.html.erb.
link_to post.title, post generates a clickable link to the post's slug URL.
Open app/views/posts/_form.html.erb.
form_with creates the form and chooses its submission URL/method from the record.
Helpers save you from manually constructing every HTML attribute.

## 5. Nested routes: a child belongs to a parent
Open config/routes.rb.
resources :comments is inside resources :posts.
POST /posts/morning-coffee-EXAMPLE/comments creates a comment for that post.
The post segment is a slug. Rails still calls that parameter params[:post_id].
CommentsController uses find_by!(slug: params[:post_id]) to find the parent.
@post.comments.new(...) sets the comment's numeric post_id automatically.
The database foreign key remains a number, even though the URL uses words.

Try it: add a comment to your new post, then find the POST request in the server terminal.
Do not paste the entire params object: it may contain an authenticity token.

## Full submission flow
Click Share your moment
-> POST /posts
-> config/routes.rb chooses PostsController#create
-> post_params permits the form fields
-> current_user.posts.new(post_params) sets the owner
-> save validates the model, assigns a slug, and inserts a database row
-> redirect to GET /posts/your-slug
-> show looks up the Post by slug
-> posts/show.html.erb renders inside layouts/application.html.erb
-> browser displays HTML.

## Slugs
Slugs make shared links readable. They are not access controls.
A short random suffix lets multiple posts use the same title without URL collisions.
Slugs are generated once and remain stable when a title changes.
Old numeric view links redirect to the slug URL.
Post IDs and user_id/post_id foreign keys remain numeric.
