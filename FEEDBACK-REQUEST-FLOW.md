# How Fieldnotes gets data and shows it

Read one step at a time. Check a box when you can explain that step without reading.
This follows the actual Fieldnotes code. It is a learning guide, not a claim that all review fixes are finished.

## The whole journey

Browser asks -> route chooses action -> login callbacks run -> controller builds query -> Active Record reads SQLite -> view renders HTML -> browser displays it.

Example: opening the Discover feed at `http://localhost:3001/`.

## 1. Browser: "Give me the homepage"

The browser sends an HTTP request: `GET /`.
GET means retrieve something. The browser does not query SQLite directly.

- [ ] I can explain what the browser asks Rails for.

## 2. Route: "Send this to posts#index"

File: [config/routes.rb](config/routes.rb)

```ruby
root "posts#index"
```

This connects `/` to the `index` method in `PostsController`.
`resources :posts` also connects `GET /posts` to that same action.
Routes choose code to run; they do not fetch rows themselves.

- [ ] I can find the route and name its controller/action.

## 3. Before the action: "Who is visiting?"

Files: [authentication.rb](app/controllers/concerns/authentication.rb), [current.rb](app/models/current.rb)

Authentication callbacks run before the action. This app allows visitors to see index/show without signing in, but still checks for an existing login.

```ruby
if id = cookies.signed[:fieldnotes_session_id]
  Session.where(created_at: 2.weeks.ago..).find_by(id: id)
end
```

Read it in three pieces:

1. Read and verify the signed cookie; assign the result to `id`. `=` assigns; it is not an equality comparison.
2. If that result is truthy, search session rows created within the last two weeks.
3. Find the row with that id. Return `nil` if no matching, recent session exists.

**Why combine where and find_by?** Both conditions must match: correct id AND recent enough. An old session is rejected even if its id exists.

The browser holds the signed session-id cookie. The authentication session row lives in SQLite's `sessions` table. Signing detects tampering; it does not hide the id. `Current.session` holds the loaded session for the current request. Rails also has a separate `session[...]` mechanism used here for the return URL.

```ruby
delegate :user, to: :session, allow_nil: true
```

This lets `Current.user` call `Current.session.user`, or return nil when no session exists.
`helper_method :authenticated?` makes that controller method callable from views too.
`Rails.env.production?` returns true in production; here it sets the cookie's HTTPS-only `secure` option.

- [ ] I can explain the difference between the cookie, database session row and Current.

## 4. Controller: "Which posts should this visitor see?"

File: [posts_controller.rb](app/controllers/posts_controller.rb), method `index`

```ruby
posts = Post.visible.for_feed.recent
```

File: [post.rb](app/models/post.rb) defines these reusable queries, called scopes:

| Scope | Meaning |
| --- | --- |
| `visible` | Keep posts where `hidden` is false. |
| `for_feed` | Preload authors, likes, bookmarks, comments and photo associations. |
| `recent` | Sort newest first, with id as a tie-breaker. |

**includes** preloads related records so displaying many posts does not repeatedly query each post's author or other associations. It can use several queries; it does not always mean one SQL join.

The controller then applies optional following/saved/topic/search filters.

```ruby
@topic = params[:topic].presence
```

`presence` returns the value if nonblank, otherwise nil. `present?` returns a boolean.

For text search, `sanitize_sql_like` escapes LIKE wildcard characters such as `%` and `_` in user input. The bound `:term` parameter handles safe SQL value substitution; these are different jobs.

- [ ] I can explain which posts the query includes and why includes is useful.

## 5. Database: "Run the query and return rows"

The controller loads a page:

```ruby
@posts = posts.offset((@page - 1) * 8).limit(9).to_a
@has_more = @posts.length > 8
@posts = @posts.first(8)
```

Active Record queries are usually lazy: building the relation does not immediately load its records. Here `to_a` executes it and produces an array of Post objects.
It loads up to nine to check whether another page exists, then displays at most eight.

Simplified first-page SQL, excluding association-loading queries:

```sql
SELECT posts.* FROM posts
WHERE hidden = 0
ORDER BY created_at DESC, id DESC
LIMIT 9 OFFSET 0;
```

Development database: `storage/development.sqlite3`, configured in `config/database.yml`.
`@posts` is an instance variable made available to the view; each element is a Ruby object representing a database row.

**Related feedback: choosing a query**

| Method | Result | If nothing matches |
| --- | --- | --- |
| `where(...)` | A query relation for matching records | Empty collection when loaded |
| `find_by(...)` | One matching object | nil |
| `find_by!(...)` | One matching object | Raises ActiveRecord::RecordNotFound |

