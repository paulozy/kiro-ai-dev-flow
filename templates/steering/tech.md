---
inclusion: always
---

<!--
  Template: descreva a STACK técnica e os COMANDOS básicos do projeto.
  Substitua todos os placeholders [entre colchetes] pelas informações reais.
  Apague os comentários HTML (<!-- ... -->) depois de preencher.
-->

# Tech: Stack and Commands

## Languages and runtimes

- [ex.: TypeScript 5.x rodando em Node 20]
- [ex.: Python 3.12]

## Frameworks

- [ex.: Next.js 14 (App Router)]
- [ex.: Express 5]
- [ex.: NestJS 10]

## Storage

- [ex.: PostgreSQL 16 via Prisma]
- [ex.: Redis para cache de sessão]

## Testing

- **Framework**: [ex.: Vitest, Jest, RSpec, Pytest, Go test]
- **Convention**: [ex.: arquivos `*.test.ts` ao lado do código]
- **Run all**: `[comando para rodar toda a suíte]`
- **Run single**: `[comando para rodar um único arquivo/teste]`
- **Coverage**: `[comando para coverage report]` <!-- opcional -->

## Build and deploy

- **Dev server**: `[ex.: pnpm dev]`
- **Build**: `[ex.: pnpm build]`
- **Deploy**: `[ex.: vercel deploy --prod / kamal deploy / fly deploy]`

## Linting and formatting

- **Linter**: `[ex.: pnpm lint]`
- **Formatter**: `[ex.: pnpm format]`
- **Pre-commit**: [ex.: lint-staged, husky, ou nenhum]

## Dependency management

- **Package manager**: [ex.: pnpm, npm, yarn, bun, uv, cargo]
- **Lockfile**: [ex.: pnpm-lock.yaml — sempre versionado]

## Environment variables

<!--
  NÃO commite secrets aqui. Liste só os NOMES das envs necessárias e onde
  obter (ex.: `DATABASE_URL` em 1Password vault X).
-->

- [`VAR_NAME`] — [pra que serve, onde obter]

## Conventions

<!-- Regras técnicas que se aplicam a todo código novo. -->

- [ex.: Imports em ordem stdlib > external > internal]
- [ex.: Sem default exports]
- [ex.: Sem `any` em TypeScript]
- [ex.: Erros sempre em português voltado pra usuário, logs em inglês]
