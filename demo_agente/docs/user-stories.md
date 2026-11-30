# User Stories

---

## US-001 — Cadastro de Usuário

**Como** visitante da plataforma,
**Quero** me cadastrar informando meu nome, email e senha,
**Para** ter acesso a uma conta pessoal na plataforma.

### Critérios de Aceitação

- O formulário de cadastro deve conter os campos obrigatórios: nome, email e senha.
- O sistema deve validar se o email informado possui um formato válido (ex: usuario@dominio.com) antes de concluir o cadastro.
- O sistema deve impedir o cadastro caso o email informado já esteja em uso por outra conta, exibindo uma mensagem de erro clara ao usuário.
- A senha deve atender a requisitos mínimos de segurança. _(Em aberto: comprimento mínimo, uso de caracteres especiais, letras maiúsculas, etc.)_
- Após o cadastro realizado com sucesso, o usuário deve receber um feedback visual de confirmação. _(Em aberto: o sistema deve enviar um e-mail de confirmação ou o acesso é liberado imediatamente?)_
- Todos os campos do formulário devem exibir mensagens de erro individuais e descritivas quando preenchidos de forma inválida ou deixados em branco.

---

## US-002 — Validação de E-mail Duplicado

**Como** usuário do sistema,
**Quero** ser informado quando o e-mail já está cadastrado,
**Para** evitar duplicidade de contas e entender que já possuo um registro no sistema.

### Critérios de Aceitação

- Quando o usuário tentar se cadastrar com um e-mail já existente na base de dados, o sistema deve exibir uma mensagem de erro clara informando que o e-mail já está em uso.
- A validação deve ocorrer antes de concluir o cadastro, impedindo que o registro seja salvo com um e-mail duplicado.
- A mensagem de erro deve ser exibida de forma visível no formulário, próxima ao campo de e-mail, sem apagar os demais dados já preenchidos pelo usuário.
- _(Em aberto: a validação deve ocorrer em tempo real — ao digitar ou ao sair do campo — ou apenas no momento do envio do formulário?)_
- _(Em aberto: o sistema deve sugerir alguma ação ao usuário, como "Esqueci minha senha" ou "Fazer login", após identificar o e-mail duplicado?)_

---

## US-003 — Login Após Cadastro

**Como** usuário recém-cadastrado,
**Quero** fazer login na plataforma usando as credenciais que utilizei no cadastro,
**Para** acessar minha conta e utilizar os recursos disponíveis.

### Critérios de Aceitação

- O sistema deve aceitar login com o mesmo e-mail e senha informados no momento do cadastro.
- Após o login bem-sucedido, o usuário deve ser redirecionado para a página inicial ou painel principal da aplicação.
- Caso o usuário informe credenciais incorretas, o sistema deve exibir uma mensagem de erro clara, sem revelar qual campo está incorreto (e-mail ou senha).
- O campo de senha deve ser obrigatório e conter no mínimo o mesmo número de caracteres exigido no cadastro. _(Em aberto: qual é a política de senha definida para o cadastro?)_
- O sistema deve bloquear ou adicionar um mecanismo de proteção após um número determinado de tentativas de login inválidas. _(Em aberto: há um limite de tentativas definido? Deve haver bloqueio temporário ou permanente?)_
- O usuário recém-cadastrado não deve precisar de nenhuma etapa adicional para realizar o login, a menos que haja confirmação de e-mail obrigatória. _(Em aberto: o fluxo de cadastro exige confirmação de e-mail antes de permitir o login?)_
