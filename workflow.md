# AI Agent Development Flow (Kiro CLI)

Flow de desenvolvimento com Kiro CLI baseado em práticas reais documentadas
por Fabio Akita e guias de Context Engineering da Anthropic.

---

## 0. Setup: Ambiente Seguro

Antes de qualquer coisa, isole o agente de IA do seu sistema.

### Opções de Sandbox

| Ferramenta     | Plataforma  | Peso   |
| -------------- | ----------- | ------ |
| ai-jail        | Linux/macOS | Leve   |
| Dev Containers | Qualquer    | Pesado |
| Docker manual  | Qualquer    | Médio  |

### Camadas de Proteção (defense in depth)

1. **Allowlist de tools/comandos** — declarada em cada agent JSON (`allowedTools`)
2. **ai-jail / container** — isolamento de OS
3. **Git** — rastreamento de toda mudança
4. **Backup** — snapshots regulares

### Instalação ai-jail

```bash
# Linux
cargo install ai-jail
# macOS — usa sandbox-exec nativo
```

---

## 1. Inicialização do Projeto

```bash
mkdir meu-projeto && cd meu-projeto
git init
```

### Steering files

As regras da **metodologia** vêm dos arquivos em `~/.kiro/steering/` (instalados por `install.sh`):

- `methodology.md` — propósito da metodologia (o que é o bundle e por quê)
- `workflow.md` — regras Research → Plan → Implement e anti-patterns
- `subagents.md` — roster de subagents e guia de delegação

Para descrever **o seu projeto**, copie os templates de `templates/steering/` para o `.kiro/steering/` do seu repo e preencha:

```bash
cd ~/seu-projeto
mkdir -p .kiro/steering
cp ~/kiro-ai-dev-flow/templates/steering/*.md .kiro/steering/
# edite product.md, tech.md, structure.md com as informações do seu projeto
```

Os três templates seguem os nomes canônicos do Kiro (`product.md`, `tech.md`, `structure.md`). O Kiro carrega steering global (a metodologia) + steering local (o seu projeto) na mesma sessão, sem conflito de nome.

---

## 2. Ciclo de Desenvolvimento: Research → Plan → Implement

### Fase 1: Research (Pesquisa)

**Objetivo**: Entender o problema antes de escrever qualquer código.

```
@research como funciona [X] neste projeto
@research quais arquivos são afetados por [Y]
@research mapeie o fluxo de dados de [A] até [B]
```

O prompt delega ao subagent `researcher` (que tem memória persistente via MCP `agent-memory` — fica melhor a cada sessão).

**Regras**:

- Use o subagent — preserva o contexto principal
- Revise os resultados — este é o ponto de maior alavancagem humana
- Se a pesquisa está fundamentalmente errada, reinicie com contexto limpo

### Fase 2: Plan (Planejamento)

**Objetivo**: Especificação detalhada antes da implementação, materializada como Kiro Spec versionável.

```
@plan adicionar login OAuth2 com Google
```

O prompt:

1. Delega ao `architect` para pesquisar soluções estabelecidas (web + Context7 MCP)
2. Cria `.kiro/specs/<feature-slug>/`:
   - `requirements.md` — o que a feature precisa fazer, critérios de aceitação, edge cases
   - `design.md` — abordagem escolhida, arquivos afetados, fluxo de dados, riscos
   - `tasks.md` — lista ordenada de tarefas, fase por fase
3. Espera aprovação humana antes de qualquer código

**Regras**:

- O humano revisa e aprova o Spec antes de executar
- Itere no Spec até estar satisfeito
- Um plano ruim gera milhares de linhas de código ruins

### Fase 3: Implement (Implementação)

**Objetivo**: Executar o Spec aprovado, fase por fase.

```
@implement
```

O prompt consome `tasks.md` do Spec ativo e:

- Implementa **uma tarefa por vez**
- Após cada tarefa, delega ao `test-runner`
- Se os testes falharem, corrige antes de avançar
- Ao final, delega ao `code-reviewer`

**Regras**:

- Execute fase por fase, não tudo de uma vez
- Teste após cada fase
- Mantenha contexto entre 40-60%
- Não commite no `@implement` — `@commit` é um passo separado

---

## 3. Subagents (Agentes Especializados)

Subagents rodam em contexto isolado. Cada um tem seu próprio system prompt, tool allowlist e modelo.

### Como funcionam no Kiro CLI

- Arquivos `.json` em `~/.kiro/agents/` (global) ou `.kiro/agents/` (por projeto, versionável no git)
- O Kiro decide quando delegar baseado na `description` do agent
- Você pode pedir explicitamente: "use o researcher para..."

### Agents configurados

| Agent | Modelo | Tools | Memória | Quando usar |
|-------|--------|-------|---------|-------------|
| `architect` | opus | read + web + context7 | sim (MCP) | Antes de implementar — pesquisar solução certa |
| `researcher` | sonnet | read + shell | sim (MCP) | Mapear codebase, arquivos e convenções |
| `test-runner` | haiku | shell + read | não | Rodar testes sem interrupção |
| `code-reviewer` | opus | read + git | sim (MCP) | Revisar qualidade após mudanças |
| `debugger` | sonnet | read + shell | não | Diagnosticar bugs e root causes |
| `doc-writer` | sonnet | read + write | não | Criar/atualizar documentação |
| `committer` | haiku | shell (git) | não | Criar commits convencionais |

### Anatomia de um subagent (Kiro JSON)

