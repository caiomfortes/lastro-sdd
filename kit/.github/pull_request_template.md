## O que foi feito

_(2-3 frases)_

## Task

closes #N

## Requisitos atendidos

> A linha que amarra o spec ao código. Cite o teste que prova cada um.

| REQ | Teste |
|---|---|
| F00N-REQ-00x | `test_f00n_req_00x_...` |

Saída de `./scripts/req-trace.sh NNN`: _(cole a linha RESULTADO)_

## Como testar manualmente

> Os cenários de aceite (`CA-`) do spec da feature, em passos.

1. —
2. —
3. Resultado esperado: —

## Checklist

- [ ] `./scripts/verify.sh` verde localmente
- [ ] Um teste por REQ, e cada um falha se o requisito for removido
- [ ] `.spec/state.md` e `.spec/board.md` atualizados (`/close`)
- [ ] Branch atualizada com a main (`git rebase origin/main`)
- [ ] Sem `.env`, chaves, `node_modules` ou arquivo temporário no diff
- [ ] Toda dependência nova foi conferida no registro oficial e está justificada acima
- [ ] Áreas de segurança tocadas (`./scripts/security-scan.sh --areas`): ___ · auditadas com `/review --deep`: sim / não se aplica
- [ ] Se este PR altera `AGENTS.md`, `CLAUDE.md`, `.claude/` ou `.agents/`, um humano revisou

## Decisões tomadas

_(se houve desvio do plano, diga qual e por quê)_
