# Contexto
Baseado no objetivo abaixo, crie um prompt utilizando o template @.ia\templates\prompt_template.md que será utilizado para criar um servidor MCP.

**Arquivo deve ser criado em @.ia/prompts/servidor_mcp_task.md que sera utilizado um srvidor mcp**

# Objetivo
O objetivo desse prompt é a criação de um MCP Server que receberá um CEP e retornará o endereço completo consultado a API do VIA CEP.

## VIA CEP
Via CEP é um webservice gratuito que oferece a busca de endereços através de um CEP.

### URL da API
`https://viacep.com.br/ws/{cep}/json/`

### Response do VIA CEP
```json
{
    "cep": "01001-000",
    "logradouro": "Praça da Sé",
    "complemento": "lado ímpar",
    "bairro": "Sé",
    "localidade": "São Paulo",
    "uf": "SP",
    "ibge": "3550308",
    "gia": "1004",
    "ddd": "11",
    "siafi": "7107"
}
```

## Requisitos
- Criar um servidor MCP em GO utilizando a lib mcp-go (github.com/mark3labs/mcp-go)
- Deve Receber um CEP como entrada (COM ou SEM formatação)
- Consultar a API do VIA CEP de forma eficiente e retornar o endereço completo.
- Retornar os dados estruturados em json com os campos:
  - logradouro
  - complemento
  - bairro
  - localidade
  - uf
  - ddd
- Deve validar o CEP
- Para consulta do webservice do via cepo utilizar a api http padrão do GO (net/http)

Caso você tenha alguma dúvida no preenchimento do TEMPLATE ou mesmo da Tarefa me perguinte antes de finalizar o arquivo de prompt
