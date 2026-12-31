# 1. Primeiros passos

> **Leitura humana.** Esta pasta fica no repositório do Lastro SDD e **não** é copiada para
> o seu projeto — por isso não custa nada no contexto do agente.

## O que é este fluxo

Spec-Driven Development: você escreve o que o programa deve fazer **antes** de escrever
código, em um formato que a IA e você conseguem verificar depois. O código vira
consequência do spec, não o contrário.

Três coisas o separam de simplesmente conversar com a IA:

1. O que foi decidido fica em arquivo versionado, não na conversa. Conversa some.
2. Cada requisito tem ID e teste. "Está pronto?" vira um comando, não uma opinião.
3. O custo de contexto tem teto. A sessão não fica cara conforme o projeto cresce.

Tutorial navegável: `docs/lastro/index.html` (em `kit/`, ou no seu projeto depois
de instalar).

## Instalação

| A sua situação | O que fazer |
|---|---|
| Entrei num projeto que já usa o Lastro (existe `.claude/skills/start` na pasta) | nada a instalar: abra o `claude` na pasta do projeto e digite `/start` |
| Vou criar um projeto novo | crie a pasta, execute `git init` nela, instale como abaixo e digite `/start` |
| Tenho um projeto em andamento, sem o Lastro | faça o commit do que estiver pendente, instale como abaixo e digite `/prefs` |

```bash
# 1. baixe e instale dentro do seu projeto (novo ou existente)
git clone --depth 1 https://github.com/caiomfortes/lastro-sdd.git
./lastro-sdd/install.sh [PASTA-DO-PROJETO] --lang pt-BR
cd [PASTA-DO-PROJETO]

# 2. abra o Claude Code em Opus, para a configuração e a primeira spec
claude --model opus

# 3. primeira sessão
/start
```

Troque `[PASTA-DO-PROJETO]`, inclusive os colchetes, pelo caminho da pasta do seu projeto, como `~/projetos/loja`. O resto é digitado igual.

Se o projeto já tem um arquivo com o mesmo nome, como um `CLAUDE.md`, o instalador pergunta quais
substituir. Os originais ficam em `_previous-flow/`, e o `/prefs previous` traz de volta as suas regras.
Os que você mantiver recebem a versão do fluxo ao lado, como `.sdd-new`. O `.gitignore` recebe só as
linhas que faltam.

O idioma fica em `.spec/lang`. Sem `--lang pt-BR`, os arquivos são instalados em inglês. Para trocar depois, use `/prefs`.

Usa o Codex também? Nada a fazer: o instalador cria `.agents/skills`, um atalho para
`.claude/skills`, e é por ali que o Codex enxerga os mesmos comandos (`$spec`, `$task`…).

No primeiro `/start` de um projeto novo, a configuração roda automaticamente. Ela olha o
repositório, detecta o que der sozinho, pergunta o resto numa rodada só e **configura**.
Você nunca precisa editar `.spec/profile.md` à mão — nem agora, nem depois: para mudar
qualquer coisa, é `/prefs` e uma frase em português.

## Confira a verificação

```bash
./scripts/verify.sh
```

Ele detecta a stack sozinho: Python (pip, uv, poetry, Django), Node (npm, pnpm, yarn, bun),
Go, Rust, Ruby, PHP, Java, Swift e Elixir funcionam sem configuração. A configuração do primeiro `/start` já roda
isso para você, e também liga o bloco da sua stack no CI do GitHub.

Se sair "nenhuma verificação executada", sua stack é incomum ou as ferramentas não estão
instaladas. Preencha a tabela de comandos em `.spec/profile.md` e crie `.spec/verify.local.sh`.

Não siga adiante enquanto isso não estiver verde. É este script que transforma "acho que
está certo" em "está verde". Sem ele, a IA não tem como provar nada e você volta a
confiar na palavra dela.

## Sua primeira feature, do zero

```
/spec quero [descreva a funcionalidade]
```

Ele entrevista, escreve os requisitos em formato verificável e para para você aprovar.

```
/plan
```

Ele desenha a solução, discute com você e quebra em tasks.

```
/task
```

Ele pega a primeira task, você libera, ele implementa e testa.

```
/review
/close
```

Revisa em contexto isolado e fecha a sessão salvando o estado.

Na próxima vez, `/start` te mostra onde parou.

## As três pastas que importam

| Pasta | O que é | Você mexe? |
|---|---|---|
| `.spec/` | specs, tasks, estado do projeto | a IA mantém, você lê |
| `references/` | wireframes, regras de negócio, exemplos | você coloca o material aqui |
| `.tmp/` | logs do `verify.sh` e do `security-scan.sh` | nunca, é descartável e fica fora do Git |

## Erros comuns no começo

**Pular o `/spec` e ir direto para o código.** Funciona nas primeiras horas e cobra depois,
quando ninguém sabe mais por que a decisão foi tomada.

**Task grande demais.** Se não cabe em uma sessão, quebre. Task grande é onde qualquer
modelo, caro ou barato, começa a improvisar.

**Deixar o spec desatualizar.** Spec errado é pior que spec nenhum, porque a IA confia nele.
Use `/close --full` no fim de cada feature para reconciliar.

**Acumular histórico nos arquivos de estado.** O `/close` poda de propósito. Se você
acrescentar coisa à mão em `.spec/state.md`, está pagando aquilo em toda sessão futura.
