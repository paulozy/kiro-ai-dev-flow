---
description: Research established solutions and produce a Kiro Spec — delegates to the architect subagent.
---

Use the `architect` subagent to research established patterns, algorithms, and libraries for the feature the user just described as free-form input.

After the architect returns its recommendation, create a Kiro Spec under `.kiro/specs/<feature-slug>/` with three files:

- `requirements.md` — what the feature must do, acceptance criteria, edge cases.
- `design.md` — the chosen approach (citing the architect's recommendation), affected files, data flow, risks.
- `tasks.md` — an ordered, phase-by-phase task list ready for `@implement` to consume. Each task should be small enough to test independently.

Stop after writing the spec and ask the user to review and approve it. Do NOT start implementing — `@implement` is a separate step that consumes the approved `tasks.md`.
