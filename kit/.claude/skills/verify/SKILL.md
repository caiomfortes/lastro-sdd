---
name: verify
description: Roda a verificação canônica do projeto (scripts/verify.sh) e reporta em poucas linhas. Use antes de afirmar que algo funciona.
argument-hint: "[--fast|--check]"
model: haiku
allowed-tools: Read, Glob, Grep, Bash(./scripts/verify.sh *), Bash(./scripts/req-trace.sh *), Bash(tail *), Bash(head *), Bash(grep *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /verify

```
mkdir -p .tmp; ./scripts/verify.sh > .tmp/verify.log 2>&1; echo "exit=$?"; tail -40 .tmp/verify.log
```

Se passou: reporte em uma linha (o que rodou, quantos testes, tempo).

Se falhou: leia **só** o trecho da falha.

```
grep -n -E "FAIL|Error|error:|✗|assert" .tmp/verify.log | head -20
```

Depois abra o contexto de uma falha por vez com `grep -A10`. Nunca despeje o log inteiro.

Reporte: o que falhou, esperado vs obtido, causa provável. Pergunte se deve corrigir.

Se o projeto ainda não tem testes para o que está sendo verificado, diga isso em vez
de inventar um resultado — e proponha quais testes criar, ligados aos REQs.

Verde não significa "todo requisito testado": significa "os testes que existem passam".
Se houver feature ativa, rode `./scripts/req-trace.sh NNN` e reporte a linha de resultado
junto — as duas coisas juntas respondem "está pronto?".
