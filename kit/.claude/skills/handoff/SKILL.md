---
name: handoff
description: Empacota uma task para outro agente de IA executar, ou revisa o retorno.
argument-hint: "NNN-NN | --review NNN-NN"
disable-model-invocation: true
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(git diff *), Bash(git log *), Bash(git worktree list *)
---

# /handoff

Passar trabalho para outro agente (Codex, Cursor, Gemini, Aider) é a forma mais direta
de preservar limite do Claude: a implementação mecânica sai da sua cota, e você fica
com spec, arquitetura e revisão — onde o modelo forte rende mais.

## Enviar — `/handoff NNN-01`

1. Confirme que a task tem REQs citados e critérios verificáveis. Sem isso, o outro
   agente vai improvisar, e improviso volta como retrabalho.
2. Escreva `.agents/handoff/NNN-01.md` a partir de `.agents/handoff/TEMPLATE.md`.
   O arquivo é auto-contido: quem lê não precisa da sua conversa.
3. Marque o dono da task em `.spec/board.md` com o nome do outro agente. A partir daí,
   você não toca nos arquivos listados no escopo dela.
4. Se Git estiver ativo, instrua o usuário a criar uma worktree isolada:
   ```
   git worktree add ../proj-NNN-01 -b task/NNN-01
   ```
   Worktree separada é o que evita dois agentes escrevendo o mesmo arquivo.
5. Informe ao usuário o comando de partida do outro agente, apontando para o handoff:
   `"Leia AGENTS.md e .agents/handoff/NNN-01.md e implemente. Não saia do escopo listado."`
   No Codex, as skills do fluxo estão disponíveis pela pasta `.agents/skills`, então dá
   para ser mais curto: `"$task NNN-01 — siga .agents/handoff/NNN-01.md"`.

Só faça handoff de task marcada como **Paralela: sim** em `tasks.md` se houver outra task
em andamento ao mesmo tempo. Task não paralelizável pode ser delegada, mas sozinha.

## Receber — `/handoff --review NNN-01`

1. Leia o campo *Resultado* de `.agents/handoff/NNN-01.md` e o diff da branch.
   **Não** leia a conversa do outro agente. O diff e o spec bastam.
2. Revise contra os REQs, não contra o seu gosto. Você não escreveu esse código —
   essa é exatamente a vantagem, use-a.
3. Rode `./scripts/req-trace.sh NNN` na branch e dispare o subagente `reviewer` sobre o
   diff. Código vindo de outro agente pede o `/review --deep`: inclua a skill `security`.
4. Devolva achados como lista numerada e acionável, para o outro agente corrigir.
   Correção estreita feita por quem escreveu sai mais barata que reescrita por você.
5. Aprovado: libere o dono no board e siga para o merge.

## Divisão que funciona

- Paralelize **decisões e componentes independentes**. Nunca paralelize um build
  acoplado arquivo a arquivo.
- "Claude faz o frontend, o outro faz o backend" parece limpo e não é: a fronteira é
  cheia de contrato compartilhado. Divida por componente com contrato escrito, ou
  por papel (um implementa, o outro revisa).
- Revisão cruzada entre agentes diferentes é o padrão de maior retorno de todos:
  nenhum agente valida o próprio código no mesmo contexto.
