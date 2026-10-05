# Fieldnotes

A photo-sharing Rails app with a responsive editorial interface, public profiles, posts, comments, likes, bookmarks, follows, and an admin moderation workspace.

## Run on this laptop

Open this folder in VS Code. Choose **Terminal → Run Task → Start Fieldnotes**.

Or use PowerShell:

```powershell
cd D:\OmarDev\workspace\rails-learning\fieldnotes
ruby bin/rails server -b 127.0.0.1 -p 3001
```

Open http://localhost:3001. If it is already running, just open the link.

## Create your account and try admin access

Use **Join Fieldnotes** to create your account in the browser.
Passwords must be at least 12 characters. Never paste a password into chat.

All public signups are ordinary members. To make your own account an admin, open a second project terminal:

```powershell
bundle exec rake "fieldnotes:promote[YOUR_USERNAME]"
```

Replace YOUR_USERNAME with the username you chose. Then use http://localhost:3001/admin/login.
This is an explicit local operation; signup cannot choose an admin role.
Alternatively, choose **Terminal → Run Task → Grant admin to username** in VS Code and enter your username.

## What works

- Sign up, sign in, sign out; separate admin sign-in entry.
- Create, read, edit, delete your own posts.
- Upload a JPEG, PNG, or WebP photo up to 5 MB, with a browser preview.
- Public profiles and editable display name/bio.
- Comments with author-only deletion.
- Like/unlike; bookmark/unbookmark; follow/unfollow.
- Search, topic filters, following feed, saved collection, feed pagination.
- Admin counts, member list, and reversible post hiding.
- Accessible form labels, mobile layout, empty states and validation feedback.

## Tests

```powershell
ruby bin/rails db:migrate RAILS_ENV=test
bundle exec rspec
```

RSpec uses a separate SQLite test database and transactional examples.
The suite checks ownership, role escalation, admin restrictions, social interactions, uploads and validation.
The app was also checked in Chrome at desktop and phone sizes.

## Setup on another development machine

Use Ruby 3.4+ and Rails dependencies declared in Gemfile.

```powershell
bundle install
ruby bin/rails db:prepare
ruby bin/rails db:seed
```

Seeds are development-only and do not overwrite existing records.
The fictional sample accounts cannot be signed into using a shared demo password. Make your own account.

## Data and scope

Database: storage/development.sqlite3.
Uploads: storage/.
Both remain local and are excluded from Git, as are credentials and logs.
This app is a local learning demo; email verification, recovery emails, chat, notifications and deployment are not configured.
Hiding a post removes it from public app pages; it does not revoke previously shared Active Storage image URLs.
Demo photo sources are listed in PHOTO_CREDITS.md.

Read **LEARNING.md** for the exact route → controller → model → database → view flow.
Read **DEMO.md** for a short presentation plan.
