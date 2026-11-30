# Spec — Login com e-mail e senha

> Feature: `exemplo-login` · Criada em: 2026-11-29 · Status da spec: Aprovada
>
> ⚠️ **Arquivo de ESTUDO:** é um exemplo do que o `/meu-spec` gera, e o estado das tasks mostra como ele fica no meio de um `/meu-run`.

## 1. Objetivo
Permitir que o usuário entre no app com e-mail e senha, para acessar a área logada. Hoje o app não tem autenticação.

## 2. Dentro do escopo
- Tela de login com campos de e-mail e senha e botão "Entrar".
- Validação de formato de e-mail e senha não vazia.
- Chamada `POST /auth/login` e armazenamento do token.
- Mensagem de erro para credenciais inválidas.

## 3. Fora do escopo
- Cadastro de usuário.
- "Esqueci minha senha".
- Login social (Google, Apple).

## 4. Arquivos envolvidos
| Ação | Arquivo | Camada |
|---|---|---|
| criar | lib/data/datasources/auth_remote_datasource.dart | DataSource |
| criar | lib/data/repositories/auth_repository_impl.dart | Repository |
| criar | lib/domain/repositories/auth_repository.dart | Domain |
| criar | lib/presentation/viewmodels/login_viewmodel.dart | ViewModel |
| criar | lib/presentation/pages/login_page.dart | View |
| modificar | lib/main.dart | Injeção de dependência (Provider) |
| criar | test/presentation/viewmodels/login_viewmodel_test.dart | Teste |

## 5. Critérios de aceite
- [ ] E-mail inválido mostra erro sem chamar a API.
- [ ] Credenciais válidas salvam o token e navegam para a Home.
- [ ] Credenciais inválidas (401) mostram "E-mail ou senha incorretos".
- [ ] O botão fica desabilitado e mostra um loading durante a requisição.

## 6. Tasks
| ID | Descrição | Arquivos | Depende de | Status |
|---|---|---|---|---|
| T1 | DataSource + Repository de auth | auth_remote_datasource, auth_repository(_impl) | — | Concluído |
| T2 | LoginViewModel + testes | login_viewmodel, login_viewmodel_test | T1 | Em Progresso |
| T3 | LoginPage + registro no Provider | login_page, main.dart | T2 | Pendente |

### T1 — DataSource e Repository de autenticação
**Objetivo:** criar `AuthRemoteDataSource.login(email, senha)` e o `AuthRepository`, que retorna sucesso (token) ou falha tipada.
**Critérios de aceite da task:**
- [ ] 401 vira `InvalidCredentialsFailure`.
- [ ] Erro de rede vira `NetworkFailure`.

### T2 — LoginViewModel
**Objetivo:** ViewModel com estados `idle | loading | success | error`, validação de e-mail e chamada ao repositório.
**Critérios de aceite da task:**
- [ ] Recebe `AuthRepository` pelo construtor.
- [ ] E-mail inválido → estado `error` sem chamar o repositório.
- [ ] Testes cobrindo os 4 estados.

### T3 — LoginPage
**Objetivo:** tela que consome o `LoginViewModel` via Provider e navega para a Home em caso de sucesso.
**Critérios de aceite da task:**
- [ ] Usa `Selector` para o estado do botão.
- [ ] Nenhuma regra de negócio no Widget.
