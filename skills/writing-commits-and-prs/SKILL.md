---
name: writing-commits-and-prs
description: Shaun's conventions for git commit messages (Conventional Commits) and pull requests (repo PR template, "<type>(<JIRA ticket or UNTRACKED>): <title>" titles). Use whenever writing a commit message, committing, or creating or editing a pull request.
---

# Writing commits and PRs

Only commit, push, or open a PR when Shaun has explicitly approved it.

## Commits

Follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

```
<type>[optional scope]: <description>

[optional body]

[optional footer(s)]
```

### Types
| Type | Use for |
|---|---|
| `feat` | a new feature or user-facing capability |
| `fix` | a bug fix |
| `refactor` | restructuring code without changing behaviour |
| `perf` | performance improvements |
| `test` | adding or fixing tests only |
| `docs` | documentation only |
| `style` | formatting only (whitespace, semicolons), with no code change |
| `build` | build system or dependencies |
| `ci` | CI configuration |
| `chore` | maintenance that fits nowhere else |
| `revert` | reverting a previous commit |

### Rules
- **Description:** imperative mood, lowercase, no trailing period, about 72 characters at most. For example `add retry to invoice sync`, not `Added retries.`
- **Scope:** optional. Use the area of the codebase affected, such as `feat(billing): ...`, when it helps. Match scopes already used in the repo's history (`git log --oneline`).
- **Body:** explain *why* the change was made and anything non-obvious. The diff already shows *what* changed. Wrap at 72 characters.
- **Breaking changes:** add `!` after the type or scope (`feat(api)!: ...`) and a `BREAKING CHANGE: <explanation>` footer.
- **One logical change per commit.** If the message needs "and", the commit probably should be split.

### Examples
```
fix(scheduling): prevent double-booking when slots overlap midnight

Slots crossing midnight were compared by time only, so a 23:30–00:30
booking didn't conflict with a 00:00 booking on the next day. Compare
full timestamps instead.
```

```
refactor: extract date formatting into shared utilities
```

## Pull requests

### Title
```
<type>(<JIRA_TICKET or UNTRACKED>): <descriptive title of changes>
```
- `<type>` is a Conventional Commits type from the table above that describes the PR as a whole.
- The scope slot holds the Jira ticket key, such as `PROJ-123`.
- Find the ticket from the branch name, then from commit messages, then from the conversation. If none is found, ask Shaun. Use `UNTRACKED` only when Shaun confirms there is no ticket.
- The title is sentence-style and descriptive: say what the PR does, not which files it touches.

Examples:
- `feat(PROJ-123): add recurring appointment reminders`
- `fix(PROJ-456): prevent double-booking across midnight`
- `chore(UNTRACKED): upgrade eslint to v9`

### Body
1. Use the repo's PR template. Look for it in this order:
   - `.github/PULL_REQUEST_TEMPLATE.md` or `.github/PULL_REQUEST_TEMPLATE` (single template)
   - `.github/PULL_REQUEST_TEMPLATE/` (several templates; choose the one that fits, or ask)
   - `.github/pull_request_template.md`, `PULL_REQUEST_TEMPLATE.md` at the root, or `docs/PULL_REQUEST_TEMPLATE.md`
2. Fill in every section of the template. Keep its headings and checklists, and tick only the boxes that are actually true. If a section doesn't apply, say so ("N/A: no UI changes") rather than deleting it.
3. If the repo has no template, use a short summary, a list of changes, and testing notes.
4. Base the content on the actual commits (`git log <base>..HEAD`) and diff, not on memory of the conversation.

### Creating it
- Use `gh pr create` and pass the body with `--body-file` so the template's formatting survives.
- Show Shaun the title and body before creating the PR, unless Shaun has already approved them.
- After the PR is created, share its URL and start watching CI with the `watching-ci` skill.
