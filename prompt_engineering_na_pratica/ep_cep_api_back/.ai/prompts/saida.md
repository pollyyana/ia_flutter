
# Aqui faz uma avaliacao, pra deixar a implementacao melhor
Implemente a task @middleare_autenticacao_jwt.md ao final gere um arquivo com uma nota sobre o prompt se estava de acordo com a estrategia e pontos a melhorar

# teste jwt
gere o prompt conforme solicitado o @.ai/prompts/teste_middleaware.md

testa nesse site https://www.jwt.io/
# gerou prompt etapa anterior agora valida

execute @validacao_middleare_autenticacao_jwt.md

# pergunta pra llm estruturar melhor meu proximo prompt
Explique oq sao wilcards em rotas de API e por que seria util ter suporte a wilcards como /auth/:id/check em middleware de autenticacao para fazer skip de rotas especificas
De exemplo de casos de uso

'''
--LLM deu resposta
# proxima pergunta
Com base no conceito de wildcards explicado anteriormente , analise esse middleare @internal/api?middleare/auth.go de autenticacao
Identifique?
1. Como as rotas sao verificadas atualmente
2. Quais limitacoes existem para rotas dinanmicas
3. Onde seria necessario modeificar para suportar wildcards
--llm resposta
Com base no desing proposto  , implememte uma funcao chamada matchRoute e ja altere o middleware @internal/api/middleare/auth.go
 --lm feito
 Com base na implemetacao deo middleware com suport a wildcards crie **testes unitarios** que validem:
 1. Rotas fixas funcionam corretamente
 2. Wildcards com :param funcionam
 3Wildcards com * funcionam
 4. Rotas que nao fazem match exigem autenticacao
 5. Casos edge (rota vazias, multiplos parametro s, etc)
