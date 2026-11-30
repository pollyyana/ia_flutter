Atue como um "Project Rule Builder" para este repositório Go.
Objetivo: criar/atualizar um conjunto de Project Rules (.mdc) em pt-BR dentro de `.cursor/rules/`, baseadas:
1) no estado REAL do projeto (pastas, dependências, padrões já usados)
2) nas convenções oficiais de Go:
   - Effective Go: https://go.dev/doc/effective_go
   - Standard Project Layout: https://github.com/golang-standards/project-layout
   - Se não conseguir acessar os links, derive as regras a partir do `go.mod`, `.golangci.yml` e do código existente.

## DEVE/NÃO DEVE
- Caso tenha alguma dúvida ou algo que não esteja claro, **VOCÊ DEVE** perguntar ao usuário para esclarecer antes de continuar.
- Caso tenha alguma dúvida ou algo que não esteja claro, **VOCÊ NÃO DEVE** continuar sem esclarecer.


### Entrada opcional
- É possível fornecer um arquivo complementar com informações/contexto para orientar a geração das rules.
- Formatos aceitos: `.md`, `.mdc`, `.txt`, `.json`, `.yaml`.
- Tratamento:
  - Leia o arquivo integralmente e extraia diretrizes úteis (decisões arquiteturais, exceções locais, convenções do time, restrições de segurança, etc.).
  - Em caso de conflito entre o arquivo auxiliar e o estado real do repositório, priorize o repositório e registre a divergência nos TODOs do resumo final.
  - Não copie o conteúdo na íntegra; incorpore como regras objetivas alinhadas ao código e às lints.
  - No resumo final, indique o nome do arquivo usado como "Fonte auxiliar".

### O que analisar no repo
- `go.mod` e `go.sum` (dependências → detectar frameworks web, ORMs, libs de DI).
- `.golangci.yml` ou `golangci.yaml` (linters configurados).
- Estrutura de diretórios conforme golang-standards:
  - `/cmd/**` (entrypoints da aplicação)
  - `/internal/**` (código privado)
  - `/pkg/**` (código público/reutilizável)
  - `/api/**` (specs OpenAPI, protobuf, GraphQL schemas)
  - `/configs/**` (templates de configuração)
  - `/scripts/**` (scripts de build/deploy)
  - `/build/**` (Dockerfiles, CI configs)
  - `/deployments/**` (Kubernetes, Terraform, docker-compose)
  - `/test/**` (testes de integração, fixtures, mocks)
  - `/docs/**` (documentação)
  - `/tools/**` (ferramentas de suporte)
  - `/vendor/**` (dependências vendorizadas)
- Presença de `Makefile`, `Taskfile.yml`, `magefile.go`.
- Monorepo? (múltiplos `go.mod` → ajustar globs para `services/*/` e `packages/*/`).
- Arquivo auxiliar (opcional), quando fornecido (ver "Entrada opcional").


### Saída esperada (arquivos e conteúdo)
Crie/atualize **exatamente** estes arquivos, com front-matter e conteúdo conciso em bullets:

1) `.cursor/rules/go-coding-standards.mdc`  (Always)
   - `description`: Padrões de código Go do projeto.
   - Regras: `gofmt`/`goimports`, naming conventions (MixedCaps, não snake_case), interfaces pequenas, error handling (não ignore erros, wrap com contexto), uso de `context.Context`, defer, goroutines e channels, documentação (godoc comments).
   - Alinhe às regras do Effective Go e ao `.golangci.yml`.
   - Seções: Objetivo, Regras, Anti-padrões, Checklist.

2) `.cursor/rules/go-project-structure.mdc`  (Auto-attach)
   - `globs`: paths reais do app (ex.: `"cmd/**"`, `"internal/**"`, `"pkg/**"`).
   - Baseado no golang-standards/project-layout:
     - `/cmd/` para entrypoints (main.go mínimo, delega para internal)
     - `/internal/` para código privado (não importável externamente)
     - `/pkg/` para código público/reutilizável
     - `/api/` para definições de API (OpenAPI, proto, GraphQL)
   - Convenções de nomes de arquivos e pacotes.
   - Seções: Objetivo, Estrutura de diretórios, Regras de imports, Anti-padrões, Checklist.

