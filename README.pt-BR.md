# Lastro SDD

[English](README.md) · **Português**

Um fluxo de trabalho para programar com **Claude Code** e **Codex** em que primeiro se escreve o que o sistema
deve fazer, e só depois o agente programa. SDD é a sigla de *Spec-Driven Development*, desenvolvimento guiado por
especificação.

[![Conferir](https://github.com/caiomfortes/lastro-sdd/actions/workflows/conferir.yml/badge.svg)](https://github.com/caiomfortes/lastro-sdd/actions/workflows/conferir.yml)
· Versão 4.3.0 · [Licença Apache 2.0](LICENSE) · [O que mudou](CHANGELOG.pt-BR.md)

![Tela do tutorial que acompanha o fluxo, com o ciclo de uma feature](docs/images/tutorial-pt-BR.png)

## O problema

Quando se pede código direto ao agente, o combinado fica na conversa. Dias depois, ninguém sabe o que foi
decidido, o que foi testado e o que o agente resolveu por conta própria.

Neste fluxo, o trabalho é dividido em etapas. Cada etapa é um comando, que grava o resultado em arquivos do
projeto e para. Você aprova e decide quando seguir.

## Como funciona

```mermaid
flowchart LR
    start["/start<br/>abre a sessão"] --> spec["/spec<br/>o que fazer"]
    spec --> plan["/plan<br/>como fazer"]
    plan --> task["/task<br/>teste e código"]
    task --> review["/review<br/>revisão isolada"]
    review -->|próxima task| task
    review --> close["/close<br/>salva o estado"]
```

| Comando | O agente faz | Você decide |
|---|---|---|
| `/start` | resume onde o trabalho parou; na primeira vez, configura o projeto | o que fazer hoje |
| `/spec` | entrevista você e escreve requisitos numerados | se os requisitos estão certos |
| `/spec --quick` | mudança média: um arquivo, depois implementa e revisa tudo | uma aprovação |
| `/plan` | desenha a solução e divide em tasks | se o plano faz sentido |
| `/task` | escreve o teste, vê falhar, implementa e verifica | liberar a task |
| `/review` | revisa em outro contexto, sem ver a conversa | o que corrigir |
| `/close` | grava o estado para a próxima sessão | — |

O menu tem mais três: `/fix`, para bugs; `/security`, para auditorias; e `/prefs`, para as suas preferências. O resto, como rodar os
testes, registrar uma decisão ou gerar documentação, você pede com as suas palavras:
[guia de comandos](docs/pt-BR/guide/02-commands.md).

### Do pedido ao teste

Cada requisito recebe um número, que se repete na task, no teste e no commit:

```
.spec/features/007-clientes/spec.md   REQ-014  QUANDO o e-mail é inválido, O SISTEMA DEVE responder 422
tests/test_clientes.py                def test_f007_req_014_rejeita_email_invalido():
```

Um comando mostra o que ficou sem teste:

```
$ ./scripts/req-trace.sh 007
   ok     REQ-013  ./tests/test_clientes.py
   FALTA  REQ-014  sem teste citando F007-REQ-014

RESULTADO: 1/2 requisitos com teste citando o ID.
```

## Instalar

| A sua situação | O que fazer |
|---|---|
| Entrei num projeto que já usa o Lastro (existe `.claude/skills/start` na pasta) | nada a instalar: abra o `claude` na pasta do projeto e digite `/start` |
| Vou criar um projeto novo | crie a pasta, execute `git init` nela, instale como abaixo e digite `/start` |
| Tenho um projeto em andamento, sem o Lastro | faça o commit do que estiver pendente, instale como abaixo e digite `/prefs` |

**Necessário:** Git, Bash e [Claude Code](https://code.claude.com/docs) ou Codex. No Windows, use o WSL.

```bash
git clone --depth 1 https://github.com/caiomfortes/lastro-sdd.git
./lastro-sdd/install.sh [PASTA-DO-PROJETO] --lang pt-BR
cd [PASTA-DO-PROJETO] && claude
```

Troque `[PASTA-DO-PROJETO]`, inclusive os colchetes, pelo caminho da pasta do seu projeto, como `~/projetos/loja`. O resto é digitado igual.

`--lang pt-BR` instala em português os modelos, o tutorial e as mensagens dos scripts. Sem ele, ficam em inglês. O agente
conversa no idioma que você usar. As instruções internas dos comandos são em inglês nos dois casos.

Na sessão, digite `/start` num projeto novo, ou `/prefs` num projeto em andamento. Ele detecta a linguagem, faz algumas perguntas e configura o resto.

Se já houver um arquivo com o mesmo
nome, como um `CLAUDE.md`, o instalador pergunta quais substituir. **Nada é apagado**: os originais ficam em `_previous-flow/`, e o `/prefs previous` traz de volta as suas regras.

**O projeto já tem um fluxo mais antigo, em `.claude/commands`?** Faça o commit antes, instale e digite `/prefs`. O agente mostra a
lista de arquivos antigos, guarda-os em `_previous-flow/` com a sua aprovação e leva as suas regras, comandos e passos de CI para os novos.

No Codex, os comandos usam cifrão: `$start`, `$spec`, `$task`.

## O que entra no projeto

| Caminho | Conteúdo |
|---|---|
| `AGENTS.md`, `CLAUDE.md` | regras lidas pelo agente em toda sessão |
| `.claude/` | 9 comandos, 8 skills que o agente usa sozinho, 5 subagentes e as permissões |
| `.spec/` | produto, requisitos, planos, tasks e estado |
| `scripts/` | verificação, rastreio de requisitos, segurança e custo de contexto |
| `.github/` | CI, modelo de PR e de issue |
| `docs/lastro/` | tutorial para quem chega ao projeto; abra o `index.html` no navegador |

## Decisões de projeto

- **O custo fixo é limitado.** O que o agente carrega em toda sessão tem teto de linhas, cerca de 1.500 tokens ao
  todo. O histórico fica em arquivos que ele não lê sozinho. Assim, a sessão não encarece conforme o projeto cresce.
- **Teste antes do código.** Um teste escrito depois tende a descrever o que o código faz, e não o que foi pedido.
- **Quem implementa não revisa.** O `/review` roda em subagente sem acesso à conversa.
- **O mais arriscado é bloqueado por configuração.** No Claude Code, o agente não lê `.env` com a ferramenta de
  leitura e pede a sua aprovação antes de cada commit e de cada push. No `/prefs`, cada pessoa pode proibir o push só para si, fora do Git. Uma instrução pode ser esquecida pelo modelo; uma permissão, não.
- **Segurança com critérios escritos.** O `/review --deep` e o `/security` seguem 90 controles, com referência ao
  OWASP ASVS 5.0: login, autorização, endpoints, navegador, HTTPS, dados e integrações.

## Linguagens

A verificação reconhece Python, Node, Go, Rust, Ruby, PHP, Java, Swift e Elixir. Para outras, indique os comandos em
`.spec/verify.local.sh`.

## Limitações

- Um requisito errado, se aprovado, resulta em código errado, ainda que testado.
- As etapas de spec e plano dão trabalho. Para correções pequenas, use `/fix`.
- O `req-trace.sh` confere se existe um teste que cita o requisito, não se o teste é bom.
- A revisão de segurança não substitui um teste de invasão.
- No Codex, as permissões do Claude Code não se aplicam; valem as instruções, as proteções dele e o CI.

## Documentação

| Para | Abra |
|---|---|
| entender o fluxo | tutorial: `i18n/pt-BR/kit/docs/lastro/index.html`, no navegador |
| usar pela primeira vez | [primeiros passos](docs/pt-BR/guide/01-getting-started.md) |
| consultar um assunto | [guia completo](docs/pt-BR/guide/README.md) |
| propor uma mudança | [CONTRIBUTING.md](CONTRIBUTING.md), em inglês; issues e PRs podem ser em português |

## Edição Pro

O mesmo fluxo, instalado como plugin do Claude Code em vez de copiado para cada projeto. Acrescenta o comando `sdd` para preparar, conferir
e atualizar projetos, conferências automáticas de escopo, pacotes inexistentes e conclusão sem teste, trabalho em equipe com Issues do
GitHub, regras da organização compartilhadas entre projetos, ação de CI, teste de mutação e painel. Pagamento único, com todas as versões
futuras: [Lastro SDD Pro](https://9168415020520.gumroad.com/l/lastro-sdd-pro).

## Licença

[Apache 2.0](LICENSE). Feito por [Caio Fortes](https://github.com/caiomfortes).
