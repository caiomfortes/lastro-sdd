# Perfil do projeto

> Preenchido uma vez no `/start`. Ajustável por `/prefs`.
> Substitui a redetecção de ambiente a cada sessão — detectar custa tokens toda vez.

## Identidade

- **Fluxo:** Lastro SDD Lite 4.1.1
- **Projeto:** —
- **O que é:** _(uma frase)_
- **Plataforma:** _(web | mobile | desktop | cli | api | lib | embarcado | dados | outro)_
- **Stack:** —

## Comandos canônicos

> `scripts/verify.sh` usa estes. Preencha o que existir; deixe vazio o que não se aplica.

| Papel | Comando |
|---|---|
| Instalar | — |
| Rodar | — |
| Testes | — |
| Lint | — |
| Tipos | — |
| Build | — |

## Pré-condições de ambiente

> Uma linha por checagem. Ex.: `venv ativo: python -c "import sys;print(sys.prefix)" contém .venv`

- —

## Convenções específicas da stack

> Só o que difere do AGENTS.md. Vazio é uma resposta válida e barata.

- —

## Ferramentas

- **Git:** _(sim | não)_ — branches: `task/NNN-nome`
- **GitHub:** _(off | gh-cli | mcp)_ — prefira `gh-cli`: custo zero de schema no contexto
- **MCPs ligados por padrão:** _(nenhum recomendado — ligue por sessão quando for usar)_

## Modos

> Preenchidos pelo `/setup`. Para mudar, use `/prefs` — ele faz o trabalho, não só edita
> a linha. Trocar de solo para equipe cria arquivos e reorganiza o estado.

| Modo | Valor | O que muda |
|---|---|---|
| Colaboração | `solo` | `equipe` cria `SESSION.local.md`, `CODEOWNERS` e poda o `state.md` |
| Multi-agente | `off` | `on` ativa `/handoff` e a tabela de agentes abaixo |
| Didático | `off` | `on` acrescenta "termos novos" e roteiro de teste ao fim de cada task |

## Agentes colaboradores

| Agente | Papel | Escopo (arquivos/diretórios) |
|---|---|---|
| Claude Code | spec, arquitetura, revisão | — |
| — | — | — |
