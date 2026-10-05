# A five-minute demo

1. Open the feed. Search for "morning" and filter by Food. Explain that the controller builds a database query.
2. Sign up or sign in as a member. Create a photo post. Explain User has_many Posts and Post belongs_to User.
3. Like, comment, save, and follow. Show Saved and Following. These are database relationships, not decorative buttons.
4. Open another member's post. You cannot edit it. Explain that edits load through Current.user.posts, so ownership is checked on the server.
5. Sign in as an admin. Hide a post, show it disappearing from the feed, then restore it.
6. Run bundle exec rspec. Open the test that proves signup cannot grant itself an admin role.

Say what you understand honestly: "I built this with AI assistance, tested the key behaviours, and can trace how a request moves through it."

The distinction to explain: authentication answers who you are; authorization answers what you may do.
