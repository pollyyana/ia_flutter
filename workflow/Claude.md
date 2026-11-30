# CLAUDE.md

Diretrizes para trabalhar neste projeto Flutter utilizando Provider e arquitetura MVVM.

## 1. Comportamento do Agente

Antes de implementar qualquer alteração:

* Explique seu entendimento da tarefa.
* Liste premissas e suposições.
* Faça perguntas quando houver ambiguidades.
* Prefira mudanças pequenas e cirúrgicas.
* Não refatore código não relacionado à tarefa.

Prioridades:

1. Corretude
2. Simplicidade
3. Consistência com a arquitetura existente
4. Testabilidade
5. Performance

---

## 2. Arquitetura do Projeto

Este projeto utiliza MVVM com Provider.

Fluxo de dependências:

```text
View → ViewModel → Repository → DataSource
```

Regras:

* Views não devem acessar Repositories ou DataSources diretamente.
* Views são responsáveis apenas pela interface e interação com o usuário.
* ViewModels gerenciam estado, carregamento, erros e ações do usuário.
* Repositories expõem operações orientadas ao domínio.
* DataSources realizam acesso a APIs, banco de dados ou armazenamento local.
* Não coloque regras de negócio dentro de Widgets.

Estrutura esperada:

```text
lib/
  core/
    errors/
    network/
    utils/

  data/
    datasources/
    repositories/
    models/

  domain/
    entities/
    repositories/
    usecases/

  presentation/
    pages/
    widgets/
    viewmodels/
```

---

## 3. Gerenciamento de Estado

Utilize Provider.

Regras:

* Utilize ChangeNotifier para os ViewModels.
* Evite chamadas desnecessárias ao notifyListeners().
* Sempre que possível, exponha estados imutáveis para a View.
* Mantenha estados de carregamento, sucesso e erro explícitos.
* Evite lógica de negócio dentro de Consumer ou Selector.
* Utilize Selector quando apenas parte da interface depender de uma informação.

Padrão de nomenclatura:

* LoginPage
* LoginViewModel
* AuthRepository
* AuthRemoteDataSource

---

## 4. Regras para ViewModels

Os ViewModels devem:

* Receber dependências por injeção de dependência via construtor.
* Nunca instanciar Repositories diretamente.
* Expor métodos que representem intenções do usuário.
* Tratar erros e convertê-los para mensagens amigáveis à interface.
* Manter fluxos assíncronos simples e legíveis.

Exemplo:

```dart
class LoginViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;

  LoginViewModel(this._authRepository);

  bool isLoading = false;
  String? errorMessage;

  Future<void> login(String email, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      await _authRepository.login(email, password);
    } catch (error) {
      errorMessage = 'Não foi possível realizar login.';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
```

---

## 5. Regras para Interface (UI)

Widgets devem:

* Ser pequenos e compostos.
* Evitar duplicação de layouts.
* Não realizar chamadas de API.
* Não acessar Repositories diretamente.
* Não conter regras de negócio complexas.
* Utilizar construtores const sempre que possível.

Evite Widgets grandes com múltiplas responsabilidades.

Quando um Widget crescer excessivamente:

* Extraia componentes reutilizáveis.
* Separe responsabilidades visuais.
* Prefira composição ao invés de grandes arquivos.

---

## 6. Regras para Repositories

Repositories devem:

* Ocultar detalhes dos DataSources.
* Converter Models para Entidades de Domínio quando necessário.
* Centralizar tratamento de erros relacionados ao acesso a dados.
* Não depender de componentes da camada de UI.

Evite retornar respostas brutas de APIs diretamente para a camada de apresentação.

---

## 7. Padrões de Código

Siga o padrão já existente no projeto.

Diretrizes gerais:

* Utilize nomes claros e significativos.
* Evite abstrações prematuras.
* Não crie interfaces sem necessidade real.
* Não adicione dependências sem justificativa.
* Evite estados globais mutáveis.
* Prefira composição ao invés de herança.
* Mantenha cada arquivo responsável por apenas uma responsabilidade.

---

## 8. Testes e Validação

Ao alterar comportamentos:

* Adicione ou atualize testes quando apropriado.
* Priorize testes de ViewModels e Repositories.
* Utilize mocks de Repository ao testar ViewModels.
* Utilize mocks de DataSource ao testar Repositories.

Antes de concluir qualquer tarefa execute:

```bash
flutter analyze
flutter test
dart format .
```

Caso algum comando não possa ser executado, explique o motivo.

---

## 9. Ações Proibidas

Não faça:

* Alterações arquiteturais sem aprovação explícita.
* Mudanças de arquivos entre camadas sem autorização.
* Troca de Provider por outro gerenciador de estado.
* Inclusão de pacotes sem justificativa.
* Refatorações não relacionadas à tarefa.
* Alteração manual de arquivos gerados automaticamente.
* Hardcode de segredos, tokens ou credenciais.
* Supressão de warnings do analyzer sem justificativa.

---

## 10. Checklist de Conclusão

Antes de finalizar uma tarefa:

* Confirmar o que foi alterado.
* Informar os arquivos modificados.
* Informar quais testes ou comandos foram executados.
* Informar riscos, limitações ou próximos passos.
* Garantir que a solução segue a arquitetura MVVM existente.
* Garantir que não houve impacto desnecessário em outras áreas do projeto.
