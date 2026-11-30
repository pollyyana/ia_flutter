# Report — exemplo-login

> ⚠️ **Arquivo de ESTUDO:** é um exemplo do que o `/meu-run` gera no final de uma execução.

## 1. Resumo
- ✅ Concluídas: 2 (T1, T2)
- ⛔ Bloqueadas: 1 (T3)

## 2. Tasks concluídas
| Task | Tentativas | Observação |
|---|---|---|
| T1 | 1 | — |
| T2 | 2 | 1ª tentativa reprovada: faltava o teste do estado `loading` (MEDIO) |

## 3. Tasks bloqueadas
### T3 — LoginPage
Reprovada 3 vezes. Problemas pendentes:
- **ALTO** `lib/presentation/pages/login_page.dart:58`: a View chama `AuthRepository` diretamente para checar a sessão.
  Correção sugerida: mover a checagem para `LoginViewModel.checkSession()`.

## 4. Observações (débito)
- **BAIXO** `login_viewmodel.dart:42`: `notifyListeners()` chamado duas vezes seguidas.
