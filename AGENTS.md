# Fieldnotes
A local Rails 8.1 learning project. Keep controllers short and use ordinary Rails conventions.
Run: ruby bin/rails server -b 127.0.0.1 -p 3001
Test: bundle exec rspec
Authentication uses Rails has_secure_password, the Authentication concern, Session, and Current models. Authorization is enforced server-side.
Never expose credentials, cookies, master keys, or password digests. Never commit storage or log files.
Public signup must never accept role, user_id, hidden, or demo_image.
Read LEARNING.md for request traces and model relationships.

