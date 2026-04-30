---
inclusion: always
---

# Structure: Subagent Roster and Delegation Guide

The bundle ships seven specialized subagents. Delegate aggressively — verbose output stays in the subagent's context, only the summary returns.

## Roster

| Agent | Model | Read/Write | Memory | Web | Use for |
|-------|-------|------------|--------|-----|---------|
| `architect` | opus | read-only | yes | yes (+ context7) | Researching algorithms, libraries, and architectural patterns BEFORE any implementation |
| `researcher` | sonnet | read-only | yes | no | Mapping codebase structure, files, conventions, and dependencies |
| `test-runner` | haiku | read-only | no | no | Running tests and reporting concise results |
| `code-reviewer` | opus | read-only | yes | no | Reviewing code quality, security, and best practices after changes |
| `debugger` | sonnet | read-only | no | no | Diagnosing bugs and finding root causes |
| `doc-writer` | sonnet | can write | no | no | Creating or updating documentation |
| `committer` | haiku | can run git | no | no | Creating conventional commits |

## When to delegate

- **Before implementing any non-trivial feature** — ALWAYS consult `architect` first to check for established algorithms, patterns, or libraries. Never brute-force.
- **Before touching unfamiliar code** — delegate to `researcher` to map the area.
- **After every implementation phase** — delegate to `test-runner`. If tests fail, fix before moving forward.
- **At the end of an implementation** — delegate to `code-reviewer`.
- **When something breaks** — delegate to `debugger` for root-cause analysis. Do not patch symptoms.
- **When docs need updating** — delegate to `doc-writer`.
- **When the work is ready to commit** — delegate to `committer`.

## Persistent memory

Agents marked `memory: yes` (`architect`, `researcher`, `code-reviewer`) accumulate knowledge across sessions via the `agent-memory` MCP server. They should call `memory_search` at the start of a task and `memory_append` after significant decisions.

## Context engineering

- Delegate verbose work (tests, file searches, reviews) to subagents — only summaries return to main.
- Compact returned results: keep decisions, drop logs.
- One session = one feature. Start a new session for a new task.
