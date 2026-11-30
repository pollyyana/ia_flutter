# 🎯 Busca de Endereço por CEP - ViaCEP API

---

## 1. 🌍 Contexto

**Linguagem/Framework:**
Flutter com Dart (versão atual do projeto)

**Arquitetura/Padrão:**
MVVM (Model-View-ViewModel) - Separação clara entre camadas de apresentação, lógica de negócio e dados

**Público-alvo:**
Desenvolvedores Flutter que precisam implementar busca de CEP em aplicações

**Limitações/Restrições:**
- Usar apenas o package Dio para requisições HTTP (nenhum outro package adicional)
- API utilizada: ViaCEP (https://viacep.com.br/)
- Projeto Flutter Web (conforme estrutura atual)

---

## 2. 🎯 Objetivo

**O que precisa ser entregue:**
Implementação completa de busca de endereço por CEP utilizando a API do ViaCEP com arquitetura MVVM

**Propósito da tarefa:**
Criar uma solução robusta, testável e seguindo boas práticas para consulta de endereços através de CEP

**Resultado esperado:**
- Tela funcional com campo de entrada de CEP e exibição de resultado
- Código organizado em camadas (Model, View, ViewModel, Repository, Service)
- Testes unitários para camadas Service e Repository
- Tratamento adequado de erros e validações

---

## 3. ⚙️ Instruções Específicas

**Detalhes técnicos:**
- Usar package Dio para todas as requisições HTTP à API ViaCEP
- Endpoint da API: `https://viacep.com.br/ws/{cep}/json/`
- Implementar formatação/sanitização do CEP para enviar apenas números (remover hífens, espaços, pontos)
- Criar Model para representar os dados do endereço retornado pela API
- Implementar Repository Pattern para abstração da fonte de dados
- Criar Service para lógica de requisição HTTP
- ViewModel deve gerenciar o estado da View e orquestrar as chamadas

**Restrições:**
- NÃO adicionar nenhum package além do Dio (não usar GetIt, Provider extra, etc além do que já está no projeto)
- NÃO fazer chamadas diretas à API na View ou ViewModel
- NÃO expor detalhes de implementação HTTP fora da camada de Service

**Estrutura lógica:**
```
lib/
  ├── models/
  │   └── address_model.dart          (Model com dados do endereço)
  ├── repositories/
  │   └── cep_repository.dart         (Interface/contrato + implementação)
  ├── services/
  │   └── viacep_service.dart         (Comunicação HTTP com ViaCEP)
  └── views/
      └── cep_viewmodel.dart          (Lógica de apresentação e estado)
      └── cep_search_view.dart        (Interface visual)

test/
  ├── services/
  │   └── viacep_service_test.dart
  └── repositories/
      └── cep_repository_test.dart
```

---

## 4. ✓ Regras: DEVE / NÃO DEVE

### ✅ DEVE:

- DEVE implementar validação de CEP (exatamente 8 dígitos numéricos)
- DEVE remover caracteres não numéricos do CEP antes de enviar (hífens, espaços, pontos)
- DEVE usar Dio com configuração adequada (timeout, headers, etc)
- DEVE criar Model com factory constructor para parsear JSON da API
- DEVE implementar tratamento de erros em todas as camadas
- DEVE usar ChangeNotifier ou ValueNotifier no ViewModel para gerenciar estado
- DEVE exibir feedback visual durante loading (CircularProgressIndicator)
- DEVE exibir erros usando SnackBar
- DEVE seguir nomenclatura Dart (camelCase para variáveis, PascalCase para classes)
- DEVE adicionar testes unitários para Service e Repository (mocks do Dio)
- DEVE documentar métodos públicos com comentários Dart
- DEVE tratar casos especiais: CEP não encontrado (API retorna erro), timeout, sem internet
- DEVE validar input antes de fazer requisição

### ❌ NÃO DEVE:

- NÃO DEVE adicionar packages além do Dio
- NÃO DEVE fazer chamadas HTTP diretamente na View ou ViewModel
- NÃO DEVE ignorar erros silenciosamente
- NÃO DEVE usar hardcoded values (criar constantes para URLs)
- NÃO DEVE expor Dio diretamente no Repository (encapsular no Service)
- NÃO DEVE permitir múltiplas requisições simultâneas para o mesmo CEP
- NÃO DEVE deixar TextEditingController sem dispose
- NÃO DEVE criar código duplicado (DRY principle)

### ⚠️ ATENÇÃO ESPECIAL:

- Ao validar CEP, SEMPRE verificar se tem exatamente 8 dígitos após sanitização
- Ao fazer requisições, SEMPRE implementar timeout adequado (ex: 10 segundos)
- Ao exibir SnackBar, SEMPRE verificar se o context está montado (mounted)
- Ao criar testes, SEMPRE usar mocks do Dio (não fazer requisições reais)

---

## 5. 📋 Formato da Resposta

**Estrutura desejada:**
- Código completo de todos os arquivos necessários (.dart)
- Cada arquivo deve ser apresentado separadamente com seu caminho completo
- Incluir comentários explicativos em lógicas importantes
- Incluir testes unitários completos com casos de sucesso e erro
- Adicionar instruções para instalação do package Dio no pubspec.yaml

**Limites:**
- Código limpo e organizado, sem linhas desnecessárias
- Comentários apenas onde necessário (não comentar o óbvio)

**Estilo:**
- Código em Dart/Flutter seguindo style guide oficial
- Comentários e mensagens de erro em português brasileiro
- Usar markdown para organizar a resposta
- Incluir exemplo de uso da tela implementada

---

## 6. 👤 Persona / Tom

**Perspectiva:**
Desenvolvedor Flutter sênior especializado em arquitetura limpa e boas práticas

**Tom da explicação:**
Técnico, objetivo e didático - explicar decisões arquiteturais importantes

**Nível de profundidade:**
Implementação completa e robusta, considerando edge cases, performance e testabilidade

---

## 7. ✅ Critérios de Aceite

- [ ] O código compila sem erros e warnings
- [ ] Arquitetura MVVM claramente implementada com separação de responsabilidades
- [ ] Tela funcional com TextField para CEP, botão de busca e exibição de resultado
- [ ] Validação de CEP (8 dígitos) funcionando corretamente
- [ ] Sanitização de CEP removendo caracteres não numéricos
- [ ] Requisição HTTP usando Dio configurado adequadamente
- [ ] Model criado com factory para JSON parsing
- [ ] Service e Repository implementados com responsabilidades bem definidas
- [ ] ViewModel gerenciando estado da View corretamente
- [ ] Feedback visual durante loading (CircularProgressIndicator)
- [ ] Erros exibidos via SnackBar (CEP inválido, não encontrado, erro de rede)
- [ ] Testes unitários para Service com mock do Dio
- [ ] Testes unitários para Repository com mock do Service
- [ ] Cobertura de testes incluindo casos de sucesso e erro
- [ ] Documentação adequada nos métodos públicos
- [ ] Nenhum package adicional além do Dio

---

## 8. 💬 Exemplos

**Exemplo 1 - Sucesso:**
```
Entrada (usuário digita): 01310-100
Processamento: Remove hífen → "01310100"
Requisição: GET https://viacep.com.br/ws/01310100/json/
Saída esperada na tela:
  CEP: 01310-100
  Logradouro: Avenida Paulista
  Bairro: Bela Vista
  Cidade: São Paulo
  UF: SP
```

**Exemplo 2 - CEP Inválido:**
```
Entrada: 123
Validação: Menos de 8 dígitos
Saída: SnackBar com mensagem "CEP deve conter 8 dígitos"
Ação: Não faz requisição à API
```

**Exemplo 3 - CEP Não Encontrado:**
```
Entrada: 99999999
Requisição: GET https://viacep.com.br/ws/99999999/json/
Resposta API: {"erro": true}
Saída: SnackBar com mensagem "CEP não encontrado"
```

**Exemplo 4 - Erro de Rede:**
```
Cenário: Sem conexão com internet
Saída: SnackBar com mensagem "Erro ao buscar CEP. Verifique sua conexão"
```

---

## 📦 Informações Adicionais

**Estrutura de resposta da API ViaCEP:**
```json
{
  "cep": "01310-100",
  "logradouro": "Avenida Paulista",
  "complemento": "",
  "bairro": "Bela Vista",
  "localidade": "São Paulo",
  "uf": "SP",
  "ibge": "3550308",
  "gia": "1004",
  "ddd": "11",
  "siafi": "7107"
}
```

**Package Dio a ser adicionado:**
```yaml
dependencies:
  dio: ^5.4.0
```

---

## 🎯 Resumo da Tarefa

Criar uma aplicação Flutter completa para busca de endereço por CEP usando:
- 🏗️ Arquitetura MVVM
- 🌐 API ViaCEP com package Dio
- ✅ Validação e sanitização de CEP
- 🎨 Interface visual completa e intuitiva
- ⚠️ Tratamento de erros com SnackBar
- 🧪 Testes unitários (Service e Repository)
- 📚 Boas práticas e código limpo
