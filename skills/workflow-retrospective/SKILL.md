---
name: workflow-retrospective
description: End-of-task review that compiles Shaun's feedback and hand edits from the session and proposes concrete updates to Shaun's skills, agents, and CLAUDE.md in ~/.agents. Use when a phased implementation task is finished, or when Shaun asks for a retro or asks what should be updated in the skills.
---

# Workflow retrospective

The point is to make the skills learn: anything Shaun had to correct by hand this time should ideally not need correcting next time.

## 1. Gather the evidence

Collect from the whole task:
- **Explicit feedback:** corrections, preferences, and requested changes Shaun gave during review.
- **Hand edits:** changes Shaun made directly to files. Use the running list kept during the phases. Also compare the committed history (`git log -p <base>..HEAD`) against what you remember writing, in case some were missed.
- **Repeated friction:** anything that had to be redone more than once, or steps where the workflow got in the way.

## 2. Find the patterns

For each item, decide:
- **Is it general or one-off?** A preference that would apply to future work is worth capturing. A decision specific to this task is not.
- **Is it already covered?** Read the relevant files first. If a rule exists but wasn't followed, the fix might be making it clearer or adding an example, not adding a new rule.
- **Where does it belong?**
  - JS/TS style: `~/.agents/skills/writing-typescript/SKILL.md`
  - workflow and review process: `~/.agents/skills/phased-implementation/SKILL.md`
  - commits and PRs: `~/.agents/skills/writing-commits-and-prs/SKILL.md`
  - the style reviewer's checks: `~/.agents/agents/ts-style-reviewer.md`
  - always-on preferences: `~/.agents/CLAUDE.md`
  - specific to this repo only: the repo's own `CLAUDE.md`
  - none of the above: suggest a new skill

## 3. Present proposals

```
## Retrospective: <task>

### What I noticed
- <feedback or hand edit>: <what it suggests> (<how many times>)

### Proposed updates
1. **<file>**: <one-line summary>
   Why: <the evidence>
   ```diff
   <the exact change>
   ```

### Not proposing
- <item>: <why it's one-off or already covered>
```

Keep proposals small and specific. Wording that comes from Shaun's own feedback is usually the best wording.

If there was no meaningful feedback, say so in one line and skip the rest.

## 4. Apply only what's approved

Wait for Shaun to choose which proposals to apply. Edit the files in `~/.agents` (the `~/.claude` entries are symlinks to them). Don't commit the `~/.agents` repo unless asked.
