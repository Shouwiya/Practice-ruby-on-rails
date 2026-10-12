# Feedback learning checklist

Check **Know** when you can explain it in your own words and show an example in this app. Check **Practise** when you need help or cannot explain it yet. Both start unchecked so you can assess yourself.

Work on one row at a time. Add your explanation or a file path under Notes as you learn.

## Covered together so far

These checkmarks mean we discussed the topic; use the Know column below when you can explain it independently.

- [x] `includes`, associations and N+1 queries; tried the console example.
- [x] `find_by` versus `find_by!`: missing records versus invalid columns.
- [x] `render` versus `redirect_to`, HTTP statuses and `:see_other`.
- [x] Admin hide/restore flow, `update!` and flash notices.
- [x] `helper_method`, view helpers and concerns.
- [x] `**` keyword arguments and Ruby hashes.
- [x] Added explanations to routes and reformatted the long view templates.
- [x] Full existing RSpec suite passed: 84 examples, 0 failures.

## Explain and demonstrate

| Know | Practise | Feedback topic |
| --- | --- | --- |
| ☐ | ☐ | What is the purpose of `includes`? |
| ☐ | ☐ | What is the difference between `find_by!` and `find_by`? |
| ☐ | ☐ | What is the purpose of `status: :see_other`? |
| ☐ | ☐ | What is the purpose of `render`, and what does it do? |
| ☐ | ☐ | What does `helper_method` do? |
| ☐ | ☐ | What does `**` mean in a method's parameters? |
| ☐ | ☐ | What does `if id = cookies.signed[:fieldnotes_session_id]` do? |
| ☐ | ☐ | What is the difference between `where` and `find_by`? |
| ☐ | ☐ | Why use `where(...).find_by(id: id)`? |
| ☐ | ☐ | Where is the session stored? |
| ☐ | ☐ | What does `Rails.env.production?` do? |
| ☐ | ☐ | What does `stale_when_importmap_changes` do? |
| ☐ | ☐ | Where are we using Importmap? |
| ☐ | ☐ | What is the difference between `destroy` and `destroy_all`? |
| ☐ | ☐ | What does `deliver_later` do? |
| ☐ | ☐ | What is the difference between `presence` and `present?`? |
| ☐ | ☐ | What is the purpose of `sanitize_sql_like`? |
| ☐ | ☐ | What is the purpose of Rails helpers? |
| ☐ | ☐ | What does each file in `app/javascript/controllers/` do? |
| ☐ | ☐ | What does each file in `app/mailers/` do? |
| ☐ | ☐ | What is the purpose of `uniqueness: { scope: :post_id }` in Bookmark? |
| ☐ | ☐ | In the Current model, what does `delegate` do? |
| ☐ | ☐ | What is `attr_readonly`? |
| ☐ | ☐ | Where are photos stored? |
| ☐ | ☐ | What is the difference between `validates` and `validate`? |
| ☐ | ☐ | What are `<article>` and `<div>`, and when should each be used? |
| ☐ | ☐ | What does `t.index` do in a migration? |
| ☐ | ☐ | What is the purpose of fixtures, and how are they used? |
| ☐ | ☐ | How do the existing specs work: setup, action, expectation? |

To mark the table, replace `☐` with `☑` in the appropriate column. Move the mark from Practise to Know as you learn.

## Changes to make and verify

- [ ] Handle cases where a record cannot be found.
- [ ] Handle cases where a record cannot be destroyed.
- [ ] Verify both error paths with appropriate specs.
- [x] Check whether the `public` folder is used: the feed and `photo_for` reference `/demo/*.jpg`.
- [x] Keep `public`: its demo images are used by the website.
- [ ] Simplify flows so I can understand and explain them to someone else.
- [ ] Run relevant specs after making changes and understand any failures.

## Notes for the topic I am working on

**Topic:**

**My explanation:**

**Where it appears in Fieldnotes:**

**Example I tried and what happened:**

**What I still need to ask:**

## Reviewer invitation

The reviewer invited questions or clarification on any point. Write a specific question when stuck: “I understand ___, but I do not understand why ___.”

This checklist records the feedback; unchecked boxes do not mean the app is broken. Some items are learning questions, while the changes section tracks implementation work.