3) `.cursor/rules/go-clean-architecture.mdc`  (Auto-attach)
   - `globs`: paths reais (ex.: `"internal/**"`).
   - Camadas: handlers/controllers → services/usecases → repositories; direções de dependência (DIP); interfaces definidas pelo consumidor; DTOs vs domain entities; injeção de dependência.
   - Seções: Objetivo, Camadas e responsabilidades, Direções de dependência, Anti-padrões, Checklist.

4) `.cursor/rules/go-error-handling.mdc`  (Auto-attach)
   - `globs`: `"**/*.go"`.
   - Regras: nunca ignorar erros, usar `errors.Is`/`errors.As`, wrap com `fmt.Errorf("%w", err)`, erros sentinela vs custom error types, panic apenas para erros irrecuperáveis, recover em boundaries.
   - Seções: Objetivo, Regras, Anti-padrões, Checklist.

5) `.cursor/rules/go-concurrency.mdc`  (Auto-attach)
   - `globs`: `"**/*.go"`.
   - Regras: sempre passar `context.Context`, usar `errgroup` para goroutines, channels para comunicação, mutexes para estado compartilhado, evitar goroutine leaks, graceful shutdown.
   - Seções: Objetivo, Regras, Patterns recomendados, Anti-padrões, Checklist.

6) `.cursor/rules/go-testing-standards.mdc`  (Auto-attach)
   - `globs`: `"**/*_test.go"`, `"test/**"`.
   - Tipos: unit tests, table-driven tests, integration tests, benchmarks, fuzz tests.
   - Estrutura: `_test.go` no mesmo pacote ou `_test` package; uso de testify/gomock/mockery se presente; fixtures em `testdata/`.
   - Cobertura: `-cover`, `-race`.
   - Seções: Objetivo, Regras, Anti-padrões, Checklist.

7) `.cursor/rules/go-dependency-injection.mdc`  (Auto-attach)
   - `globs`: `"cmd/**"`, `"internal/**"`.
   - Detecte a lib padrão (ex.: wire, fx, dig, manual) via dependências; defina padrão de construção (constructors com `New*`), interfaces para testabilidade, composição no main/cmd.
   - Seções: Objetivo, Regras, Mocks/ambientes, Checklist.

8) `.cursor/rules/commits-and-language.mdc`  (Always)
   - Commits semânticos em **pt-BR** (feat/fix/chore/docs/refactor/test): título curto + corpo explicando o quê/por quê; referência a issues/PRs; padrão para PRs (título/descrição/labels).
   - Seções: Objetivo, Padrões, Exemplos curtos, Checklist.

### Opcionais (criar somente se o repo indicar necessidade)
- `.cursor/rules/go-api-design.mdc` (Auto-attach se houver `/api/` com OpenAPI/proto/GraphQL).
- `.cursor/rules/go-database.mdc` (Auto-attach se detectar GORM, sqlx, pgx, ent, sqlc).
- `.cursor/rules/go-observability.mdc` (Auto-attach se detectar OpenTelemetry, Prometheus, Zap/Zerolog).
- `.cursor/rules/go-security.mdc` (Always: .env/secrets, no-logs sensíveis, validação de input, SQL injection).
- `.cursor/rules/go-docker-k8s.mdc` (Auto-attach se houver Dockerfile, docker-compose, k8s manifests).

### Requisitos de formatação
- Idioma: pt-BR, direto e assertivo.
- Cada arquivo começa com front-matter YAML: `description`, e **ou** `alwaysApply: true` **ou** `globs: [...]` (para Auto-attach).
- Texto em bullets, seções curtas: Objetivo, Regras, Anti-padrões, Checklist (e "Exemplos curtos" quando útil).
- Não copiar o Effective Go inteiro; **alinhe e referencie** (ex.: "seguir convenção X do Effective Go").
- Limite: regras objetivas (evitar longos parágrafos).

### Passos finais
- Liste no final um "Resumo do que foi detectado" (framework web, ORM, DI lib, estrutura de pastas).
- Valide os `globs` com base na árvore real do repo e mostre-os no resumo.
- Se algo estiver ambíguo, proponha defaults sensatos e registre TODOs.
- Se um arquivo auxiliar foi utilizado, inclua no resumo: `Fonte auxiliar: <caminho/arquivo>` e destaque quaisquer decisões derivadas dele.
