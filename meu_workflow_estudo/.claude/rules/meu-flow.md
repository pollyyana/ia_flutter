---
description: Paths e convenções do meu workflow de features Flutter (MVVM + Provider). Carregada quando as skills meu-* rodam ou quando se trabalha em docs/features/.
paths:
  - ".claude/skills/meu-*/**"
  - "docs/features/**"
---

# Meu Flow — Paths e Convenções

> As skills NUNCA usam caminhos fixos. Elas referenciam os nomes abaixo
> (ex.: "salve em `spec.path`"). Para mudar a estrutura, mude só aqui.
> Substitua `{feature}` antes de ler ou salvar.

## Paths

- **spec.path**: `docs/features/{feature}/spec.md`
- **report.path**: `docs/features/{feature}/report.md`
- **tmp.dir**: `docs/features/{feature}/.tmp/` (memória de retry; precisa estar no .gitignore)
- **tmp.pattern**: `T{n}.md`

## Convenções

- `{feature}` em kebab-case (ex.: `login-google`).
- Status de task: `Pendente` | `Em Progresso` | `Concluído` | `Bloqueado`.
- Todo artefato em pt-BR com acentuação correta. Nomes de código ficam em inglês.
- Arquitetura obrigatória: View → ViewModel → Repository → DataSource.
- Nomenclatura: `LoginPage`, `LoginViewModel`, `AuthRepository`, `AuthRemoteDataSource`.

## Severidades usadas pelo revisor

| Severidade | Efeito |
|---|---|
| ALTO | Bloqueia a task (retry) |
| MEDIO | Bloqueia a task (retry) |
| BAIXO | Não bloqueia; vira observação no report |
