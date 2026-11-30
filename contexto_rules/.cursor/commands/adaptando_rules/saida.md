crie um novo comando para gerar as de um projeto GO:
Se baseie no command /flutter-rules-generate.md porem faca alteracoes para trabalhar com GO utilizando:

1 - github go [url]
2 - documentacao go [ulr]

crie um novo comando de nome go-rules-generate.md

# quando usa outras ides
gere um link simbolico no linux do arquivo claude.md para germini.md utilizando terminal


# Planmode Gasta o dobro
Implemente uma rota para busca do endereço essa rota deve receber o **CEP** e retornar o **endereço correspondente**, utilizando a **API do ViaCEP** (`https://viacep.com.br/ws/{cep}/json/`).

A rota deve:
* Fazer a requisição à API do ViaCEP.
* Tratar erros de CEP inválido ou falha na API.
* Retornar o endereço completo em formato JSON.

# LLM gerando o prompt modo agente (estrategia criar features inteiras)
Crie um novo prompt em @prompts/ chamado **criar_route_endereco.md**.
Esse prompt deve gerar uma rota que receba um **CEP** e retorne o **endereço correspondente**, utilizando a **API do ViaCEP** (`https://viacep.com.br/ws/{cep}/json/`).

A rota deve:
* Fazer a requisição à API do ViaCEP.
* Tratar erros de CEP inválido ou falha na API.
* Retornar o endereço completo em formato JSON.

Utilize a tecnica de engenharia de prompt chamada Specification Driven prompt

# Iplementa [nome do prompt]
