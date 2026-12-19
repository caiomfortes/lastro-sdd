---
name: close
description: "Encerra a sessão: reescreve o estado, poda o board e prepara os comandos git."
argument-hint: "[--full]"
disable-model-invocation: true
model: haiku
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(git status *), Bash(git log *)
---

# /close

## Padrão — encerramento rápido (use quase sempre)

1. Reescreva `.spec/state.md` **inteiro** (sobrescrever, não acrescentar), respeitando
   o teto de 40 linhas. O que for empurrado para fora vai para `.spec/archive/log.md`.
2. Mova tasks concluídas de `.spec/board.md` para `.spec/archive/tasks-done.md`.
3. Decisões técnicas novas: uma linha em `.spec/archive/decisions.md`. Só as que ainda
   restringem o próximo passo ficam em `state.md`.
4. Se Git ativo: gere o bloco de comandos completo de uma vez para o usuário colar.
5. Relatório final em até 10 linhas.

Não releia specs, não recompare plano vs implementação, não regenere documentação.
Isso é o `--full`.

## `/close --full` (fim de feature, ou a cada ~5 sessões)

Acrescente ao acima:

- Rode `./scripts/req-trace.sh NNN`. Compare o implementado com os REQs da feature.
  Requisito não atendido, ou sem teste citando o ID, vira task nova.
- Atualize o spec da feature se a realidade divergiu da intenção — o spec desatualizado
  é pior que spec nenhum, porque o próximo agente confia nele.
- Atualize a documentação viva (`docs/`) apenas para o que muda o comportamento externo:
  contratos de API, modelos de dados, decisões. Não documente o que o código já diz.
- Marque a feature como `entregue` no índice.

## Regra de escrita

Estes arquivos entram no prefixo da próxima sessão. Cada linha guardada é uma linha
paga em toda sessão futura. Antes de escrever qualquer coisa em `state.md`, pergunte:
"sem isso, a próxima sessão erraria?" Se não, vai para o archive.
