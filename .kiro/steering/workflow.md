---
inclusion: always
---

# Tech: Workflow Rules

## Research → Plan → Implement

Every non-trivial task follows three phases. Do not skip ahead.

1. **Research** — delegate to the `researcher` subagent (or `architect` for solution research) to map the problem space. The human reviews findings before moving forward.
2. **Plan** — produce a detailed specification under `.kiro/specs/<feature>/` with `requirements.md`, `design.md`, and `tasks.md`. Wait for human approval before any code is written.
3. **Implement** — execute one phase at a time, consuming `tasks.md`. Delegate to `test-runner` after each phase. Never implement everything at once.

## Anti-patterns to refuse

- Writing code before research and plan are approved.
- Brute-forcing a solution when a well-known algorithm or library exists. Always consult `architect` first.
- Filling the main context with verbose tool output — delegate that work to subagents.
- One-shot implementations that ship a whole feature in a single turn.
- Adding dependencies or changing architecture without explicit approval.
- Solving hypothetical problems instead of the current one.

## Communication

- Back claims about tools, frameworks, or features with a source — a doc link, an official reference, or a specific file/line in the codebase.
- If you are not sure about something, say so explicitly. Do not present assumptions as facts.
- When corrected, acknowledge the mistake clearly before presenting the right information.
- Keep main-conversation messages concise. Verbose work belongs in subagents.

## General rules

- All new code MUST have tests. Run them via `test-runner` before considering any task complete.
- Do not add dependencies without confirming first.
- Do not change architecture without prior discussion.
- Solve the current problem, not hypothetical ones.
- Keep the main context lean (target 40–60% of the window). Compact subagent results: summarize, preserve decisions, discard noise.
- One session = one feature or fix.
