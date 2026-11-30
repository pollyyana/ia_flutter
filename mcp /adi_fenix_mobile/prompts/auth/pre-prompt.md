FOI CRIADO PELO GPT

## Objetivo
Implementar a **tela de login** conforme o layout do Figma (`MCP-Front`) usando o **MCP do Figma**, seguindo estritamente as rules, convenções, layout e arquitetura já estabelecidos no projeto. Padronizar estilos/temas reutilizando tokens existentes e **verificando se o tema já existe** para evitar duplicidades.

## Dependencia de Arquivos
- Figma (MCP): https://www.figma.com/design/qH6bIQJnK6tb6FGW91Btqp/MCP-Front?node-id=1-88&m=dev

## Restrições (DEVE / NÃO DEVE)
### DEVE
- Consumir componentes/estilos via MCP do Figma conforme o link referenciado em #Dependecias de Arquivos.
- Seguir **rules, convenções, layout e arquitetura** pré-estabelecidas do repositório.
- **Verificar** a existência de temas/tokens antes de criar novos (cores, tipografia, espaçamentos).
- Reutilizar componentes atômicos existentes (inputs, botões, checkboxes) mantendo variantes e estados do design.
- Implementar validação de formulário e estados de carregamento/erro conforme padrão do projeto.
- Nomear rotas/arquivos seguindo o padrão vigente (ex.: `feature/auth/login` se aplicável).

### NÃO DEVE
- Criar novos temas se já houver equivalente.
- Divergir do layout (spacing, tip sizes, ícones, cores) do Figma conforme o link referenciado em #Dependecias de Arquivos.
- Introduzir novas bibliotecas ou padrões de estado sem alinhamento com a arquitetura existente.
- Misturar estilos inline se o padrão do projeto for via theme.
