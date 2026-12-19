---
name: fix
description: Correção pontual fora do fluxo de tasks.
argument-hint: "[o que está errado]"
disable-model-invocation: true
model: inherit
---

# /fix

1. Se o problema não estiver claro, pergunte o que acontece, o que deveria acontecer e onde.
2. Localize a causa. Para busca ampla, delegue ao `explorer` — não varra o repo aqui.
3. Diga o que encontrou e o que pretende mudar. Aguarde confirmação.
4. Faça a alteração **mínima**. Nada de refatorar de carona.
5. `/verify`. Mostre o resultado, não o log.
6. Se o fix revelou uma falha de spec ou de arquitetura, registre em `.spec/state.md`
   sob "bloqueios" — o `/close` decide o que fazer com isso.
