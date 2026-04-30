---
inclusion: always
---

<!--
  Template: descreva a ORGANIZAÇÃO do código e as CONVENÇÕES estruturais.
  Substitua todos os placeholders [entre colchetes] pelas informações reais.
  Apague os comentários HTML (<!-- ... -->) depois de preencher.
-->

# Structure: Layout and Conventions

## Directory layout

```
[seu-projeto]/
├── src/
│   ├── [módulo-a]/    # [responsabilidade]
│   ├── [módulo-b]/    # [responsabilidade]
│   └── [módulo-c]/    # [responsabilidade]
├── tests/             # [convenção de testes, se separado]
├── docs/              # [se houver]
└── [outros]
```

## Naming conventions

- **Variables and functions**: [ex.: camelCase]
- **Types and classes**: [ex.: PascalCase]
- **Constants**: [ex.: SCREAMING_SNAKE_CASE]
- **Files**: [ex.: kebab-case.ts; componentes React em PascalCase.tsx]
- **Test files**: [ex.: `*.test.ts` ao lado do arquivo testado]

## Architectural patterns

<!--
  Padrões macro que orientam decisões de design. Não é exaustivo — só o que
  é importante para o agente respeitar ao adicionar código novo.
-->

- [ex.: Hexagonal architecture — domínio em `src/domain/`, adapters em `src/adapters/`]
- [ex.: Server Components por padrão; Client Components só quando necessário]
- [ex.: Repository pattern para acesso a dados]
- [ex.: Event-driven entre serviços via fila X]

## File organization rules

- [ex.: Máx. ~300 linhas por arquivo — split antes disso]
- [ex.: Máx. ~50 linhas por função]
- [ex.: Imports em ordem: stdlib → externos → internos]
- [ex.: Um componente público por arquivo]

## Where new code goes

<!--
  Guia rápido do tipo "se vou adicionar X, onde colocar?".
  Reduz a chance de o agente espalhar código em lugares inconsistentes.
-->

- **Nova rota / endpoint**: `[caminho]`
- **Novo componente UI**: `[caminho]`
- **Nova regra de negócio**: `[caminho]`
- **Nova migration**: `[caminho + comando para gerar]`
- **Novo teste**: `[convenção]`

## What to avoid

- [ex.: Não criar novos diretórios top-level sem discutir]
- [ex.: Não usar `any` ou `unknown` sem comentário justificando]
- [ex.: Não acoplar UI a chamadas de DB diretamente]