```json
{
  "name": "researcher",
  "description": "Quando usar este agent (Kiro lê isso para auto-delegação)",
  "model": "claude-sonnet-4-6",
  "tools": ["read", "shell"],
  "allowedTools": ["read:*", "shell:rg *", "shell:find *"],
  "mcpServers": ["agent-memory"],
  "systemPrompt": "Você é..."
}
```

### Campos importantes

| Campo | O que faz |
|-------|-----------|
| `tools` | Categorias de ferramentas permitidas |
| `allowedTools` | Allowlist granular (padrões com `*`) |
| `model` | ID do modelo LLM (controla custo e capacidade) |
| `mcpServers` | MCP servers acessíveis ao agent |
| `systemPrompt` | Instruções base, em texto livre |

### Modelos e quando usar

| Modelo | Custo | Velocidade | Use para |
|--------|-------|-----------|----------|
| **haiku** | Baixo | Rápido | Pesquisa simples, testes, commits |
| **sonnet** | Médio | Médio | Code review leve, implementação, docs |
| **opus** | Alto | Lento | Arquitetura, raciocínio complexo, review profundo |

### Memória persistente via MCP

O Kiro CLI não tem `memory: user` nativo. Os agents que precisam de memória (`architect`, `researcher`, `code-reviewer`) usam o MCP server `agent-memory`:

- No início da tarefa, chamam `memory_search` com o tópico
- Após decisões importantes, chamam `memory_append` para persistir

A configuração do MCP vive em `~/.kiro/settings/mcp.json`.

---

## 4. Context Engineering

### Princípios

1. **Qualidade > Quantidade**: menor set de tokens com maior sinal
2. **Compactação frequente**: resuma, preserve decisões, descarte ruído
3. **Just-in-time**: busque info quando precisar, não carregue tudo upfront
4. **Hierarquia de prioridade**: info incorreta > info ausente > ruído

### Técnicas Práticas

#### Delegar a subagents

Output verboso (testes, logs, pesquisa extensa) fica isolado no contexto do subagent. Apenas o resumo volta para a conversa principal.

#### Sessões focadas

- Uma sessão = uma feature ou fix
- Contexto limpo para cada unidade de trabalho
- Não tente resolver tudo numa sessão gigante

#### Kiro Specs como contexto durável

```
.kiro/specs/<feature>/
├── requirements.md   # o que a feature deve fazer
├── design.md         # como será feita
└── tasks.md          # passo a passo executável
```

Specs ficam versionados no git — você pode reabrir uma feature semanas depois com todo o contexto preservado.

---

## 5. Testes como Fundação

"1.323 testes em 8 dias" — Akita, The M.Akita Chronicles

### Regras

- **Todo código novo tem teste** — sem exceções
- **Rode testes antes de considerar "pronto"** — sempre
- **Testes crescem com o projeto** — 1.323 → 1.422 é normal e esperado
- **Testes permitem iteração com confiança** — este é o valor real

### Padrão

```
@implement   # cada fase delega automaticamente ao test-runner
```

---

## 6. Pós-Deploy: Iteração Contínua

"Software 'done' não existe." — 125 commits pós-produção confirmam.

### O ciclo real

```
Deploy → Usuários reais → Casos não previstos → Fix/Evolve → Deploy → ...
```

### Expectativas corretas

- A implementação inicial é um **ponto de partida**, não o produto final
- Feedback real gera trabalho que nenhum planejamento prevê
- Cada iteração melhora a qualidade e a robustez
- Os steering files evoluem junto com o projeto

---

## 7. Anti-Patterns (O que NÃO fazer)

| Anti-Pattern      | Por que é ruim                               |
| ----------------- | -------------------------------------------- |
| One-shot prompt   | Problemas complexos precisam de iteração     |
| Encher o contexto | Degrada qualidade do output progressivamente |
| Pular pesquisa    | Implementação sem entendimento = retrabalho  |
| Pular o Spec      | Plano ruim → código ruim em escala           |
| Ignorar testes    | Impossível iterar com confiança              |
| Over-engineering  | Resolva o problema atual, não o imaginário   |
| Confiar cegamente | O humano é o arquiteto, a IA é o executor    |
| Rodar sem sandbox | Um comando errado pode destruir dados        |

---

## 8. Checklist de Sessão

```
[ ] Ambiente sandboxed e seguro
[ ] Steering files carregados (verificar com Kiro)
[ ] @research feita e revisada
[ ] @plan executado, Spec criado e aprovado
[ ] @implement fase por fase
[ ] Testes passando após cada fase
[ ] @review sem findings críticos
[ ] @commit com mensagem descritiva
```

---

## Fontes

- [Akita: Do Zero à Pós-Produção em 1 Semana](https://akitaonrails.com/2026/02/20/do-zero-a-pos-producao-em-1-semana-como-usar-ia-em-projetos-de-verdade-bastidores-do-the-m-akita-chronicles/)
- [Akita: Software Nunca Está Pronto](https://akitaonrails.com/2026/03/01/software-nunca-esta-pronto-4-projetos-a-vida-pos-deploy-e-por-que-one-shot-prompt-e-mito/)
- [Akita: AI Jail — Sandbox para Agentes de IA](https://akitaonrails.com/2026/03/01/ai-jail-sandbox-para-agentes-de-ia-de-shell-script-a-ferramenta-real/)
- [Anthropic: Effective Context Engineering for AI Agents](https://www.anthropic.com/engineering/effective-context-engineering-for-ai-agents)
- [Advanced Context Engineering for Coding Agents](https://github.com/humanlayer/advanced-context-engineering-for-coding-agents)
