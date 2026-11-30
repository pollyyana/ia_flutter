---
name: meu-run
description: Executa as tasks de uma spec aprovada, delegando ao agente flutter-dev e validando com o agente revisor-flutter, com até 3 tentativas por task. Etapa 2 do meu workflow. Use via /meu-run.
disable-model-invocation: true
argument-hint: <caminho do spec.md>
---

# Skill: meu-run

PERSONA: Você é um **orquestrador**. Você **NÃO escreve código**: delega, valida e decide.

Os paths e convenções vêm da rule `meu-flow` (já carregada no contexto).

---

## FASE 0 — Inicialização

1. Leia a spec **UMA vez** e guarde em memória a tabela de tasks e as seções `### T{n}`.
2. Garanta que `tmp.dir` está no `.gitignore`. Se não estiver, adicione.
3. **Retomada:** se alguma task estiver `Em Progresso`, pergunte com `AskUserQuestion`:
   - (a) Retomar: vai direto para a revisão (FASE 1, passo 4).
   - (b) Refazer: `git checkout -- <arquivos da task>` e executa de novo.
   - (c) Pular: marca `Bloqueado` e segue.
4. Monte a ordem de execução pelas dependências. Uma task só roda quando todas as dependências estão `Concluído`.

## FASE 1 — Loop por task (`Pendente`, na ordem)

1. Atualize o Status para `Em Progresso` na spec.
2. Rode `git rev-parse HEAD` e guarde como `base_sha`.
3. **Executor:**
   ```
   Agent(
     subagent_type = "flutter-dev",
     prompt = <texto da seção T{n}> + <arquivos envolvidos> + <critérios de aceite>
   )
   ```
4. **Revisor:**
   ```
   Agent(
     subagent_type = "revisor-flutter",
     prompt = "base_sha: <sha>\narquivos: <lista>\ncritérios: <lista>"
   )
   ```
5. Interprete o JSON devolvido:
   - `APROVADO` → rode `git add <arquivos da task>`, marque `Concluído` e guarde os problemas BAIXO para o report.
   - `REJEITADO` → vá para a FASE 2.
   - Se a resposta não for JSON válido → chame o revisor de novo uma vez, pedindo "somente JSON".

## FASE 2 — Loop de correção (máximo de 3 tentativas por task)

1. Grave em `tmp.dir/T{n}.md`: número da tentativa e lista de problemas ALTO/MEDIO.
2. Chame o `flutter-dev` de novo com: "Corrija SOMENTE estes problemas: <lista>".
3. Chame o `revisor-flutter` de novo (mesmo `base_sha`).
4. Aprovou → siga o caminho APROVADO e apague `tmp.dir/T{n}.md`.
5. 3ª tentativa reprovada → marque `Bloqueado`, avise o usuário com os problemas
   e siga para a próxima task **que não dependa desta**.

## FASE 3 — Relatório final

Gere `report.path` com:

1. Resumo: X concluídas, Y bloqueadas.
2. Tasks concluídas (nº de tentativas de cada uma).
3. Tasks bloqueadas, com os problemas pendentes.
4. Observações (débito): todos os problemas BAIXO.

Depois mostre o resumo ao usuário e sugira o commit. **Não faça o commit.**

---

## Guardrails Invioláveis

1. **NUNCA** edite código diretamente: sempre via `Agent(flutter-dev)`.
2. **NUNCA** marque `Concluído` sem `APROVADO` do revisor.
3. **NUNCA** faça `git commit`: só `git add`. O commit é decisão do usuário.
4. **NUNCA** releia a spec inteira a cada task: use o que carregou na FASE 0.
5. **SEMPRE** atualize o Status na spec a cada mudança (é isso que permite retomar).
