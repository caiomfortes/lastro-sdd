# Como contribuir

Abra uma issue antes de uma mudança grande, com o problema que você encontrou e um exemplo.

## Onde mexer

| Para mudar | Edite |
|---|---|
| um comando | `kit/.claude/skills/<nome>/SKILL.md` |
| um subagente | `kit/.claude/agents/<nome>.md` |
| um script | `kit/scripts/` |
| a documentação | `docs/guia/` ou `kit/docs/lastro/` |

## Antes do PR

1. Instale numa pasta de teste: `mkdir /tmp/teste && ./instalar.sh /tmp/teste`.
2. Execute o comando ou script que você alterou.
3. Registre no `CHANGELOG.md` o que mudou **e por quê**.

## Critérios

- `AGENTS.md` tem teto de 100 linhas, e `CLAUDE.md`, de 30. Eles são carregados em toda sessão.
- `kit/` não pode ter `README.md`: ele sobrescreveria o do projeto.
- Os scripts usam apenas Bash e ferramentas comuns, e devem funcionar em macOS e Linux.
- Textos em português, diretos, sem metáfora.

Os PRs aceitos são incorporados à fonte a partir da qual este repositório é gerado, e aparecem na versão seguinte.
