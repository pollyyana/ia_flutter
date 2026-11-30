**Exemplo:**

Entrada:
> Gere a estrutura inicial de um projeto Go com uma rota `/ping`.

Saída esperada:
```
project/
├── main.go
└── go.mod
```


`main.go`
```go
package main

import (
	"github.com/gin-gonic/gin"
)

func main() {
	r := gin.Default()
	r.GET("/ping", func(c *gin.Context) {
		c.JSON(200, gin.H{"message": "pong"})
	})
	r.Run(":8080")
}
```
---
## Objetivo

Crie um **esqueleto completo** de backend em Go com **Gin-Gonic**, estruturando o projeto para expansão futura.

## Diretrizes Gerais
- Seguir padrões inspirados em `golang-standards/project-layout`.
- Nada de regras de negócio agora; foque apenas no setup.
- Código idiomático, limpo
- Não adicionar comentários curtos que expliquem a função de cada parte.

## Estrutura do Projeto
```
├─ cmd/
│  └─ server/
│     └─ main.go
├─ internal/
│  ├─ api/
│  │  └─ router.go
│  ├─ config/
│  │  └─ config.go
│  ├─ domain/
│  ├─ repository/
│  ├─ service/
│  └─ handler/
├─ pkg/
├─ go.mod
└─ README.md
```

## Requisitos Técnicos
- **Inicializar Modulo**: inicialize o módulo com `go mod init github.com/Academia-das-IAs/ep_cep_api`
- **Dependências**: `github.com/gin-gonic/gin`, `github.com/joho/godotenv`
- **Servidor**: porta `8080`, log de *startup* e `GET /health` retornando `{ "status": "ok" }`
- **Config** (`internal/config/config.go`): *stub* para leitura futura de `.env` via `godotenv`, com `AppConfig` retornando `:8080` se ausente.


## Convenções de Código
- Pacotes nomeados em inglês.
- Sem *singletons* globais; prepare terreno para DI futura.


## Verificações Mínimas
- `go build ./...` sem erros.
- `go run ./cmd/server` inicia e responde `200 {"status":"ok"}` em `GET http://localhost:8080/health`.

## Criticos - Regras
### DEVE / NÃO DEVE
- **VOCÊ NÃO DEVE** criar endpoints adicionais.
- **VOCÊ NÃO DEVE** adicionar middlewares além do essencial (`gin.Recovery()` e `gin.Logger()`).
- **VOCÊ NÃO DEVE** adicionar comentários **DESNECESSÁRIOS**  a não ser que seja solicitado explicitamente ou seja obrigatório para a execução do projeto.
- **VOCÊ DEVE** criar código curto, limpo e preparado para expansão nas pastas `handler/`, `service/`, `repository/`, `domain/`.
- **VOCÊ DEVE** criar um arquivo especifico de rota para a url /heath e adicionar no arquivo routes.go

## Criterios de Aceite
- [ ] **Árvore de diretórios** final.
- [ ] **Conteúdo completo** dos arquivos criados (`main.go`, `router.go`, `config.go`, `README.md`).
- [ ] **Comandos** para execução: `go mod init`, `go get`, `go run ./cmd/server` em português brasileiro dentro do arquivo README.md
- [ ] **Health** deve ser criado em um arquivo de rota especifico.
- [ ] Rode o projeto e execute uma chamada para o health validando que está funcionando.
