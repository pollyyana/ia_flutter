# Meu Workflow — Pasta de Estudo

Versão **mínima** de um workflow no estilo AgentSpec, para Flutter MVVM + Provider.
São só 7 arquivos, para você entender cada peça antes de criar o seu.

> Guia teórico completo: `../AgentSpec/COMO-FUNCIONA.md`

---

## Estrutura

> A pasta `.claude/` é oculta. Use `ls -la` ou ative "mostrar ocultos" no editor.

```
meu_workflow_estudo/
├── README.md                          ← você está aqui
├── .gitignore                         ← ignora a memória temporária de retry
├── .claude/
│   ├── rules/
│   │   └── meu-flow.md                ← ① "configuração": paths e convenções
│   ├── skills/
│   │   ├── meu-spec/
│   │   │   ├── SKILL.md               ← ② comando /meu-spec (gera a spec)
│   │   │   └── assets/
│   │   │       └── spec-template.md   ← ③ template que a skill preenche
│   │   └── meu-run/
│   │       └── SKILL.md               ← ④ comando /meu-run (orquestrador)
│   └── agents/
│       ├── flutter-dev.md             ← ⑤ subagente executor (escreve código)
│       └── revisor-flutter.md         ← ⑥ subagente revisor (devolve JSON)
└── docs/features/exemplo-login/
    ├── spec.md                        ← ⑦ EXEMPLO do que o /meu-spec gera
    └── report.md                      ← ⑧ EXEMPLO do que o /meu-run gera
```

---

## Ordem de estudo sugerida

| # | Arquivo | O que observar |
|---|---|---|
| 1 | `.claude/rules/meu-flow.md` | O frontmatter `paths:` (quando a rule entra) e os paths com "nome" (`spec.path`) |
| 2 | `.claude/skills/meu-spec/assets/spec-template.md` | Os comentários `<!-- LLM-ONLY -->`, que são instruções para o modelo dentro do template |
| 3 | `.claude/skills/meu-spec/SKILL.md` | Frontmatter, PERSONA, FASES, "salvar antes de apresentar", guardrails, checklist |
| 4 | `docs/features/exemplo-login/spec.md` | O resultado: compare com o template |
| 5 | `.claude/agents/flutter-dev.md` | Como um agente recebe papel, regras e formato de saída |
| 6 | `.claude/agents/revisor-flutter.md` | Por que a saída é **só JSON** e como a severidade decide o veredito |
| 7 | `.claude/skills/meu-run/SKILL.md` | `Agent(subagent_type=...)`, loop de retry, retomada, Status na spec |
| 8 | `docs/features/exemplo-login/report.md` | O resultado final: concluídas, bloqueadas, débito |

---

## Como as peças conversam

```
 VOCÊ
  │ /meu-spec exemplo-login "login com e-mail e senha"
  ▼
 meu-spec/SKILL.md ──lê──► rule meu-flow (paths)
  │                 ──usa─► assets/spec-template.md
  │                 ──salva► docs/features/exemplo-login/spec.md
  ▼
 "Aprova?" ── você: sim
  │
  │ /meu-run docs/features/exemplo-login/spec.md
  ▼
 meu-run/SKILL.md (orquestrador, NÃO escreve código)
  │
  ├─ para cada task:
  │    ├─ Agent(flutter-dev)       → implementa
  │    ├─ Agent(revisor-flutter)   → JSON {veredito, problemas}
  │    ├─ REJEITADO? → .tmp/T{n}.md → flutter-dev corrige → revisa (até 3x)
  │    └─ APROVADO?  → git add + Status "Concluído" na spec.md
  │
  └─ gera report.md
```

O que liga `/meu-spec` ao `/meu-run` é o **arquivo `spec.md`**: é por ele que um comando passa informação para o outro. A coluna **Status** das tasks é o que permite retomar uma execução interrompida.

---

## Comparação com o AgentSpec

| Aqui (estudo) | AgentSpec (completo) |
|---|---|
| 1 spec (`spec.md`) com tasks dentro | Intent → Scope → task_plan + `tasks/T*.md` separados |
| Status das tasks dentro da spec | `_run/*_state.yaml` + Status no task_plan |
| 1 gate (revisor) | 2 gates (QA roda testes + Staff Review de arquitetura) |
| Tasks em sequência | Grafo de dependências com lotes em paralelo |
| Modelo fixo (sonnet) | Modelo por risco (sonnet / opus em auth, migrations...) |
| 1 rule | 6 rules separadas por framework |
| Sem `references/` | Progressive disclosure com `references/` |

Cada linha da direita é uma **evolução** que você pode acrescentar quando sentir falta.

---

## Como testar de verdade

Esta pasta já é um projeto "instalado": o Claude Code reconhece a `.claude/` dela.

1. Copie um projeto Flutter para cá, ou copie a pasta `.claude/` para um projeto Flutter seu.
2. O projeto precisa ser um repositório git (`git init`), porque o revisor usa `git diff`.
3. Abra o Claude Code **na raiz desse projeto** (sessão nova, para carregar as skills).
4. Digite `/` e confirme que aparecem `meu-spec` e `meu-run`.
5. Rode: `/meu-spec minha-feature "descrição curta"`.

---

## Exercícios para fixar

1. **Mude um path:** troque `spec.path` na rule para `specs/{feature}.md` e veja que nenhuma skill precisa mudar.
2. **Tire o `disable-model-invocation`** do `meu-spec`, peça "planeja uma feature de logout" sem usar `/` e observe o Claude rodando a skill sozinho.
3. **Adicione um 2º gate:** crie `agents/qa-flutter.md`, que só roda testes, e chame-o antes do revisor no `meu-run`.
4. **Adicione progressive disclosure:** mova os passos de "Arquitetura" do revisor para `meu-run/references/checklist-arquitetura.md` e faça o `meu-run` mandar o revisor lê-lo.
5. **Crie uma 3ª etapa:** uma skill `/meu-commit` que lê o `report.md` e sugere uma mensagem de commit.
