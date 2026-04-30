---
inclusion: always
---

# Product: AI Dev Flow for Kiro

A structured development methodology distributed as a Kiro CLI configuration. It enforces a **Research → Plan → Implement** loop on every non-trivial task, splitting verbose work across specialized subagents so the main conversation stays lean and high-signal.

## What this is

A reusable bundle of:

- **Steering files** — always-loaded rules for the main agent (this file and its siblings).
- **Subagents** — specialized executors with their own model, tools, and system prompt.
- **Prompts** — slash-style entry points (`@research`, `@plan`, `@implement`, `@review`, `@commit`) that delegate to the right subagent.
- **MCP servers** — `context7` for library docs and `agent-memory` for cross-session memory.

## Who it is for

Developers using Kiro CLI on real codebases who want:

- A repeatable workflow that catches wrong approaches before code is written.
- Human checkpoints at every architectural decision.
- A clean main context across long sessions.
- Tests and reviews built into the loop, not optional add-ons.

## Why it exists

Working with AI agents on real codebases tends to fail in predictable ways:

- **Context overload** — verbose tool output fills the window and degrades output quality.
- **Brute-force solutions** — the agent jumps straight to code without checking for established patterns or libraries.
- **No human checkpoint** — architectural decisions happen without review.
- **Inconsistent quality** — no systematic test or review step.

This bundle fixes those by making research, planning, testing, and review first-class steps in the workflow rather than optional habits.
