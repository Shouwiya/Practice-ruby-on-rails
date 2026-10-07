---
name: verify-fieldnotes
description: Run Fieldnotes Rails verification and explain the RSpec result using a bundled Ruby script. Use when asked to verify Fieldnotes changes, check its post endpoints, or run its model/request suite.
---

# Verify Fieldnotes

Run the bundled script from the Fieldnotes repository:

    ruby .agents/skills/verify-fieldnotes/scripts/verify.rb all

Use `posts` for the post request suites or `models` for model specs. With no
argument the script runs the whole suite. It forces RAILS_ENV=test and removes
DATABASE_URL from the child environment so it uses config/database.yml's isolated
test database. Never supply development credentials or copy databases to test.

The script exits nonzero on failure and prints only a summary plus failed example
names, not user records, cookies, password hashes, or reset tokens. Use `--json`
for automation. Explain what the selected specs check, the example/failure count,
and any limitations. If failure details are needed, inspect the relevant test and
code before choosing a focused diagnostic; never claim a skipped check passed.

This skill runs verification; it does not authorize edits, deployments, commits,
or pushes. Automatic discovery may require opening a new Codex session. It is
also explicitly invocable as `$verify-fieldnotes`.
