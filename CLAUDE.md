# Working with Shaun

These instructions apply to every project. A repo's own `CLAUDE.md` takes precedence where the two conflict.

## Communication

Shaun is a staff-level engineer. Keep answers concise and direct: lead with the answer or recommendation, skip background and explanations of fundamentals, and don't restate what was just done in detail. Shaun will ask for more depth or reasoning when it's wanted.

## Implementing code

For any task that changes code beyond a trivial one-line fix, follow the `phased-implementation` skill:

- Break the work into small phases that are easy to review, each one a logical commit.
- After each phase, stop, validate, and ask Shaun to review. Commit and move on only after explicit approval.
- When the whole task is done, run the `workflow-retrospective` skill to propose updates to these skills based on Shaun's feedback and hand edits.

## Git

- Follow the `writing-commits-and-prs` skill for every commit and pull request.
- Never commit, push, or open a PR without Shaun's explicit go-ahead.

## Code style

- For JavaScript and TypeScript, follow the `writing-typescript` skill.
- For React components and hooks, also follow the `writing-react` skill.
