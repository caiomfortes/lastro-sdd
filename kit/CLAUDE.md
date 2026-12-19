# CLAUDE.md

@AGENTS.md
@.spec/state.md

> AGENTS.md contém todas as regras do projeto e é lido por qualquer agente.
> Este arquivo tem apenas o que é específico do Claude Code. Teto: 30 linhas.

## Modelo por fase

- `/spec`, `/clarify`, `/plan` → Opus (declarado no cabeçalho de cada skill)
- `/task`, `/fix`, `/review` → modelo da sessão; `/security` → Sonnet
- Subagentes: `explorer` e `verifier` em Haiku, `reviewer` e `security-auditor` em Sonnet (ver cabeçalhos)

Se estiver em Opus fora de `/spec` ou `/plan`, sugira `/model sonnet` antes de começar.

## Subagentes

- `explorer` — mapeia código e devolve resumo. Use antes de qualquer busca ampla.
- `reviewer` — revisa correção, testes e segurança mínima em contexto isolado.
- `security-auditor` — audita áreas de segurança no `/review --deep` e no `/security`.
- `verifier` — roda `./scripts/verify.sh` e devolve veredito curto.

Nunca leia mais de ~5 arquivos você mesmo para se orientar: delegue ao `explorer`.

## Cache

O prefixo (CLAUDE.md, AGENTS.md, state.md) precisa ficar estável durante a sessão.
Não edite esses três no meio do trabalho — `/close` escreve neles por último.
