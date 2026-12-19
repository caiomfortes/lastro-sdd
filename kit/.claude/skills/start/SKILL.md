---
name: start
description: Abre a sessão a partir do estado salvo.
disable-model-invocation: true
model: haiku
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh --check *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /start

`AGENTS.md` e `.spec/state.md` já estão no contexto — **não releia**.

## Primeira vez

Se `.spec/profile.md` ainda tem `—` no campo **Projeto**, a configuração nunca foi feita.
**Não continue e não pergunte se o usuário quer configurar.** Execute `/setup` agora e
siga aquelas instruções até o fim. Configurar é a primeira coisa que acontece em um
projeto novo, sempre.

## Sessão seguinte

Apresente em até 8 linhas: feature ativa, task ativa, onde paramos, próximo passo,
pendências de decisão. Pergunte se continua ou se há algo novo.

Se `.spec/profile.md` lista pré-condições de ambiente, verifique-as com **um** comando
combinado, não um por vez.

Não leia specs, features nem archive aqui. Isso é trabalho do `/task`.
