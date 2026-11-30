Agente
> Baseado no template @prompt_template.md crie um prompt e, .ia/prompts/ como o objetivo

## Objetivo
O objetivo desse prompt e a configuracao de um projeto go com *GIN-GONIC* utilizando a estrutuea de pastas definidas em @https://github.com/golang-standards/project-layout



## Restrições (DEVE/NÃO DEVE)

- **DEVE** adicionar o gin-gonic e configurar para subir o servidor na porta 8080
- **DEVE** criar um docker-compose para subir um banco de dados postgres
- **DEVE** criar uma conexão com o banco de dados
- **DEVE**  adicionar a lib uber/fxe configura-la para trabalhar com injeção de dependencias
- **DEVE** adicionar o viper ao projeto para trabalhar com varaveis de ambiente
- **DEVE** adicionar uma rota de health para verificar se o server e o banco de dados estão no ar
- **NÃO DEVE** criar migrations para o banco de dados
- **NÃO DEVE** criar **NENHUMA** tabela no banco e dados

- **NÃO DEVE** criar Makefile

Caso você tenha alguma dúvida no preenchimento do template ou mesmo na tarefa me pergunte antes de finalizar o arquivo de prompt

llm fez
> adicionar interceptors de cors e o tro interceptor de recuperacao de erros `

> @setup-go-gin-project.md
 llm fez
 > voce adicionou as rotas diretamente no arquivo @cmd/server/.. crie um apastas routesenvie um router para essa funcao e ela sera responsavel por regitras todas as rotas do sistema

 Terminal
 cd./deployments
 docker-compose up postgres -d
agente
> Vamos realizar um refactory:
1. Criar uma pasta api dentro de @internal/
2. mover as pastas @internal\handlers, @internal\middleware e @internal\routes para dentro da pasta internal/api
3. Criar um arquivo de rota especifico para cada handler iniciando pelo @health.go .
4. Acertar chamada da rota dentro do arquivo routes.g
5. Acertar README se necessário

llm fez
> generate cursor rules

atalhos

ctrl + shift + k = Abre o chat no proprio arquivo
cmd + k = edita a linha
ctrl +l manda o arquivo pra dentro do chat agente

agente
> Elebore instruções SQL completas para um banco de dados PostGreSQL que:

1. Crie duas tabelas: "clientes" e "produtos"
   - A tabela "clientes" deve possuir: id unico (chave primária), nome, email (unico), e campo de data de criação
   - A tabela "produtos" deve possuir: id unico (chave primária), nome, descricao, preco, campo "cliente_id" (chave estrangeira para a tabela "clientes"), e campo de data de criação.
2. Estabeleça a relação entre as tabelas, de modo que cada produto pertença a um cliente especifico via "cliente_id"
3. Insira, como massa de dados, pelo menos 3 cliente distintos.
4. Para cada cliente, cadastre pelo menos 5 produtos diferentes associados correntamente pelo "cliente_id"
5. Inclua exemplos realistas de nomes, e-mail e produtos
6. Garanta que os comandos estejam prontos para execução direto no PostgreSQL

Seu output final deve ser um script SQL, começando pela criação das tabelas e seguido pelo inserts de dados, adequado para uso inicial em ambiente de desenvolvimento.

> Melhore esse prompt
llm melhorou

# acerto de rules
> Precisamos alterar as rules do cursor:

1. Faltou adicionar uma pasta onde será criado os DTOs que vai retornar o resultado da tabela (repository) para outras camadas com o ex: repository -> handler
2. A camada de service deve ser opcional, deve ser criada somente se existir uma regra de negocio. NÃO DEVE ser criada se for apenas um proxy para o repository
3. Deve ser criado duas pastas em ./internal/api. requests e responses essas pastas vão receber structs que representarão entrada e saida dos parametros dos handler ex:
post: /produtos
Deve ter uma struct criada em /internal/api/requests/create_product.go que será a estruct que vai converter o json


> adicione com enfase no prompt para seguir as rules definidas em .cursor/rules
execute o @crud+products_clients.md
>llm fez
> vc nao utilizou o Uber/fx para injecao de dependecia.Faca a correcao adicionando os handlers , service e repository no uber/fx

Deu um erro pois tinha um servidor ja rodando na porta 8080
no terminal ctrl + k abre o agente
 > finalizar servidor que esta rodando na porta 8080

 > agente normal quero remover o payload data e responder direto no objeto
remover das respostas dos handlers o payload como {data{}}
e atualiza as rules do cursor
# da pra testar qury varias coisas
