# Integrações externas

> Leitura humana. Configure uma vez por máquina.
> **Nunca coloque chave de API em arquivo que vai para o Git.**

## A regra que importa

As versões atuais do Claude Code carregam só o **nome** das ferramentas de cada servidor MCP até
elas serem usadas. Um servidor parado custa pouco; desligar ainda ajuda, mas não é a maior
economia (guia 04). Confira o custo na sua versão com o `/context`.

A recomendação deste fluxo: **use `gh` CLI para GitHub e mantenha MCP como exceção.**

## GitHub via `gh` CLI (recomendado)

Custo de contexto: **zero**. É um comando de terminal, não uma ferramenta carregada.

```bash
# instalar (escolha o seu sistema)
brew install gh              # macOS
sudo apt install gh          # Debian/Ubuntu
winget install GitHub.cli    # Windows

# autenticar (guarda o token no sistema, não em arquivo)
gh auth login

# conferir
gh auth status
```

Depois disso o Claude pode usar, dentro do que você permitir em `allowed-tools`:

```bash
gh issue create --title "..." --body "..."
gh issue list --state open
gh pr create --fill
gh pr view 42 --json title,body
gh run list --limit 5          # status do CI
```

Em `.spec/profile.md`, marque `GitHub: gh-cli`.

## GitHub MCP (só se precisar)

Vale se você usa recursos que a CLI não cobre bem, como navegar Projects ou fazer buscas
cruzadas entre repositórios. Custa alguns milhares de tokens por sessão.

```bash
claude mcp add-json github '{
  "type": "http",
  "url": "https://api.githubcopilot.com/mcp",
  "headers": { "Authorization": "Bearer SEU_TOKEN" }
}'

claude mcp list
```

Token em https://github.com/settings/personal-access-tokens/new, escopos `repo`,
`read:org` e `workflow`, validade de 90 dias.

## Notion, Linear, Figma e outros

Mesma lógica: ligue quando for usar.

O padrão deste fluxo é **desligado**. Ligue na sessão em que for usar, desligue depois:

```bash
claude mcp list
claude mcp remove <nome>
```

Se você precisa manter vários ligados, confira com `/context` quanto cada um custa na sua versão.

## Como saber se está caro

```bash
./scripts/ctx-budget.sh
```

Ou pergunte ao Claude, no `/prefs`, por que as sessões estão caras. Se o prefixo fixo passou de 5.000 tokens, olhe primeiro
os arquivos que ele lista.
