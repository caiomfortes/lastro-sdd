---
name: review
description: Revisão do que foi implementado, em contexto isolado.
argument-hint: "[--deep]"
disable-model-invocation: true
model: inherit
allowed-tools: Read, Glob, Grep, Bash(git diff *), Bash(git status *), Bash(./scripts/req-trace.sh *), Bash(./scripts/security-scan.sh *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /review

A revisão roda em subagente com contexto limpo: quem implementou tende a defender a própria
decisão.

| | `/review` | `/review --deep` |
|---|---|---|
| Correção e testes | `reviewer` | `reviewer` |
| Segurança | bloco mínimo, feito pelo `reviewer` | `security-auditor`, um por grupo de áreas, em paralelo |
| Controles | entrada, query, segredo, autorização, erro | níveis 1 e 2 das áreas tocadas |
| Scanners | só segredos | todos os instalados |

## 1. Prepare

```
./scripts/req-trace.sh NNN
./scripts/security-scan.sh --areas
./scripts/security-scan.sh --quick
```

`--areas` lista as áreas de segurança tocadas pelos arquivos alterados. É uma busca por padrões:
pode errar nos dois sentidos. Acrescente a área que você sabe que foi tocada e diga qual retirou.

Se `--quick` sair com código 3, a busca completa de segredos **não foi feita**. Diga isso.

## 2. Escolha o nível

Sem `--deep`, se aparecer AUTH, ACES, DADO ou INT, ou se houver pagamento, diga quais áreas e
recomende `/review --deep`, uma vez. Prossiga no nível pedido.

O `--deep` é o padrão para código vindo de **handoff** e no fechamento de uma feature.

## 3. Dispare

**`reviewer`** — sempre. Recebe arquivos alterados, REQs com ID completo (`F007-REQ-014`) e as
áreas de segurança tocadas. Não recebe seu raciocínio.

**`security-auditor`** — só no `--deep`. Em paralelo com o `reviewer`, no máximo três, agrupando
as áreas presentes:

| Instância | Áreas |
|---|---|
| 1 | AUTH, ACES |
| 2 | API, NAV, REDE |
| 3 | DADO, INT, DEP |

Cada uma recebe: suas áreas, nível 2, arquivos alterados e os que eles chamam. Grupo sem área
tocada não é disparado. No mesmo momento rode a varredura completa:
`mkdir -p .tmp; ./scripts/security-scan.sh > .tmp/sec.log 2>&1; tail -40 .tmp/sec.log`

Em agente sem subagentes (Codex), faça os mesmos grupos em sequência, um por vez, relendo os
arquivos de controle e não o próprio raciocínio.

## 4. Sintetize

Una achados repetidos e ordene por severidade: ID do controle ou REQ, arquivo:linha, problema,
correção. Confira você mesmo, no código, cada achado crítico ou alto antes de apresentar.
Marque o que considera ruído, com o motivo.

Feche com três linhas:

- requisitos: resultado do `req-trace`;
- segurança: áreas auditadas, áreas **não** auditadas e nível;
- não verificado: controles que dependem da aplicação no ar ou de configuração externa, com o
  comando (`./scripts/http-check.sh`).

Pergunte o que corrigir antes de mexer.
