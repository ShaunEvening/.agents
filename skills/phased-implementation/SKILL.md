---
name: phased-implementation
description: Shaun's workflow for implementing code changes — plan the work as small reviewable phases, validate each one, stop for explicit approval, then commit and continue. Use for any feature, bug fix, refactor, or other task that changes code beyond a trivial one-line edit.
---

# Phased implementation

Shaun reviews every change before it is committed. The work is split into small phases so each review is quick and each commit tells one clear story.

## 1. Plan the phases

Before writing code, propose a phase plan and wait for Shaun to confirm or adjust it.

```
## Plan: <task>

1. <phase name>: <what changes and why>
2. <phase name>: <what changes and why>
3. ...
```

A good phase:
- is one logical change that maps to one commit,
- can be reviewed in a few minutes,
- leaves the code working (it builds, and tests pass),
- keeps refactors separate from behaviour changes,
- includes the tests for the code it adds or changes.

Prefer more, smaller phases over fewer, larger ones. If a phase grows much bigger than planned while you work on it, stop and propose splitting it.

## 2. Implement one phase

Do only the work for the current phase. If you notice something out of scope, note it for later instead of fixing it now.

## 3. Validate

Before asking for review, check the phase works:
- Run the `quality-checker` agent on the phase's changes. It runs type-check, lint, format check, and tests in check-only mode and reports failures without fixing them.
- For JS/TS changes, run the `ts-style-reviewer` agent at the same time.

Fix any "must fix" and "should fix" findings yourself, then run `quality-checker` again to confirm. Pre-existing failures aren't part of the phase: mention them, but don't fix them unless Shaun asks.

If something can't be fixed within the phase, report it honestly rather than hiding it.

## 4. Stop for review

Present the phase and then **stop**. Do not start the next phase.

```
## Phase <n>/<total>: <phase name>

<2–4 sentences on what changed and why>

**Files:** <list of files changed>
**Validation:** <what you ran and the results>
**Notes:** <decisions, trade-offs, or anything Shaun should look at closely>

**Proposed commit:** `<conventional commit message>`

Approve to commit and continue to phase <n+1>: <next phase name>.
```

## 5. Handle the response

- **Explicit approval** (for example "approved", "lgtm", "looks good, commit", "ship it"): commit with the proposed message, following the `writing-commits-and-prs` skill, then start the next phase.
- **Feedback or change requests:** make the changes, validate again, and present the phase again. Don't commit.
- **Questions, or anything ambiguous:** answer and wait. A question is not approval.

Approval covers only the current phase. Never commit a phase that hasn't been approved, and never batch several phases into one approval unless Shaun asks.

## Track feedback for the retrospective

Throughout the task, keep a running list of:
- feedback and corrections Shaun gives, and
- changes Shaun makes by hand. Before committing each approved phase, run `git status` and `git diff` and compare them with what you wrote. Anything you didn't write is a hand edit. Note what changed and, if you can tell, why.

Include hand edits in the commit as part of the approved phase.

## 6. Finish

When the last phase is committed:
1. Summarise the task: phases completed, commits made, and anything left for later.
2. Run the `workflow-retrospective` skill.
3. Ask whether Shaun wants a PR. Don't push or open one without a go-ahead.
