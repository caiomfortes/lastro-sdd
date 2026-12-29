# CLAUDE.md

@AGENTS.md
@.spec/state.md

> AGENTS.md contém todas as regras do projeto e é lido por qualquer agente.
> Este arquivo tem apenas o que é específico do Claude Code. Teto: 30 linhas.

## Modelo por fase

Abra a sessão com `claude --model opus` e fique nela: trocar de modelo relê a conversa inteira sem cache.

- `/setup`, `/spec`, `/clarify`, `/plan`, `/fix`, `/review`, `/analyze`, `/security` → Opus. O cabeçalho vale só para a primeira resposta
- Subagentes: `explorer`, `verifier` → Sonnet
- Subagentes: `reviewer`, `security-auditor` → Opus
- Os outros comandos → modelo da sessão. No `/task`, Escrita do código, no `.spec/profile.md`, diz quem escreve

## Subagentes

Cada um gasta tokens para refazer o contexto. Use para saída longa, busca ampla ou revisão independente; fora disso, leia você mesmo.

- `explorer` — mapeia código e devolve resumo.
- `reviewer` — revisa correção, testes e segurança mínima em contexto isolado.
- `security-auditor` — audita áreas de segurança no `/review --deep` e no `/security`.
- `verifier` — roda `./scripts/verify.sh` e devolve veredito curto.
- `implementer` — escreve o código de uma `/task`, quando o projeto escolheu assim.

Uma mudança em CLAUDE.md, AGENTS.md ou state.md só é lida na próxima sessão: o `/close` escreve neles por último.
