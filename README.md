# Kiro AI Dev Flow

A structured development methodology distributed as a [Kiro CLI](https://kiro.ai) configuration. It ships specialized subagents, slash-style prompts, steering rules, and MCP servers that enforce **Research → Plan → Implement** on every non-trivial task.

Inspired by practices documented by [Fabio Akita](https://www.youtube.com/watch?v=W1GJjBk4HR0) and Anthropic's [Context Engineering](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents) principles.

## Why This Exists

Working with AI agents on real codebases tends to fail in predictable ways:

- **Context overload** — verbose tool output fills the window and degrades response quality.
- **Brute-force solutions** — the agent jumps straight to code without checking established patterns or libraries.
- **No human checkpoint** — architectural decisions get made without review.
- **Inconsistent quality** — no systematic test or review step.

This bundle splits work across **7 specialized subagents** with isolated contexts, enforces human approval at every architectural decision, and keeps the main conversation lean (40–60% of the context window).

## How It Works

Every non-trivial task follows three phases:

```
┌─────────────────────────────────────────────────────────┐
│                    @research                           │
│  researcher subagent maps the codebase                 │
│  → human reviews findings                              │
├─────────────────────────────────────────────────────────┤
│                    @plan                               │
│  architect subagent researches solutions (web + docs)  │
│  → writes a Kiro Spec under .kiro/specs/<feature>/     │
│  → human approves before any code is written          │
├─────────────────────────────────────────────────────────┤
│                    @implement                          │
│  phase-by-phase execution from tasks.md                │
│  → test-runner validates after each phase              │
│  → code-reviewer checks quality at the end             │
│  → @commit when done                                   │
└─────────────────────────────────────────────────────────┘
```

The key insight: **verbose work happens in subagents** (research, tests, reviews), so the main conversation stays focused.

## Subagents

| Agent           | Model  | Read/Write   | Memory | Web | Purpose                                                                   |
| --------------- | ------ | ------------ | ------ | --- | ------------------------------------------------------------------------- |
| `architect`     | opus   | read-only    | yes    | yes | Research algorithms, libraries, and design patterns before implementation |
| `researcher`    | sonnet | read-only    | yes    | no  | Map codebase structure, files, patterns, and dependencies                 |
| `test-runner`   | haiku  | read + shell | no     | no  | Run tests and report concise results                                      |
| `code-reviewer` | opus   | read-only    | yes    | no  | Review code for quality, security, and best practices                     |
| `debugger`      | sonnet | read + shell | no     | no  | Diagnose bugs and find root causes                                        |
| `doc-writer`    | sonnet | can write    | no     | no  | Create and update documentation                                           |
| `committer`     | haiku  | git          | no     | no  | Create properly formatted git commits                                     |

Subagents marked `memory: yes` use the `agent-memory` MCP server to accumulate knowledge across sessions, getting better at understanding your codebase over time.

## Prompts

| Prompt              | What it does                                                      |
| ------------------- | ----------------------------------------------------------------- |
| `@research <topic>` | Delegates to `researcher` — understand the codebase before acting |
| `@plan <feature>`   | Delegates to `architect` → writes a Kiro Spec for human approval  |
| `@implement`        | Executes the approved Spec phase by phase                         |
| `@review`           | Delegates to `code-reviewer` — review recent changes              |
| `@commit`           | Delegates to `committer` — create a Conventional Commit           |

## Installation

```bash
git clone https://github.com/paulozy/kiro-ai-dev-flow.git ~kiro-ai-dev-flow
cd ~/kiro-ai-dev-flow
./install.sh
```

This symlinks agents, steering files, and prompts into `~/.kiro/`, and merges `mcp.json` (using `jq` if available, otherwise a backup-and-replace). Existing files are backed up as `.bak`.

To remove:

```bash
./uninstall.sh
```

## Setting Up a New Project

After `install.sh` runs, the **methodology steering** (`methodology.md`, `workflow.md`, `subagents.md`) is loaded globally in every project. To describe the project itself — what it does, the stack, the layout — copy the steering templates into your project and fill them in:

```bash
cd ~/your-project
mkdir -p .kiro/steering
cp ~/kiro-ai-dev-flow/templates/steering/*.md .kiro/steering/
# now edit product.md, tech.md, and structure.md with your project's info
```

These three files use Kiro's canonical names and describe **your** project. They live inside your project's repo and should be versioned in git so the whole team shares the same context. Kiro merges global (methodology) steering with project (product/tech/structure) steering automatically.

Each template is heavily commented — open one and the placeholders show what to fill in.

## Day-to-Day Impact

### Before

```
User: "Add authentication to the API"
AI: *immediately writes 500 lines of code*
    *picks a random approach*
    *no tests*
    *context window is now full of noise*
```

### After

```
User: @research authentication patterns in this codebase
  → researcher maps existing auth code, middleware, models
  → human reviews: "we already have JWT utils in src/lib/"

User: @plan add OAuth2 login with Google
  → architect researches: passport.js vs arctic vs custom
  → presents trade-offs with documentation links
  → writes .kiro/specs/oauth-login/{requirements,design,tasks}.md
  → human approves

User: @implement
  → Phase 1: Add OAuth routes → tests pass ✓
  → Phase 2: Token exchange logic → tests pass ✓
  → Phase 3: Session management → tests pass ✓
  → code-reviewer checks quality ✓

User: @commit
  → feat: add google oauth2 login flow
```

### What Changes in Practice

- **No wasted effort.** Research and planning happen before any code is written. You catch wrong approaches early.
- **Context stays clean.** Test output, file searches, and review checklists stay in subagents. Your main conversation remains useful for the full session.
- **Human stays in control.** You review research findings, approve specs, and decide when to commit.
- **Consistent quality.** Every feature gets tested after each phase and reviewed before merging.
- **Knowledge compounds.** Subagents with persistent memory learn your codebase conventions and preferred libraries.
- **One session = one feature.** Context engineering keeps things focused.

## Architecture

After install, the bundle lives in `~/.kiro/` and is loaded by Kiro globally:

```
~/.kiro/
├── steering/
│   ├── methodology.md  # what this bundle is and why (always loaded)
│   ├── workflow.md     # Research→Plan→Implement rules (always loaded)
│   └── subagents.md    # roster and delegation guide (always loaded)
├── agents/
│   ├── architect.json
│   ├── researcher.json
│   ├── test-runner.json
│   ├── code-reviewer.json
│   ├── debugger.json
│   ├── doc-writer.json
│   └── committer.json
├── prompts/
│   ├── research.md     # @research
│   ├── plan.md         # @plan
│   ├── implement.md    # @implement
│   ├── review.md       # @review
│   └── commit.md       # @commit
└── settings/
    └── mcp.json        # context7 + agent-memory MCP servers
```

The bundle uses methodology-specific names (`methodology`, `workflow`, `subagents`) so it doesn't collide with Kiro's canonical names (`product`, `tech`, `structure`) — those are reserved for **your project**, populated from `templates/steering/`.

### Repository layout

```
kiro-ai-dev-flow/
├── .kiro/              # bundle source — symlinked into ~/.kiro/ by install.sh
│   ├── steering/       # methodology.md, workflow.md, subagents.md
│   ├── agents/
│   ├── prompts/
│   └── settings/
├── templates/
│   └── steering/       # copied manually into your project's .kiro/steering/
│       ├── product.md
│       ├── tech.md
│       └── structure.md
├── install.sh
├── uninstall.sh
├── README.md
└── workflow.md
```

Subagents are JSON files declaring model, tool allowlist, MCP servers, and system prompt. Prompts are thin Markdown wrappers that delegate to the right subagent. Steering files with `inclusion: always` are loaded into every session.

## Core Principles

1. **Research before you build.** Always understand the problem space and existing code before writing new code.
2. **Plan before you code.** Get human approval on the approach via a Kiro Spec. Catch misunderstandings before they become bugs.
3. **Test after every phase.** Failures stay small.
4. **Keep context lean.** Delegate verbose work to subagents.
5. **Never brute-force.** The `architect` subagent must be consulted before implementing non-trivial features.

## License

MIT
