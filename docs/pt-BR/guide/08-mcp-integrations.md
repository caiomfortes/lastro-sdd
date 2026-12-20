# Integrações externas

> Leitura humana. Configure uma vez por máquina.
> **Nunca coloque chave de API em arquivo que vai para o Git.**

## A regra que importa

Cada servidor MCP conectado carrega o **schema completo de todas as suas ferramentas**
em toda sessão, usado ou não. Três ou quatro servidores somam algo entre 25.000 e 70.000
tokens por sessão, silenciosamente, antes de você digitar qualquer coisa.

Por isso a recomendação deste fluxo mudou em relação à v2: **use `gh` CLI para GitHub e
mantenha MCP como exceção.**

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

Mesma lógica: úteis, e caros se ficarem ligados o tempo todo.

O padrão deste fluxo é **desligado**. Ligue na sessão em que for usar, desligue depois:

```bash
claude mcp list
claude mcp remove <nome>
```

Se você precisa manter vários ligados: as versões atuais do Claude Code já adiam o
carregamento do schema das ferramentas MCP até elas serem necessárias (*tool search*). Por
isso a 3.5 tirou o `ENABLE_TOOL_SEARCH` do `settings.json` — ele virou comportamento padrão.
Confira com `/context` quanto cada servidor está custando na sua versão. Não é de graça, mas
é bem mais barato que carregar tudo sempre.

## Como saber se está caro

```bash
./scripts/ctx-budget.sh
```

Ou `/budget` dentro do Claude. Se o prefixo fixo passou de 5.000 tokens, o suspeito
número um é um MCP ligado sem uso.
