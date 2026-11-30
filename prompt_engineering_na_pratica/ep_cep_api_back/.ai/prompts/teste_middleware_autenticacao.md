# Criação de Prompt de validação - Middleware de Autenticação JWT

## 1. Objetivo
Crie um prompt em `@.ai\prompts` para validar a feture desenvolvida em `@.ai\prompts\middleware_autenticacao_jwt.md`. O prompt deve contemplar todos os casos de teste descritos no item 6 do documento de referencia.

## 2. Requisitos do Prompt

1. **Inicialização do Ambiente**
  - O prompt deve iniciar o servidor automaticamente antes de execução do testes

2. **Execução dos Testes**
  - Todos os testes devem ser executados via `curl`
  - Os testes devem seguir a ordcem  especificada do documento de referencia.

3. **Tratamento de Erros**
  - Caso algum erro seja encontrado durante a execução, você deve corrigi-lo imediatamente.
  - Somente após a correção, prossiga para o proximo caso de teste.
  - E rode a bateria de testes novamente.

4. **Relatorio final**
  - Ao final da execução, gere um relatorio consolidado contendo:
    - Status de cada teste (sucesso/falha)
    - Detalhes de erros encontrados e correções aplicadas
    - Resumo geral dos resultados

**Abordagem Metodológica:**
Utilize a estratégia de **Specification-Driven Prompting** para estruturar o prompt.
