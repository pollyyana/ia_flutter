# Como o AgentSpec funciona por debaixo dos panos

> Guia para entender a mecânica do AgentSpec e construir um workflow customizado.

---

## Sumário

1. [A ideia central](#1-a-ideia-central)
2. [As 4 peças](#2-as-4-peças)
3. [Peça 1 — Skills (os comandos `/`)](#3-peça-1--skills-os-comandos-)
4. [Peça 2 — Rules (configuração que entra sozinha)](#4-peça-2--rules-configuração-que-entra-sozinha)
5. [Peça 3 — Agents (subagentes especialistas)](#5-peça-3--agents-subagentes-especialistas)
6. [Peça 4 — Arquivos de estado (a memória entre comandos)](#6-peça-4--arquivos-de-estado-a-memória-entre-comandos)
7. [O pipeline completo, passo a passo](#7-o-pipeline-completo-passo-a-passo)
8. [O orquestrador `*-run-tasks` em detalhe](#8-o-orquestrador--run-tasks-em-detalhe)
9. [Padrões de prompt que fazem tudo funcionar](#9-padrões-de-prompt-que-fazem-tudo-funcionar)
10. [O que fica "escondido"](#10-o-que-fica-escondido)
11. [Criando o seu workflow customizado](#11-criando-o-seu-workflow-customizado)
12. [Exemplo completo: workflow mínimo para Flutter MVVM + Provider](#12-exemplo-completo-workflow-mínimo-para-flutter-mvvm--provider)
13. [Checklist e erros comuns](#13-checklist-e-erros-comuns)

---

## 1. A ideia central

**Não existe nenhum programa rodando.** O AgentSpec é quase 100% arquivos Markdown que o Claude Code lê. A única exceção é o script `skills/agent-spec-adr-reindex/scripts/reindex.cjs`, em Node.

Todo o "motor" é **texto com instruções muito bem estruturadas**, apoiado em recursos nativos do Claude Code:

| Recurso nativo do Claude Code | Como o AgentSpec usa |
|---|---|
| Skills (`.claude/skills/`) | Cada etapa do workflow é um comando `/agent-spec-...` |
| Rules (`.claude/rules/`) | Paths canônicos e convenções compartilhadas entre as skills |
| Subagents (`.claude/agents/`) | Gates de qualidade (QA e revisão de arquitetura) |
| Ferramenta `Agent` | O orquestrador delega a implementação e a validação a subagentes |
| Ferramenta `AskUserQuestion` | Pergunta ao usuário em vez de inventar |
| Arquivos no disco | Guardam o estado do pipeline entre um comando e outro |

> **Resumo:** dá para entender o AgentSpec como "prompts gigantes, organizados em fases, que salvam o resultado em arquivos e chamam outros prompts".

---

## 2. As 4 peças

```
.claude/
├── skills/                      ← PEÇA 1: comandos /
│   └── agent-spec-xxx/
│       ├── SKILL.md             ← o prompt principal (com frontmatter)
│       ├── assets/              ← templates dos documentos gerados
│       ├── references/          ← textos longos lidos só quando necessário
│       ├── scripts/             ← scripts executáveis (raro)
│       └── evals/               ← casos de teste da skill (opcional)
├── rules/                       ← PEÇA 2: contexto injetado automaticamente
│   └── agent-spec-*.md
└── agents/                      ← PEÇA 3: subagentes
    └── agent-spec-*.md

docs/specs/features/{feature}/{version}/   ← PEÇA 4: estado e artefatos
├── intent.md / scope.md / prd.md / tech_spec.md
├── task_plan.md
├── tasks/T1.md, T2.md ...
└── _run/
    ├── minispec_state.yaml      ← em que etapa a feature está
    ├── run-report.md            ← relatório humano
    └── tmp/T{N}.md              ← memória temporária de retry
```

---

## 3. Peça 1 — Skills (os comandos `/`)

### 3.1 Anatomia do `SKILL.md`

Exemplo real (`agent-spec-minispec-generate-scope/SKILL.md`):

```markdown
---
name: agent-spec-minispec-generate-scope
description: Gera SCOPE do framework miniSpec a partir de uma INTENT aprovada...
user-invocable: true
disable-model-invocation: true
argument-hint: <caminho do intent.md>
---

# Skill: agent-spec-minispec-generate-scope

PERSONA: Você é um Arquiteto de Software Sênior...

## Visão Geral
## Paths (Resolução)
## Princípio Fundamental
## FASE 0 — Pesquisa Obrigatória do Projeto
## FASE 1 — Construção do SCOPE
## FASE 2 — Detecção de Candidatos a ADR
## FASE 3 — Salvar Arquivo (OBRIGATÓRIO antes de apresentar)
## FASE 4 — Saída Esperada
## FASE 5 — Estado do Pipeline (APÓS aprovação do usuário)
## Guardrails Invioláveis
## Checklist Final
## Exemplo de Output Esperado
```

### 3.2 Os campos do frontmatter

| Campo | O que faz |
|---|---|
| `name` | Nome do comando, que vira `/agent-spec-minispec-generate-scope` |
| `description` | Aparece no menu `/` e é usado pelo Claude para decidir se a skill é relevante |
| `user-invocable: true` | Aparece no menu `/` (o padrão já é `true`) |
| `disable-model-invocation: true` | **O Claude nunca roda a skill sozinho.** Só roda quando você digita o comando |
| `argument-hint` | Dica do argumento que aparece no autocomplete |
| `allowed-tools` | Restringe as ferramentas que a skill pode usar (ex.: `Read, Bash`) |

> **Por que `disable-model-invocation: true` em 31 das 36 skills?** Num workflow com etapas e aprovações, você não quer que o Claude "pule" para gerar tasks só porque você mencionou a palavra "task". Cada etapa é disparada **por você, explicitamente**.
>
> As 5 que o Claude pode usar sozinho (`guide`, `docs-sync`, `readme-generator`, `semantic-commit`, `testing-best-practices`) são ferramentas de apoio, não etapas do pipeline.

### 3.3 Como o argumento chega

Quando você digita:

```
/agent-spec-minispec-generate-scope docs/specs/features/login/v1/intent.md
```

o Claude Code carrega o conteúdo do `SKILL.md` como instrução e passa o texto depois do comando como argumento. A skill tem uma seção `## Entrada` que diz o que fazer com ele.

### 3.4 Subpastas da skill

- **`assets/`**: templates do documento final. Exemplo: `scope_template_mobile.md`, `scope_template_web.md`, `scope_template_backend.md`. A skill escolhe o template conforme a variante que você responde na FASE 0.0.
- **`references/`**: **progressive disclosure**. Em vez de um `SKILL.md` com 3.000 linhas, a skill diz "antes da FASE 3, leia `references/qa-validator-prompt.md`". Assim o texto só entra no contexto quando é necessário, o que **economiza tokens**.
- **`scripts/`**: código executado via Bash. Exemplo: `reindex.cjs` regenera o `docs/adr/INDEX.md`.
- **`evals/`**: `evals.json` e `fixtures/` com repositórios de exemplo, usados para medir se a skill gera o resultado certo. Servem para desenvolver a skill e não são usados no dia a dia.

---

## 4. Peça 2 — Rules (configuração que entra sozinha)

### 4.1 O que é uma rule

Um `.md` em `.claude/rules/` com frontmatter `paths:`. O Claude Code **injeta o conteúdo da rule no contexto quando trabalha com arquivos que batem com aqueles globs**.

```markdown
---
description: Paths canônicos do framework miniSpec...
paths:
  - ".claude/skills/agent-spec-minispec-*/**"
  - ".claude/skills/agent-spec-debt-resolution/**"
---

# miniSpec — Paths do Workflow

- **minispec.intent.path**: `/docs/specs/features/{feature}/{version}/intent.md`
- **minispec.scope.path**: `/docs/specs/features/{feature}/{version}/scope.md`
- **minispec.state.path**: `/docs/specs/features/{feature}/{version}/_run/minispec_state.yaml`
```

### 4.2 O truque: a rule como "arquivo de configuração"

Repare que o glob aponta para **a própria pasta da skill**. Quando `/agent-spec-minispec-...` roda, o `SKILL.md` dela está em `.claude/skills/agent-spec-minispec-*/`, a rule casa e é carregada junto.

Na prática, as rules funcionam como **variáveis globais**:

- A skill **nunca** escreve um path fixo. Ela escreve "salve em `minispec.scope.path`".
- A rule define `minispec.scope.path = /docs/specs/features/{feature}/{version}/scope.md`.
- Se você quiser mudar a estrutura de pastas, **muda em um lugar só** (na rule), e todas as skills seguem.

### 4.3 Como as rules estão divididas

| Rule | Carrega quando | Conteúdo |
|---|---|---|
| `agent-spec-shared.md` | Qualquer skill dos workflows | Regras cross-workflow (ex.: acentuação pt-BR em todo artefato) |
| `agent-spec-workflow-rules.md` (711 linhas) | `docs/specs/**`, `docs/prds/**`, `docs/adr/**` e skills | Critical paths, relatórios, memória temporária, nomenclatura |
| `agent-spec-sdd-workflow-rules.md` | Skills `sdd-*` | Paths do SDD (PRD → Tech Spec → Tasks) |
| `agent-spec-minispec-workflow-rules.md` | Skills `minispec-*` | Paths do miniSpec (Intent → Scope → Tasks) |
| `agent-spec-taskcard-workflow-rules.md` | Skills `taskcard-*` | Paths do TaskCard (task avulsa) |
| `agent-spec-adr-workflow-rules.md` | `docs/adr/**` e skills `adr-*` | Paths e critérios de ADR |

> **Por que dividir?** Os três frameworks (SDD, miniSpec e TaskCard) compartilham `docs/specs/`. Se tudo estivesse numa rule só, rodar o miniSpec carregaria as regras do SDD, o que gasta tokens e confunde o modelo. A divisão por `paths:` garante que **só entra o que interessa**.

---

## 5. Peça 3 — Agents (subagentes especialistas)

### 5.1 Anatomia

```markdown
---
name: agent-spec-qa-validator
description: "QA Validator agnóstico de stack. Gate 1 do pipeline... Retorna EXCLUSIVAMENTE JSON."
model: sonnet
color: red
---

PERSONA: Você é um QA Staff Engineer...
IDIOMA: pt-BR.
FORMATO: Retorne EXCLUSIVAMENTE JSON válido. Sem markdown, sem texto antes/depois.
MENTALIDADE: ...
```

| Campo | O que faz |
|---|---|
| `name` | Identificador usado em `Agent(subagent_type="agent-spec-qa-validator")` |
| `description` | Quando usar o agente (o Claude lê isso) |
| `model` | `haiku` / `sonnet` / `opus`, ou seja, o modelo que esse subagente usa |
| `tools` | (opcional) restringe as ferramentas do agente |
| `color` | Cor no terminal (cosmético) |

### 5.2 Os 3 agentes do AgentSpec

| Agente | Papel | Saída |
|---|---|---|
| `agent-spec-qa-validator` | **Gate 1**: valida o código contra os critérios de aceitação e **roda os testes** | JSON com veredito `APROVADO` / `APROVADO_COM_OBSERVACOES` / `REJEITADO` |
| `agent-spec-staff-architecture-review` | **Gate 2**: faz `git diff` e revisa a arquitetura e os padrões | JSON com status `APROVADO` / `PARCIAL` / `REJEITADO` e problemas por severidade |
| `agent-spec-qa-test-generator` | Gera testes | Arquivos de teste |

### 5.3 Por que subagente e não "o mesmo Claude"?

1. **Contexto limpo**: o revisor não "viu" o executor escrevendo o código, então revisa sem viés.
2. **Contexto do orquestrador não explode**: o subagente lê 50 arquivos e devolve um JSON de 30 linhas.
3. **Modelo por papel**: o executor pode rodar com `sonnet` e o revisor de uma área crítica com `opus`.
4. **Saída em JSON**: o orquestrador consegue tomar decisões de forma **determinística** (`if veredito == REJEITADO → retry`).

### 5.4 E o executor?

O executor (quem escreve o código) **não vem no AgentSpec**. Na FASE 0 do `run-tasks`, a skill pergunta via `AskUserQuestion` qual agente da sua stack usar (ex.: `flutter-dev-agent`). Também existe a opção **"Default"**, em que o `Agent()` é chamado **sem** `subagent_type` e o Claude Code usa o agente genérico.

---

## 6. Peça 4 — Arquivos de estado (a memória entre comandos)

### 6.1 O problema

Cada comando `/` roda de forma independente. O `/generate-tasks` **não lembra** o que o `/generate-scope` fez. Às vezes você roda cada um em uma sessão diferente, ou até em outro dia.

### 6.2 A solução: tudo vai para o disco

```
docs/specs/features/login/v1/
├── intent.md              ← saída de /minispec-generate-intent
├── scope.md               ← saída de /minispec-generate-scope   (lê intent.md)
├── task_plan.md           ← saída de /minispec-generate-tasks   (lê scope.md)
├── tasks/
│   ├── T1.md
│   └── T2.md
└── _run/
    ├── minispec_state.yaml
    ├── run-report.md
    ├── qa_context.md
    └── tmp/T2.md          ← só existe se T2 precisou de retry
```

### 6.3 O arquivo de estado (`_run/minispec_state.yaml`)

```yaml
current_step: scope
variant: mobile
steps:
  intent:
    status: completed
  tech_alignment:
    status: skipped
  scope:
    status: completed
    variant: mobile
    summary: "3 telas novas, 2 endpoints consumidos"
  tasks:
    status: pending
```

As regras de quem escreve o quê:

- **Quem cria** o state é sempre a **primeira** skill (`generate-intent`). As outras **só atualizam** os campos delas.
- **Quando atualiza**: **só depois** da sua aprovação. Se a skill atualizasse antes e você reprovasse, o estado "mentiria".
- **Status das tasks**: fica no `task_plan.md` (`Pendente` / `Em Progresso` / `Concluído` / `Bloqueado`). É isso que permite **retomar** uma execução interrompida.

---

## 7. O pipeline completo, passo a passo

O AgentSpec tem **3 frameworks**, que são o mesmo motor em tamanhos diferentes:

| Framework | Etapas | Quando usar |
|---|---|---|
| **SDD** | PRD → Tech Spec → Task Plan → Run | Feature grande, com produto envolvido |
| **miniSpec** | Intent → Scope → Tasks → Run | Feature média (a mais usada) |
| **TaskCard** | TaskCard → Run | Tarefa pequena e isolada |

Fluxo do miniSpec:

```
 VOCÊ                         SKILL                          DISCO
  │
  ├─ /minispec-generate-intent "login com Google"
  │        └─ pergunta, gera ───────────────────────────→ intent.md + state.yaml
  │  ← "Aprova?"  → sim
  │
  ├─ /minispec-generate-scope .../intent.md
  │        ├─ FASE 0.0 pergunta: web | mobile | backend?
  │        ├─ FASE 0   lê ADRs, glossário, código
  │        ├─ FASE 1   monta o SCOPE (o COMO)
  │        └─ FASE 3   salva ─────────────────────────────→ scope.md
  │  ← "Aprova?"  → sim
  │        └─ FASE 5   atualiza ──────────────────────────→ state.yaml
  │
  ├─ (opcional) /challenge-spec .../scope.md  → stress-test do scope
  │
  ├─ /minispec-generate-tasks .../scope.md
  │        └─ decompõe ───────────────────────────────────→ task_plan.md + tasks/T*.md
  │
  └─ /minispec-run-tasks .../task_plan.md
           └─ loop por task (ver seção 8) ─────────────────→ código + run-report.md
```

> **Regra de ouro:** nenhuma skill inicia a próxima etapa sozinha (guardrail nº 10: "NUNCA inicie automaticamente a próxima etapa"). **Você** é o "botão" entre as etapas.

Skills auxiliares que se encaixam no fluxo:

- `/agent-spec-pre-refinement` e `/agent-spec-generate-tech-alignment`: preparação antes da spec.
- `/agent-spec-generate-design` e `/agent-spec-design-system-bootstrap`: UI.
- `/agent-spec-adr-*`: registro de decisões de arquitetura.
- `/agent-spec-debt-resolution`: tratamento das observações que os gates deixaram como débito.
- `/agent-spec-generate-claude-md`, `/agent-spec-rule-create`, `/agent-spec-curate-project-rules`, `/agent-spec-mine-rule-candidates`: manutenção do contexto do projeto.

---

## 8. O orquestrador `*-run-tasks` em detalhe

Esta é a parte mais sofisticada. A skill vira um "gerente" que **não escreve código**: ela só delega e decide.

### 8.1 Fluxo por task

```
FASE 0  Inicialização
        ├─ pergunta qual agente executor usar
        ├─ limpa a memória temporária com mais de 24h
        ├─ garante que _run/tmp/ está no .gitignore
        └─ detecta execução interrompida → pergunta: retomar | refazer | manual

FASE 1  Lê task_plan.md UMA vez → monta o grafo de dependências

FASE 2  Para cada fase do grafo:
        ├─ tasks sem dependência entre si → executores em PARALELO
        │   (vários Agent() em uma única mensagem)
        ├─ 2.1 grava base_sha (commit de partida)
        ├─ 2.3 Agent(executor, prompt = conteúdo de T{N}.md)
        └─ 2.4 guarda um resumo do que foi feito (em memória)

FASE 3  Gate 1 — Agent(agent-spec-qa-validator)
        ├─ roda os testes
        └─ JSON → APROVADO? segue : loop de correção

FASE 4  Gate 2 — Agent(agent-spec-staff-architecture-review)
        ├─ git diff base_sha -- <arquivos>
        └─ JSON → APROVADO? segue : loop de correção

FASE 5  Fecha a task
        ├─ git add (stage real)
        ├─ marca "Concluído" no task_plan.md
        ├─ apaga _run/tmp/T{N}.md
        └─ regenera _run/run-report.md
```

### 8.2 O loop de correção

```
reprovou
  └─ grava _run/tmp/T{N}.md com os problemas apontados  ← "memória lazy"
  └─ chama o executor de novo com "corrija ISTO"
  └─ revalida (pode pular o QA se a correção foi só de estilo)
  └─ tentativa 3 falhou? → marca "Bloqueado" e ESCALA para você
```

As 3 tentativas são um limite **compartilhado** entre QA e Tech Review.

### 8.3 Política "débito controlado"

| Severidade | Ação |
|---|---|
| CRÍTICO / ALTO / MÉDIO | Bloqueia a task e entra em retry |
| BAIXO | Vira "observação" no relatório e a task passa |

As observações viram débito, que depois você resolve com `/agent-spec-debt-resolution`.

### 8.4 Escolha de modelo por risco ("critical paths")

Configurado em `references/config.md` e em `agent-spec-workflow-rules.md`:

```
[T5] gates: [qa]               (crud_handler, sem critical_paths)  model: sonnet
[T6] gates: [qa, tech_review]  (declarado no frontmatter da task)  model: sonnet
[T1] gates: [qa, tech_review]  (refactor_cross_module)             model: opus
```

- **sonnet** é o padrão (CRUD, telas, configs, testes).
- **opus** entra quando a task mexe em auth, segurança, criptografia ou migrations, ou toca 3 ou mais módulos.
- **haiku** só para tarefas triviais, e **nunca** para o executor ou para os gates.

### 8.5 Arquivos de `references/` do orquestrador

| Arquivo | Lido quando |
|---|---|
| `config.md` | Antes da FASE 0: defaults, modelos e critical paths |
| `executor-discipline.md` | Antes de delegar ao executor |
| `qa-validator-prompt.md` | Antes da FASE 3: o prompt exato do Gate 1 |
| `staff-review-prompt.md` | Antes da FASE 4: o prompt exato do Gate 2 |
| `guardrails.md` | Regras invioláveis |

---

## 9. Padrões de prompt que fazem tudo funcionar

São estes padrões que valem copiar para o seu workflow:

1. **PERSONA no topo.** "Você é um Arquiteto Sênior... Estilo: técnico, objetivo, sem invenção."
2. **FASES numeradas.** O modelo segue a ordem e você consegue dizer "volte para a FASE 1".
3. **"Salvar ANTES de apresentar".** O arquivo físico existe mesmo se a sessão cair.
4. **"Atualizar o estado DEPOIS da aprovação".** O estado nunca mente.
5. **"Sem invenção: pergunte com `AskUserQuestion`".** É o que evita alucinação de requisitos.
6. **Guardrails Invioláveis.** Uma lista numerada de "NUNCA" e "SEMPRE".
7. **Checklist Final.** O modelo se autoavalia antes de entregar.
8. **Exemplo de output.** Mostrar o formato esperado vale mais que descrevê-lo.
9. **Paths por variável, não fixos.** Centralizados nas rules.
10. **Progressive disclosure.** Textos longos ficam em `references/` e são lidos só no momento certo.
11. **Gates que devolvem JSON.** Permitem decisões automáticas.
12. **Comentários `<!-- LLM-ONLY: ... -->` nos templates.** São instruções para o modelo dentro do template, que ele **remove** do arquivo final.
13. **Explicar o "porquê".** Várias regras vêm com um "> **Por que aqui**: ...". Isso faz o modelo respeitar a regra em casos que ela não previa.

---

## 10. O que fica "escondido"

| Item | Por que você não vê |
|---|---|
| `.claude/` | Pastas que começam com `.` ficam ocultas no `ls` (use `ls -la`) |
| `disable-model-invocation: true` | O Claude nunca sugere essas skills sozinho. Você precisa digitar o comando |
| Rules condicionais | Só entram no contexto quando o `paths:` casa, então "não aparecem" o tempo todo |
| `references/` | Só são lidos quando a skill manda |
| `_run/tmp/` | Memória temporária criada e apagada automaticamente |
| Dependência do Node | `reindex.cjs` precisa de `node` instalado |
| Executor | Não vem no pacote. Você fornece o seu agente ou usa o Default |
| `__MACOSX/` e `.DS_Store` | Lixo do zip feito no macOS. **Não copie** para o projeto |

> **Não existem arquivos de "commands".** No Claude Code atual, uma skill com `user-invocable: true` **é** o comando. A pasta `.claude/commands/` é o formato antigo, que ainda funciona para comandos simples de um arquivo só.

---

## 11. Criando o seu workflow customizado

### 11.1 Decida o tamanho

Não comece copiando os 36 skills. Comece com o **mínimo que fecha o ciclo**:

```
/meu-spec   → gera a especificação (com aprovação)
/meu-run    → executa as tasks com 1 gate de revisão
```

Depois de usar algumas vezes, acrescente etapas **quando sentir falta delas**.

### 11.2 Passo a passo

1. **Defina a estrutura de pastas** dos artefatos (ex.: `docs/features/{feature}/`).
2. **Crie a rule** com os paths e as convenções.
3. **Crie o template** do documento (`assets/spec-template.md`).
4. **Crie a skill geradora** com persona, fases, salvar, aprovação, guardrails e checklist.
5. **Crie o agente executor** da sua stack.
6. **Crie o agente revisor**, que devolve JSON.
7. **Crie a skill orquestradora** com o loop executor → revisor → retry.
8. **Teste numa feature pequena** e ajuste os prompts onde o modelo errou.

### 11.3 Instalação: projeto ou global?

| Local | Vale para |
|---|---|
| `<projeto>/.claude/` | Só aquele projeto (versionado no git e compartilhável com o time) |
| `~/.claude/` | Todos os seus projetos |

> Sugestão: rules com paths do projeto ficam em `<projeto>/.claude/`. Agentes genéricos (como o revisor) podem ficar em `~/.claude/agents/`.

---

## 12. Exemplo completo: workflow mínimo para Flutter MVVM + Provider

Estrutura:

```
.claude/
├── rules/
│   └── meu-flow.md
├── skills/
│   ├── meu-spec/
│   │   ├── SKILL.md
│   │   └── assets/spec-template.md
│   └── meu-run/
│       └── SKILL.md
└── agents/
    ├── flutter-dev.md
    └── revisor-flutter.md
```

### 12.1 `.claude/rules/meu-flow.md`

```markdown
---
description: Paths e convenções do meu workflow de features Flutter.
paths:
  - ".claude/skills/meu-*/**"
  - "docs/features/**"
---

# Meu Flow — Paths

- **spec.path**: `docs/features/{feature}/spec.md`
- **tasks.path**: `docs/features/{feature}/tasks.md`
- **report.path**: `docs/features/{feature}/report.md`
- **tmp.dir**: `docs/features/{feature}/.tmp/` (adicionar ao .gitignore)

## Convenções
- `{feature}` em kebab-case (ex.: `login-google`).
- Status de task: `Pendente` | `Em Progresso` | `Concluído` | `Bloqueado`.
- Todo artefato em pt-BR com acentuação correta.
- Arquitetura: View → ViewModel → Repository → DataSource (ver CLAUDE.md).
```

### 12.2 `.claude/skills/meu-spec/assets/spec-template.md`

```markdown
# Spec — {Nome da Feature}

## 1. Objetivo
<!-- LLM-ONLY: 2-3 frases. O QUE e POR QUE. -->

## 2. Dentro do escopo
- ...

## 3. Fora do escopo
- ...

## 4. Arquivos envolvidos
| Ação | Arquivo | Camada |
|---|---|---|
| criar | lib/presentation/pages/login_page.dart | View |
| criar | lib/presentation/viewmodels/login_viewmodel.dart | ViewModel |

## 5. Critérios de aceite
- [ ] ...

## 6. Tasks
| ID | Descrição | Depende de | Status |
|---|---|---|---|
| T1 | ... | — | Pendente |
```

### 12.3 `.claude/skills/meu-spec/SKILL.md`

```markdown
---
name: meu-spec
description: Gera a spec de uma feature Flutter (MVVM + Provider) a partir de uma descrição, com tasks. Use via /meu-spec.
disable-model-invocation: true
argument-hint: <nome-da-feature> <descrição curta>
---

# Skill: meu-spec

PERSONA: Você é um Tech Lead Flutter sênior. Técnico, objetivo, sem invenção.

## FASE 0 — Pesquisa
1. Leia o CLAUDE.md e a rule `meu-flow`.
2. Explore `lib/` para entender o que já existe relacionado à feature.
3. Se faltar informação, PERGUNTE com AskUserQuestion. Nunca suponha.

## FASE 1 — Montar a spec
1. Use o template `assets/spec-template.md`.
2. Liste TODOS os arquivos envolvidos, com ação e camada.
3. Quebre em tasks pequenas (1 task = 1 camada ou 1 tela), com dependências.

## FASE 2 — Salvar (ANTES de apresentar)
Salve em `spec.path`. Remova os comentários `<!-- LLM-ONLY -->`.

## FASE 3 — Apresentar
Mostre um resumo e pergunte: "Aprova a spec?". Se não aprovar, ajuste e salve de novo.

## Guardrails
1. NUNCA invente requisito que o usuário não pediu.
2. NUNCA escreva código nesta skill.
3. NUNCA inicie o /meu-run automaticamente.
4. SEMPRE respeite View → ViewModel → Repository → DataSource.

## Checklist Final
- [ ] Todas as seções do template preenchidas (ou N/A com justificativa)
- [ ] Arquivos listados com ação
- [ ] Tasks com dependências e Status "Pendente"
- [ ] Arquivo salvo no path correto
```

### 12.4 `.claude/agents/flutter-dev.md`

```markdown
---
name: flutter-dev
description: Implementa uma task Flutter seguindo MVVM + Provider do projeto. Use passando o texto da task e os arquivos envolvidos.
model: sonnet
---

PERSONA: Desenvolvedor Flutter sênior.

REGRAS:
- Siga o CLAUDE.md do projeto à risca.
- Implemente SOMENTE o que a task pede. Não refatore código não relacionado.
- ViewModel estende ChangeNotifier e recebe dependências pelo construtor.
- Escreva/atualize os testes da camada alterada.
- Rode `flutter analyze` e `flutter test` nos arquivos tocados antes de terminar.

SAÍDA: um resumo curto com os arquivos criados/modificados e o resultado dos comandos.
```

### 12.5 `.claude/agents/revisor-flutter.md`

```markdown
---
name: revisor-flutter
description: Revisa o diff de uma task Flutter contra a spec e a arquitetura MVVM + Provider. Retorna SOMENTE JSON.
model: sonnet
---

PERSONA: Staff Engineer Flutter. Rigoroso, honesto.

PASSOS:
1. Rode `git diff <base_sha> -- <arquivos>` (informados no prompt).
2. Rode `flutter analyze` e `flutter test`.
3. Compare com os critérios de aceite da task.

FORMATO — retorne EXCLUSIVAMENTE este JSON, sem texto antes ou depois:
{
  "veredito": "APROVADO | REJEITADO",
  "testes": "passou | falhou",
  "problemas": [
    { "severidade": "ALTO | MEDIO | BAIXO", "arquivo": "...", "descricao": "...", "correcao": "..." }
  ]
}

Regra: qualquer ALTO ou MEDIO → REJEITADO. Só BAIXO → APROVADO.
```

### 12.6 `.claude/skills/meu-run/SKILL.md`

```markdown
---
name: meu-run
description: Executa as tasks de uma spec com executor + revisor e retry. Use via /meu-run.
disable-model-invocation: true
argument-hint: <caminho do spec.md>
---

# Skill: meu-run

PERSONA: Orquestrador. Você NÃO escreve código: delega e decide.

## FASE 0 — Inicialização
1. Leia a spec UMA vez.
2. Se alguma task estiver "Em Progresso", pergunte: retomar | refazer | pular.
3. Garanta que `tmp.dir` está no .gitignore.

## FASE 1 — Para cada task "Pendente" (respeitando dependências)
1. Marque "Em Progresso" na spec.
2. Grave `base_sha` = saída de `git rev-parse HEAD`.
3. Agent(subagent_type="flutter-dev", prompt = texto da task + arquivos envolvidos).
4. Agent(subagent_type="revisor-flutter", prompt = base_sha + arquivos + critérios de aceite).
5. Interprete o JSON:
   - APROVADO → `git add` dos arquivos, marque "Concluído", anote os BAIXO no report.
   - REJEITADO → grave os problemas em `tmp.dir/T{N}.md`, chame o flutter-dev de novo
     com "corrija estes problemas: ...", revise de novo.
6. Depois de 3 tentativas reprovadas → marque "Bloqueado", avise o usuário e siga para a próxima task independente.

## FASE 2 — Final
Gere `report.md`: tasks concluídas, bloqueadas e observações (débito).

## Guardrails
1. NUNCA edite código diretamente: sempre via Agent(flutter-dev).
2. NUNCA marque "Concluído" sem APROVADO do revisor.
3. NUNCA faça commit: só `git add`. O commit é decisão do usuário.
```

### 12.7 Usando

```
/meu-spec login-google "Login com conta Google na tela inicial"
   → revisa e aprova docs/features/login-google/spec.md

/meu-run docs/features/login-google/spec.md
   → acompanha; no fim, lê report.md e faz o commit
```

---

## 13. Checklist e erros comuns

### Checklist ao criar uma skill
- [ ] Frontmatter com `name`, `description` e `disable-model-invocation` (se for etapa do pipeline)
- [ ] PERSONA definida
- [ ] Fases numeradas
- [ ] Salva o arquivo **antes** de apresentar
- [ ] Atualiza o estado **depois** da aprovação
- [ ] Usa `AskUserQuestion` em vez de inventar
- [ ] Guardrails com NUNCA/SEMPRE
- [ ] Checklist final
- [ ] Paths vindos da rule, não fixos

### Erros comuns

| Sintoma | Causa provável |
|---|---|
| Comando `/` não aparece | Pasta errada (precisa ser `.claude/skills/<nome>/SKILL.md`) ou sessão não reiniciada |
| O Claude roda a etapa sem você pedir | Faltou `disable-model-invocation: true` |
| A skill salva no lugar errado | A rule não carregou porque o `paths:` não casa com a pasta da skill |
| O subagente "não existe" | O `name` do agente não bate com o `subagent_type` usado |
| O orquestrador não consegue decidir | O revisor devolveu texto em vez de JSON. Reforce "EXCLUSIVAMENTE JSON" |
| O contexto estoura no run | O orquestrador está lendo arquivos demais. Delegue a leitura aos subagentes |
| O modelo inventa requisitos | Faltou o guardrail "sem invenção, pergunte" |
| A próxima etapa começa sozinha | Faltou o guardrail "NUNCA inicie a próxima etapa" |

---

> **Dica final:** a melhor forma de aprender é abrir um `SKILL.md` do AgentSpec lado a lado com este guia. Comece por `skills/agent-spec-minispec-generate-scope/SKILL.md` (geradora) e depois `skills/agent-spec-minispec-run-tasks/SKILL.md` (orquestradora).
