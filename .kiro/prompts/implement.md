---
description: Execute the approved Kiro Spec phase by phase, with tests and review.
---

Read the approved `tasks.md` from the relevant `.kiro/specs/<feature>/` directory (the user will tell you which feature, or you should infer from the most recent spec).

Execute the tasks **one phase at a time**:

1. Implement the next pending task from `tasks.md`.
2. Delegate to the `test-runner` subagent to verify. If tests fail, fix before moving forward — do not advance with red tests.
3. Mark the task as done in `tasks.md` and move to the next.

When all tasks are complete:

- Delegate to the `code-reviewer` subagent to review the full set of changes.
- Address any **Critical** findings before stopping.
- Stop and report. Do NOT commit on your own — `@commit` is a separate step the user invokes.

Do NOT batch multiple phases into a single turn. The point of phase-by-phase execution is that the human can interrupt or redirect between phases.
