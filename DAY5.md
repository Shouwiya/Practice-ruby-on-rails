# Day 5 — one step at a time

The technical starting point is prepared. Completing this worksheet, your skill, and your solo app is your part of the learning gate.
Fieldnotes uses Rails built-in authentication patterns, validations, and RSpec tests.
Do not regenerate authentication over the working app.

## 1. Validation tests
Open spec/models/day5_post_spec.rb.
Before running it, predict the result of each of the three examples.
Run in a Fieldnotes PowerShell terminal:
    bundle exec rspec spec/models/day5_post_spec.rb

Explain: the model enforces a rule; a model spec checks that rule.
These examples check existing rules. Running them is not a new test-first implementation.
For the PDF's true red-to-green step, use the title-presence rule in your solo Book model:
- Write the missing-title spec before adding the validation.
- Predict the failure, then run and see it fail because the Book is considered valid.
- Add the validation yourself, rerun, and see it pass.
- Do not break Fieldnotes' live validation just to repeat the exercise.

## 2. Trace authentication
Open these in order:
1. app/views/sessions/new.html.erb: submits user[email] and user[password].
2. app/controllers/sessions_controller.rb: rate limits login, then User.authenticate_by checks credentials.
3. app/models/user.rb: has_secure_password provides bcrypt password verification.
4. app/controllers/concerns/authentication.rb: require_authentication protects pages.

Next request:
signed fieldnotes_session_id cookie -> Session row -> Current.session -> Current.user.
Cookies and passwords are credentials: do not print them, paste them, or copy them into this worksheet.
Sign out clears authentication and the remember-me cookie.
See AUTHENTICATION.md for migration details and local email limitations.
Authentication: who are you? Authorization: are you allowed to do this?
Admin authorization lives in app/controllers/admin/dashboard_controller.rb.

Your demonstration:
- Signed out: open /posts/new and observe the sign-in redirect.
- Sign in yourself: open /posts/new and see the form.
- Sign out: try again.
- Explain why knowing an admin URL does not grant admin permission.

## 3. Request specs
Open spec/requests/day5_posts_spec.rb.
A model spec tests a model directly. A request spec sends an HTTP request through Rails and checks the response and database.
These tests use a separate test database, not your real posts.

Vocabulary:
- describe: group the behaviour being tested.
- context: group a situation, such as signed in or signed out.
- it: one test/example.
- let: define test data evaluated when first used, fresh for each example.
- before: setup before each example.
- be_valid: passes model validations.
- eq: equals an expected value.
- change(Post, :count).by(1): this operation adds exactly one post.
- have_http_status(:ok): response is HTTP 200.
- redirect_to: response sends the browser to the given URL.

Predict before running:
    bundle exec rspec spec/requests/day5_posts_spec.rb

Explain both checks for a create request:
1. Did the database change?
2. Did Rails send the expected response?
A redirect alone does not prove a record was saved.

## 4. Write your own Codex skill
Create this file yourself:
D:\OmarDev\workspace\rails-learning\fieldnotes\.agents\skills\rspec-conventions\SKILL.md

This is a project-local Codex skill, not ChatGPT Memory or a PowerShell command.
The file needs YAML frontmatter with name and description, followed by your instructions.
Use the name rspec-conventions.
Write the conventions in your own words: model/request spec folders, contexts, let, response and database assertions, test commands.
Make the description say when it should be used.

Open Codex with Fieldnotes as the project so it can discover that repository's skills.
Explicit check: ask "$rspec-conventions Write one new request spec for a case we have not tested."
Inspect whether it read your skill and followed the conventions.
Implicit check in a fresh conversation: ask for a new RSpec test without naming the skill.
If it does not trigger, improve the description; do not claim success just because the file exists.
Codex can detect changed skills; restart it if your new skill does not appear.
Official reference: https://learn.chatgpt.com/docs/build-skills

I have not created or tested this skill for you.

## 5. Solo capstone — Reading List
The PDF asks for a small NEW app with one or two features, not another large social app.
Suggested project location:
D:\OmarDev\workspace\reading_list

Your two features:
- Add and list books (title, author).
- Mark a book as read.

You write the core logic: Book model rules, controller actions, routes and the view that lists books.
Use a Rails app skeleton if useful, but avoid a CRUD scaffold for the core exercise: it would write the actions you are meant to practise.
I can explain errors, ask questions, and review your attempt.

Checklist:
[ ] Invalid book without title is rejected.
[ ] Valid book can be added and listed.
[ ] A book can be marked read.
[ ] Model specs cover validity.
[ ] Request specs cover listing and creation, including response and row count.
[ ] You can explain your own code without reading an AI answer.
[ ] Local Git checkpoint contains source and tests, not credentials or the SQLite database.

The prior AI-built Fieldnotes app is your reference, not proof of a solo capstone.

## 6. Five-minute walkthrough
Use your solo app:
Minute 1: demonstrate its two features.
Minute 2: trace GET /books from route to rendered HTML.
Minute 3: trace submitting a book, including validation failure.
Minute 4: explain the model and show a meaningful passing test.
Minute 5: say how you would add one feature, such as categories.

## Final gate — not yet completed
[ ] Solo app works and you wrote its core logic.
[ ] Your skill is discovered and demonstrably shapes a generated spec.
[ ] You can deliver the walkthrough.
[ ] You skimmed the PDF's "What this guide deliberately leaves out" roadmap.

First move now: read the first example in spec/models/day5_post_spec.rb and explain what be_valid checks.
