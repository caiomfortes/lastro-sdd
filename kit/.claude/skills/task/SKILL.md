---
name: task
description: Pega a próxima task do board e implementa, teste primeiro.
argument-hint: "[NNN-NN]"
disable-model-invocation: true
model: inherit
---

# /task

Um comando só: separar seleção e implementação em dois comandos custa uma rodada
inteira de recarga de contexto sem ganho.

## 1. Selecione

Leia `.spec/board.md`. Task disponível = pendente, sem dono, com dependências concluídas.
Se houver mais de uma, liste e pergunte. Se o usuário nomeou a task, pule direto.

Apresente em até 6 linhas: ID, o que faz, REQs cobertos, arquivos que devem mudar,
decisões necessárias antes de começar. Aguarde o "pode ir".

## 2. Reserve

Marque a task como *em andamento* em `.spec/board.md` com seu nome na coluna `dono`.
Se Git estiver ativo, instrua a criar a branch e aguarde confirmação.
Nome da branch: `task/NNN-NN-descricao-curta`. Se a task tem issue, cite o número
na descrição do PR com `closes #N` — o GitHub fecha a issue sozinho no merge.

## 3. Carregue o recorte

Leia **apenas**: os REQs citados pela task (não o spec inteiro), a seção relevante do
`plan.md`, e os arquivos que vai alterar. Para achar onde mexer, delegue ao `explorer`.

## 4. Implemente

Siga a constituição e o AGENTS.md. Se aparecer uma decisão de produto ou arquitetura,
PARE e pergunte — não decida sozinho e não deixe para depois.

Se a decisão for **estrutural** (difícil de reverter, com alternativa séria descartada, e
restringindo escolhas futuras), sugira `/adr` ao final da task. Sugira uma vez; a maior
parte das decisões de implementação não é estrutural e não merece arquivo.

**Teste primeiro.** Para cada REQ da task, nesta ordem:

1. Escreva o teste no nível que a "Estratégia de teste" do `plan.md` definiu, citando o ID
   completo: `test_f007_req_014_rejeita_email_invalido` ou `F007-REQ-014` na docstring.
2. Rode e **veja falhar** pelo motivo certo (não por erro de importação ou de sintaxe).
3. Implemente o mínimo para passar.

Por que nessa ordem: um teste escrito depois do código tende a descrever o que o código
faz, não o que o requisito pede — e passa mesmo quando o requisito está errado. Ver o teste
falhar uma vez é a única prova de que ele consegue falhar.

## 5. Verifique

```
mkdir -p .tmp; ./scripts/verify.sh > .tmp/verify.log 2>&1; echo "exit=$?"; tail -40 .tmp/verify.log
```

Nunca cole a saída completa. Se falhar, leia só o trecho da falha (`grep -A5 FAIL`),
corrija e rode de novo. Só apresente quando estiver verde.

Depois, `./scripts/req-trace.sh NNN` para confirmar que os REQs da task aparecem como `ok`.

## 6. Apresente

- O que foi feito e por quê (3-5 linhas)
- Arquivos tocados, um por linha, com o papel de cada um
- Resultado da verificação (a linha de resumo, não o log)
- REQs cobertos, e o teste que prova cada um
- Decisões tomadas no caminho

Se o modo didático estiver ligado em `.spec/profile.md`, acrescente ao final:
um bloco **termos novos** (termo → uma frase) e um **roteiro de teste manual** em passos.
Não espalhe explicações pelo corpo da resposta — concentre no fim, é mais barato e mais útil.

## 7. Depois da aprovação

Marque a task concluída no board e no `tasks.md` da feature. Prepare o bloco de comandos
git de uma vez só (add, commit, rebase, push) para o usuário colar. Não fatie em turnos.

Não avance sozinho para a próxima task.
