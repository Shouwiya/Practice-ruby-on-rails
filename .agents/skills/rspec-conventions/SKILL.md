---
name: rspec-conventions
description: Write or update RSpec model and request tests in this Rails project. Use when asked to test validations, associations, or HTTP behaviour, or to edit files under spec/.
---

# RSpec conventions

- Read the relevant model, route, controller, and existing spec before choosing assertions.
- Put model specs in spec/models and HTTP request specs in spec/requests. Prefer request specs over controller specs.
- Use describe for the subject, context for a situation, and it for one observable behaviour with a clear sentence.
- Use let for per-example test data; use let! only when the record must exist before the action. Avoid instance variables in specs.
- For validation tests, make every unrelated required field valid so the example isolates one rule. Check the relevant field's errors.
- For create/update requests, assert both the HTTP response and the actual database result. For rejected input, assert no unintended data change.
- Test ownership and signed-out access when the feature requires authentication. Reuse existing support helpers where appropriate.
- Use only the isolated test database. Never print passwords, cookies, tokens, or private keys; generate disposable test credentials in memory if needed.
- Run the affected files with bundle exec rspec followed by their paths. Report failures honestly. Do not weaken a correct assertion merely to make a test pass.
- If asked for a learning exercise, ask for the learner's prediction before their run. Clearly distinguish an intentional temporary failure from a completed passing implementation.

