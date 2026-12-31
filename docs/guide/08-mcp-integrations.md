# 8. MCP integrations

> Configure once per machine. **Never put an API key in a file that goes to Git.**

## Cost

Current versions of Claude Code load only the names of the tools until they are used. An idle server costs little; disconnecting it still
helps, but it is not the biggest saving (guide 04). Check the cost in your version with `/context`.

This flow's recommendation: **use the `gh` CLI for GitHub and keep MCP as an exception.**

## GitHub through the `gh` CLI (recommended)

It is a terminal command, not a loaded tool: it uses no context.

```bash
# install (choose your system)
brew install gh              # macOS
sudo apt install gh          # Debian/Ubuntu
winget install GitHub.cli    # Windows

gh auth login                # stores the token in the system, not in a file
gh auth status
```

Claude can then use, within what you allow:

```bash
gh issue create --title "..." --body "..."
gh issue list --state open
gh pr create --fill
gh pr view 42 --json title,body
gh run list --limit 5          # CI status
```

In `.spec/profile.md`, set `GitHub: gh-cli`.

## GitHub MCP server (only if needed)

Useful for what the CLI does not cover well, such as navigating Projects or searching across repositories.

```bash
claude mcp add-json github '{
  "type": "http",
  "url": "https://api.githubcopilot.com/mcp",
  "headers": { "Authorization": "Bearer YOUR_TOKEN" }
}'

claude mcp list
```

Create the token at https://github.com/settings/personal-access-tokens/new, with the minimum permissions and an expiry date.

## Notion, Linear, Figma and others

Connect them in the session in which you will use them and disconnect them later:

```bash
claude mcp list
claude mcp remove <name>
```

## How to know whether it is expensive

```bash
./scripts/ctx-budget.sh
```

Or ask Claude, in `/prefs`, why the sessions are expensive. If the fixed prefix is above 5,000 tokens, look first at the files it lists.
