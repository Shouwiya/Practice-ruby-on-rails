# Explain this GitHub setup

This is an AI-assisted walkthrough, not the PDF's independently written README exercise.
Brownie points depend on your own explanation and your mentor's assessment.

## Commit, branch, merge, push

- A commit records a named snapshot of source changes locally. It does not upload
  anything by itself and does not back up the database.
- A branch is a named line of development. feature/rails-built-in-auth describes
  the concrete change: replace Devise with the Rails authentication pattern.
- Small meaningful commits let a reviewer understand one purpose at a time,
  and make it easier to locate a regression or revert a specific source change.
- A merge brings the tested feature branch into the main development branch.
  We preserve the existing history instead of rewriting or force-pushing it.
- A push uploads commits and branch references to the GitHub repository.

The authentication code and its tests belong together. Its documentation and CI
setup can be separate commits because they have separate, reviewable purposes.

## CI: .github/workflows/rspec.yml

Every push or pull request starts a GitHub Actions job on a fresh Windows runner.
It checks out source, installs Ruby 3.4 and the locked gem dependencies, prepares
an isolated TEST SQLite database, checks Rails autoloading, and runs the whole
RSpec suite. A failed step marks the run red. Nothing automatically deploys.

Windows matches the laptop and the current Windows-only Gemfile.lock. This job
does not prove that the app works on a Linux host. No production database,
personal credentials, uploaded photos, or local logs are sent to the runner.
SECRET_KEY_BASE_DUMMY asks Rails for a disposable dummy key; it is not a real key.

CI gives teammates a repeatable independent check of a pushed change. A local
green test run and an actual green GitHub run are different pieces of evidence.
Open the repository's Actions tab to check the remote result.

## Uploading versus shipping

GitHub hosts the source. It does not run this Rails server just because code was
pushed. GitHub Pages cannot host a server-side Rails app. Shipping live requires
a Rails-compatible host, persistent database/upload storage, production config,
and secrets configured privately with that host. Supabase is not required by
the assignment; it is one optional database/service provider, not a prerequisite.

## Limits on claimed points

- Understand the feature branch, meaningful commits, and merge before claiming it.
- CI only has remote evidence after a GitHub Actions run actually completes.
- The existing README was AI-assisted; write your own for the no-AI README point.
- A green suite alone does not prove every controller action has request coverage.
- A GitHub upload is not the public deployment point.
- Hooks, extra skills, JSON responses, and new features are separate exercises.

## Three questions to practise

1. What is the difference between commit and push?
2. Why does the workflow prepare a test database rather than use your local one?
3. If tests fail on GitHub, has this workflow deployed anything? Why?
