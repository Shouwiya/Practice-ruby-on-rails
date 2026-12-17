# Fieldnotes

A Rails learning project for sharing photos and short posts. Built independently by Muhammad Omar Amjad during a short internship, with substantial AI assistance. This is a working learning demo for code review, not a production service.

## Stack
Ruby, Rails 8.1, SQLite, server-rendered ERB, Turbo, Stimulus and import maps. Authentication uses Rails sessions and bcrypt (`has_secure_password`). Photos use Active Storage. Tests use RSpec.

## Run locally
Install Ruby 3.4+ (the project pins 3.4.11) and Bundler. From the cloned repository:

```sh
bundle install
ruby bin/rails db:prepare
ruby bin/rails db:seed
ruby bin/rails server -b 127.0.0.1 -p 3001
```

Open http://localhost:3001. No API keys or shared demo password are required locally. Create your own account using **Join Fieldnotes**; passwords require at least 12 characters. Development-only seeds create fictional content without overwriting existing records.

## Features
- Sign up, sign in and sign out using database-backed sessions.
- Create, view, edit and delete your own posts with slug-based URLs.
- Upload JPEG, PNG or WebP photos up to 5 MB, with browser preview.
- Public profiles and editable display name/bio.
- Comments, likes, bookmarks and follows, with server-side ownership checks.
- Search, topic filters, following feed, saved posts and pagination.
- Admin dashboard and reversible post hiding.

To review admin features, promote your own local account explicitly:

```sh
bundle exec rake "fieldnotes:promote[YOUR_USERNAME]"
```

Then visit http://localhost:3001/admin/login. Public signup cannot grant admin privileges.

## Verify
```sh
ruby bin/rails db:prepare RAILS_ENV=test
ruby bin/rails zeitwerk:check
bundle exec rspec
```

RSpec uses a separate SQLite test database and transactional examples. Tests cover authentication, ownership, role escalation, moderation, social interactions, uploads, validation and migration behaviour. GitHub Actions runs the application suite on Windows with Ruby 3.4.

## Code review guide
- `config/routes.rb`: request URLs.
- `app/controllers/posts_controller.rb`: feed, search and post CRUD.
- `app/controllers/concerns/authentication.rb`: session restoration and sign-in requirements.
- `app/models/`: records, relationships and validation.
- `app/views/`: server-rendered pages.
- `app/javascript/controllers/photo_preview_controller.js`: image preview.
- `db/schema.rb`: database structure; `db/migrate/`: schema history.
- `spec/requests/` and `spec/models/`: behavioural tests.

Read [LEARNING.md](LEARNING.md) for request traces, [AUTHENTICATION.md](AUTHENTICATION.md) for authentication details and [DEMO.md](DEMO.md) for a demonstration walkthrough.

## Scope and limitations
Development data and uploads live in `storage/` and are excluded from Git, along with credentials, environment files, logs and temporary files. Use fictional data when reviewing.

Email verification, live password recovery delivery, messaging, notifications and production hosting are not configured. Password recovery is disabled until a delivery service is configured. Hiding a post does not revoke previously shared Active Storage image URLs. Authentication rate limiting uses per-process memory; production would need a shared store. This repository contains source code, not a hosted website.

Demo photo attribution is in [PHOTO_CREDITS.md](PHOTO_CREDITS.md). Older personal worksheets and editor/agent tooling were backed up outside this repository during review preparation. Application code, migration history and application tests are preserved.