The post show action uses `Post.visible.for_feed.find_by!(slug: params[:id])`. It looks up one visible post by its readable URL identifier. Rails normally maps RecordNotFound to HTTP 404; custom error handling is a separate feedback task.
For editing/deleting, `Current.user.posts.find_by!(...)` restricts the lookup to the current user's posts. That scope enforces ownership.

- [ ] I can explain when SQL runs and what Ruby receives back.

## 6. View: "Turn those objects into HTML"

Files: [index.html.erb](app/views/posts/index.html.erb), [_card.html.erb](app/views/posts/_card.html.erb)

For HTML requests, `format.html` in index allows the normal `posts/index.html.erb` template to render.

```erb
<% @posts.each do |post| %>
  <%= render "posts/card", post: post %>
<% end %>
```

This loops over the array and renders `_card.html.erb` once per post, passing a local variable named `post`.
Inside the card, expressions such as `<%= post.title %>` put escaped text into the output.
`<% ... %>` executes Ruby; `<%= ... %>` also inserts its result into the HTML.

**render** produces output from a template/partial or data. It does not make the browser send another request and does not automatically run another controller action.
**redirect_to** tells the browser to request another URL. After changes, `status: :see_other` sends HTTP 303 so the follow-up request uses GET. That redirect is not part of this ordinary feed GET.

The card uses `<article>` because a post is a self-contained item. `<div>` groups content without adding that semantic meaning.

- [ ] I can explain how a Post object's title becomes text on the page.

## 7. Helpers and pictures: "Build the card's details"

File: [application_helper.rb](app/helpers/application_helper.rb)

Helpers keep reusable display code out of templates. Examples here are `initials`, `avatar_class`, and `photo_for`; Rails provides helpers such as `link_to` and `image_tag`.

```ruby
def photo_for(post, **options)
```

`**options` collects keyword arguments into a hash. Calling another method with `**options` passes them on as keyword arguments, such as `alt:` and `loading:`.

There are TWO image sources in this app:

| Kind | Where the image bytes live |
| --- | --- |
| Uploaded photo | Local `storage/` folder through Active Storage; attachment links and metadata live in SQLite. |
| Demo photo | `public/demo/`, referenced by URLs such as `/demo/coast.jpg`. |

The HTML contains an image URL. The browser requests the image separately; the database row does not contain the image pixels in this setup.
**The public folder is used. Do not remove it as unused.** The feed banner and demo-photo helper reference it.

- [ ] I can explain why photo metadata and image bytes are different things.

## 8. Layout and browser: "Show the completed page"

File: [application.html.erb](app/views/layouts/application.html.erb)

The shared layout supplies the surrounding page. Its `yield` inserts the rendered view.
Rails sends an HTTP response containing HTML. The browser displays it and loads referenced CSS, JavaScript and images.

Importmap connects JavaScript import names to URLs:

- `config/importmap.rb` defines the mappings.
- `javascript_importmap_tags` in the layout emits the map and entry-point tags.
- `app/javascript/application.js` imports Turbo and the controllers.
- `app/javascript/controllers/` contains Stimulus behavior.

`stale_when_importmap_changes` includes importmap changes in HTML ETag calculation, helping invalidate cached HTML when mappings change. It does not retrieve posts or query SQLite.

- [ ] I can explain what Rails renders and what the browser does afterward.

## 9. Prove the flow with a spec

File: [day5_posts_spec.rb](spec/requests/day5_posts_spec.rb)

The existing example named "renders a saved post in the feed" does this:

1. Creates a post in the separate test database.
2. Sends `get posts_path` through Rails.
3. Expects HTTP 200.
4. Expects the post title inside the response HTML.

That proves a saved record reaches the HTML response. It does not test the browser's visual appearance or JavaScript.

- [ ] I can identify the setup, request and expectations in this spec.

## Try a read-only console query

From PowerShell in the Fieldnotes folder:

```powershell
ruby bin/rails console
```

Then enter these ONE AT A TIME:

```ruby
posts = Post.visible.for_feed.recent.limit(2).to_a
posts.map(&:title)
post = posts.first
post&.user&.display_name
```

The last expression returns nil if there are no posts. The console reads the model/database directly; it skips the browser, route, controller and view.

## My explanation from memory

Complete this without looking above:

"The browser requests ___. The route chooses ___. The controller asks ___ for ___. Active Record reads ___. The view uses ___ to produce ___. The layout ___. The browser receives ___."

- [ ] I can explain the entire feed flow and point to each file.

## Feedback that belongs to other flows

Do not force every review question into a read request:

- Creating/updating: validates versus validate, uniqueness scope, attr_readonly, form errors.
- Deleting: destroy versus destroy_all, callbacks and failure handling.
- Password reset/email: mailers and deliver_later.
- Database setup/testing: migration indexes and fixtures.

Track those in [FEEDBACK-CHECKLIST.md](FEEDBACK-CHECKLIST.md). This guide has not changed application behavior or completed those fixes.
