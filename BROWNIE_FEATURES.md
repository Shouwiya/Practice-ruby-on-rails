# The three new exercises

## 1. One resource, two response formats

Open app/controllers/posts_controller.rb. Both index and show use respond_to:

    format.html
    format.json { render json: ... }

GET /posts normally renders the existing HTML view. GET /posts.json returns
structured JSON data. An Accept: application/json header can also request JSON.
Both use the same visible-post query; there is no second database or separate app.
Only the public fields listed in public_post_data are returned. User email,
password fields, roles and session data are not serialized. Numeric post links
still redirect to the slug while keeping JSON when requested. This is a read
interface for index/show, not a complete JSON write API.

Questions: Which format is requested? What selects it? What would happen if
format.json were removed? Why not render an entire User object as JSON?

## 2. Request specs

A request spec sends a simulated HTTP request through Rails routes/controllers
and checks the response and database behavior in the TEST environment. A model
spec checks model behavior directly, without an HTTP request.

spec/requests/posts_formats_spec.rb checks HTML, JSON extension, Accept header,
public fields, hidden posts, numeric redirects, filtering, pagination and guest
access. spec/requests/action_branches_spec.rb adds invalid-edit/profile cases
and exercises the password-controller forms and delivery action with test mail.

Application action coverage map (not a claim of every possible branch):

| Controller/actions | Request specs |
| --- | --- |
| Posts index/show/new/create/edit/update/destroy | social_spec, day5_posts_spec, posts_formats_spec, action_branches_spec |
| Profiles show/edit/update | social_spec, action_branches_spec |
| Comments create/destroy | social_spec |
| Likes create/destroy | social_spec |
| Bookmarks create/destroy | social_spec, authentication_spec |
| Follows create/destroy | social_spec, authentication_spec |
| Sessions new/create/destroy | authentication_spec, rails_sessions_spec, social_spec |
| Registrations new/create | authentication_spec, social_spec |
| Passwords new/create/edit/update | authentication_spec, action_branches_spec |
| Admin dashboard index/moderate | social_spec |

## 3. A second skill that executes a script

.agents/skills/verify-fieldnotes/SKILL.md tells Codex when and how to verify this
project. Its scripts/verify.rb does the work: run RSpec in the test environment,
parse the result, and return a summary. It does not edit source or deploy.

From the repository terminal:

    ruby .agents/skills/verify-fieldnotes/scripts/verify.rb all
    ruby .agents/skills/verify-fieldnotes/scripts/verify.rb posts

In a new Codex session, ask: "Use $verify-fieldnotes to check the post requests."
The script has been run and the skill frontmatter validated. Automatic skill
selection in a fresh session is a separate demonstration, not assumed proven.

## 4. Automatic agent hook

.codex/hooks.json registers SessionStart and PostToolUse commands.
.codex/hooks/rspec_after_edit.rb records a fingerprint of relevant source and test
files, compares it after agent patch/edit/shell tools, and runs the verification
script if something changed. Unchanged calls skip tests. Failures return feedback
to Codex; this cannot undo an edit that has already happened. The hook does not
depend on the model remembering to run a command. No chat/tool payload is saved.
Only fingerprints and test counts go in ignored tmp/agent-checks files.

This is NOT a general VS Code save watcher. A manual save alone does not fire
PostToolUse; the next matching agent tool can detect its changed fingerprint.
It is also NOT CI: GitHub Actions runs separately after pushes/pull requests.

### Activate it yourself

Codex requires review/trust before project hooks run. Open Codex in this project
and type /hooks INSIDE Codex (not at the PowerShell prompt). Review the source
.codex/hooks.json and its Ruby/PowerShell scripts, then trust the listed hooks.
If folder trust is requested, review that too. No bypass flag is necessary.

If codex isn't on PATH, launch from PowerShell with:

    cd D:\OmarDev\workspace\rails-learning\fieldnotes
    $exe = Get-ChildItem "$env:USERPROFILE\.vscode\extensions\openai.chatgpt-*\bin\windows-x86_64\codex.exe" | Sort-Object LastWriteTime -Descending | Select-Object -First 1 -ExpandProperty FullName
    & $exe --no-daemon

The Windows launcher and a simulated PostToolUse event have been tested against
the real suite. Unit specs check unchanged/edit/delete/failure behavior. Actual
automatic firing in your trusted Codex session still needs your activation and
one observable edit demonstration. Do not claim that last step is already done.

Reference: https://learn.chatgpt.com/docs/hooks

The PDF awards understanding, not just files. Practise explaining each part before
claiming its brownie point. The independent README exercise is still yours.
