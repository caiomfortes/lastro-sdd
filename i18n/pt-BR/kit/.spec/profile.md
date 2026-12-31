# Perfil do projeto

> Preenchido uma vez no `/start`. Ajustável por `/prefs`.
> Substitui a redetecção de ambiente a cada sessão — detectar custa tokens toda vez.

## Identidade

- **Fluxo:** Lastro SDD Lite 4.3.0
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

> Só se os testes ficam numa pasta cujo nome não diz isso. Ex.: `qa`, `tools/confere.py`

- **Pastas de teste:** —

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

> Preenchidos no primeiro `/start`. Para mudar, use `/prefs` — ele faz o trabalho, não só edita
> a linha. Trocar de solo para equipe cria arquivos e reorganiza o estado.

| Modo | Valor | O que muda |
|---|---|---|
| Colaboração | `solo` | `equipe` cria `SESSION.local.md`, `CODEOWNERS` e poda o `state.md` |
| Multi-agente | `off` | `on` ativa a skill `handoff` e a tabela de agentes abaixo |
| Didático | `off` | `on` acrescenta "termos novos" e roteiro de teste ao fim de cada task |
| Escrita do código | `sessão` | `sonnet` ou `opus` faz o `/task` passar a escrita a um subagente nesse modelo |
| Push | `aprovação` | `aprovação` deixa o agente fazer commit e push, perguntando a cada vez; `proibido` deixa o push para a pessoa |

## Agentes colaboradores

| Agente | Papel | Escopo (arquivos/diretórios) |
|---|---|---|
| Claude Code | spec, arquitetura, revisão | — |
| — | — | — |
