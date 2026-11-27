---
name: watching-ci
description: Watch a pull request's CI checks with the GitHub CLI and report when they finish, with failed checks marked error (required) or warning (not required) and linked to their output. Use right after creating a PR, or when Shaun asks to watch, monitor, or check CI for a PR.
---

# Watching CI

## 1. Start the watcher in the background

Run this as a **background** Bash command (`run_in_background: true`) so the session isn't blocked and no tokens are spent while CI runs. Don't poll it. You'll be notified when it exits.

```sh
PR=<number>
# Checks can take a moment to register on a new PR; wait up to ~2 minutes.
for _ in $(seq 1 12); do
  gh pr checks "$PR" --json name -q 'length' 2>/dev/null | grep -qv '^0$' && break
  sleep 10
done
gh pr checks "$PR" --watch --interval 30
```

Tell Shaun in one line that the watcher is running, then carry on with any other work.

The exit code doesn't matter: `--watch` exits non-zero when checks fail. Always continue to step 2.

## 2. Collect results

When the watcher exits, run:

```sh
gh pr checks "$PR" --json name,workflow,bucket,state,link
gh pr checks "$PR" --required --json name 2>/dev/null || echo '[]'
```

The JSON output has no "required" field, so the second command gives the required set. If the repo has no required checks it errors, so treat that as an empty list.

Severity for checks with `bucket` of `fail` or `cancel`:
- **error:** the check's `name` is in the required set
- **warning:** it isn't

Ignore checks with `pass` or `skipping`. If anything is still `pending` (the watcher was interrupted), say so.

## 3. Report

All passing:
```
✅ CI passed on #<PR> (<n> checks)
```

With failures, errors first:
```
❌ CI failed on #<PR>: <e> errors, <w> warnings

| Severity | Check | Workflow | Output |
|---|---|---|---|
| error | <name> | <workflow> | [logs](<link>) |
| warning | <name> | <workflow> | [logs](<link>) |
```

Stop there. Don't investigate or fix failures unless Shaun asks.
