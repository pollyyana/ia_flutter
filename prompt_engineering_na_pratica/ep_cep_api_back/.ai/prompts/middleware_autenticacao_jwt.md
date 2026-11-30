# Especificação: Middleware de Autenticação JWT

## 1. Objetivo
Implementar middleware de autenticação JWT para API Go/Gin com suporte a URLs públicas configuráveis.

---
## 2. Arquitetura

### 2.1 Estrutura de Diretórios
```
internal/
├─ api/
│  ├─ router.go          # Configuração de rotas
│  └─ middleware/        # Middleware de autenticação
├─ config/
│  └─ config.go          # Configuração da aplicação
└─ cmd/
   └─ server/
      └─ main.go
```

## 2.2 Dependências
- `github.com/golang-jwt/jwt/v5` (obrigatório)
- `github.com/gin-gonic/gin`

## 3. Configuração
### 3.1 Variáveis de Ambiente

| Variável         | Obrigatório | Padrão    | Descrição                                      |
| ---------------- | ----------- | --------- | ---------------------------------------------- |
| `JWT_SECRET`     | **SIM**     | -         | Chave de validação JWT (erro fatal se ausente) |
| `AUTH_SKIP_URLS` | NÃO         | `/health` | URLs públicas separadas por vírgula            |


### 3.2 Estrutura AppConfig
Adicionar campos:
- `JWTSecret string`
- `SkipAuthURLs []string`

### 3.3 Processamento de AUTH_SKIP_URLS
- Split por vírgula
- Trim de espaços em cada item
- Default: `["/health"]` se vazio

---

## 4. Middleware

### 4.1 Assinatura
`func AuthMiddleware(secret string, skipURLs []string) gin.HandlerFunc`

### 4.2 Fluxo de Decisão
```
Request → Path em skipURLs?
           ├─ SIM → c.Next()
           └─ NÃO → Validar Authorization Header
                     ├─ Vazio ou sem "Bearer " → 401
                     └─ Presente → Validar Token JWT
                                    ├─ Inválido/Expirado → 401
                                    ├─ Claim 'sub' vazio → 401
                                    └─ Válido → c.Set("USERID", sub) + c.Next()
```
### 4.3 Regras de Implementação

**Validação de Token:**
- Validar assinatura do token usando a secret key
- Extrair claim `sub` (subject) como userID
- Rejeitar tokens inválidos, expirados ou malformados

**Comparação de URLs:**
- Comparação **exata** do path da requisição
- **Case-sensitive**
- Exemplo: `/health` ≠ `/health/`

**Respostas de Erro:**
- Status HTTP: `401 Unauthorized`
- Body JSON: `{"error": "unauthorized"}`
- Nunca revelar o motivo específico da falha

**Extração de Header:**
- Nome do header: `Authorization`
- Formato esperado: `Bearer <token>`
- Remover prefixo "Bearer " antes de validar

**Armazenamento de Contexto:**
- Armazenar userID no contexto da requisição
- Chave: `"USERID"`
- Valor: conteúdo do claim `sub`

---

## 5. Integração no Router

### 5.1 Ordem de Aplicação
1. Aplicar middleware **ANTES** de registrar rotas
2. Usar `r.Use(middleware.AuthMiddleware(...))`

### 5.2 Rota de Teste (opcional)
- Path: `/auth/check`
- Retorno: `{"userID": "<valor>"}`
- Extrair userID com `c.Get("USERID")`

---

## 6. Critérios de Aceitação


| #   | Cenário                | Request                                  | Resposta                       |
| --- | ---------------------- | ---------------------------------------- | ------------------------------ |
| 1   | URL pública            | `GET /health`                            | `200 OK`                       |
| 2   | Protegida sem header   | `GET /auth/check`                        | `401 {"error":"unauthorized"}` |
| 3   | Header sem "Bearer "   | `Authorization: token123`                | `401 {"error":"unauthorized"}` |
| 4   | Token inválido         | `Authorization: Bearer invalid`          | `401 {"error":"unauthorized"}` |
| 5   | Token sem claim 'sub'  | `Authorization: Bearer <no-sub>`         | `401 {"error":"unauthorized"}` |
| 6   | Token válido (sub=123) | `Authorization: Bearer <valid>`          | `200 {"userID":"123"}`         |
| 7   | Startup sem JWT_SECRET | -                                        | Erro fatal                     |
| 8   | Path não exato         | Token em `/health/` com skip=["/health"] | `401`                          |


---

## 7. Validações de Segurança

- ✅ Token nunca logado em plaintext
- ✅ Todos os erros retornam `401` (não `403`, `400`)
- ✅ Mensagens de erro genéricas
- ✅ Comparação de URL exata (sem wildcards)

---


## 8. Deve e Não Deve Fazer
### ✅ DEVE
- Validar que `JWT_SECRET` está definido antes de iniciar a aplicação
- Aplicar middleware globalmente antes de registrar rotas
- Usar comparação exata de paths para skipURLs
- Retornar `401` para TODAS as falhas de autenticação
- Armazenar userID no contexto da requisição para uso posterior
- Validar formato `Bearer <token>` no header Authorization
- Extrair claim `sub` do token JWT como identificador do usuário
- Ao final atualizar o arquivo `README.md` com as informações do projeto e sistema de autenticação.

### ❌ NÃO DEVE
- Logar tokens em plaintext (risco de segurança)
- Retornar status diferentes de `401` para erros de autenticação (`403`, `400`, `500`)
- Revelar detalhes do erro (token expirado, assinatura inválida, etc.)
- Usar comparação de prefixo/sufixo para skipURLs (apenas match exato)
- Permitir requisições sem header quando a URL não está em skipURLs
- Aceitar tokens sem claim `sub`
- Continuar execução após falha de autenticação (deve abortar)
---

## 9. Checklist de Implementação

### Configuração
- [ ] Adicionar `JWTSecret` em `AppConfig`
- [ ] Adicionar `SkipAuthURLs` em `AppConfig`
- [ ] Validar `JWT_SECRET` não-vazio (erro fatal)
- [ ] Processar `AUTH_SKIP_URLS` (split, trim, default)

### Middleware
- [ ] Criar `internal/api/middleware/auth.go`
- [ ] Implementar `AuthMiddleware(secret, skipURLs)`
- [ ] Loop de verificação de skipURLs (comparação exata)
- [ ] Extração e validação de header `Authorization`
- [ ] Validação de prefixo `Bearer `
- [ ] `jwt.ParseWithClaims` com `RegisteredClaims`
- [ ] Verificar `token.Valid` e `claims.Subject`
- [ ] `c.Set("USERID", ...)` + `c.Next()`
- [ ] Todos os erros retornam `401 {"error":"unauthorized"}`

### Integração
- [ ] Importar middleware em `router.go`
- [ ] Aplicar `r.Use(...)` antes das rotas
- [ ] Adicionar rota `/auth/check` (teste)

### Validação
- [ ] `go build ./...` sem erros
- [ ] Todos os 8 cenários passam
- [ ] Startup falha sem `JWT_SECRET`

---

## 10. Definição de Pronto

- ✅ Código compila sem erros
- ✅ Todos os cenários de teste passam
- ✅ Aplicação falha sem `JWT_SECRET`
- ✅ URLs em `SkipAuthURLs` acessíveis publicamente
- ✅ URLs protegidas retornam `401` sem token
- ✅ Token válido injeta `USERID` no contexto
