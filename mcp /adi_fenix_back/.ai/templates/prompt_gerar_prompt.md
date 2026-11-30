
## Cola no Agente

Baseado no template @prompt_template.md, crie um prompt em .ai/prompts com o objetivo:

## Objetivo
O objetivo desse prompt é a criação de um CRUD+list completo para as tabelas **produtos** e **clientes**.

## Restrições (DEVE/NÃO DEVE)
### DEVE
  - Deve fazer o describe na tabela de produtos e clientes para entender as colunas e suas relações **UTILIZE O MCP DO POSTGRES PARA FAZER O DESCRIBE**
  - Deve implemetnar as operações de CRUD(Create, Read, Update, Delete) + List para as tabelas de **produtos** e **clientes**.
  - Deve criar a conexão com o banco de dados PostgreSQL utilizando as melhores práticas de GoLang
  - Deve adicionar rotas RESTFul parar clientes e produtos seguindo boas práticas de API
  - Deve realizar as validações de entrada e saída das requisições utilizando as tags do Gin
  - Deve criar os endpointes, atributos todos em INGLES
  - Deve retornar erro (BAD REQUEST) caso a requisição seja inválida ou os campos obrigatoriso nao sejam preenchidos
  - No serviço de lista de produtos DEVE retornar o **nome do cliente** asssociado ao produto
  - No serviço de busca de cliente por id DEVE retornar todos os produtos associados ao cliente
  - Utilizar o MCP do Postgres para fazer o describe na tabela de produtos e clientes
  - Deve criar testes de unidade para as rotas e serviços criados
  - Deve subir o servidor e realizar testes via API **(curl)** para garantir que nao tenha nenhum erro de compilacao ou execucao

### NÃO DEVE
  - Nao deve criar endpoints e atributos em PORTUGUES
  - Criar migrations para o banco de dados
  - Criar **NENHUMA** tabela adicional ao banco de dados
  - Adivinhar o nome da tabela e das colunas do banco de dados, utilize o MCP do Postgres para fazer o describe
  - Usar ORM como GORMpara fazer as operações com o banco de dados, utilize o pgx para fazer as operações com o banco de dados

Caso tenha alguma dúvida no preenchimento do template ou sobre algum detalhe da tarefa, me pergunte antes de finalizar o arquivo de prompt.
