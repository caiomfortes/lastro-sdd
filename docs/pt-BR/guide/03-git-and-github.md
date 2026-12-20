# 3. Git e GitHub

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## Os termos, sem rodeio

**Repositório** — sua pasta de projeto com o histórico versionado dentro. Criado com
`git init`.

**Commit** — um ponto salvo do histórico. Tem mensagem, autor e data. Você pode voltar a
qualquer commit.

**Branch** — uma linha de trabalho paralela. A `main` é a versão boa; você cria uma branch
para mexer sem quebrar a main.

**Merge** — juntar uma branch de volta na main.

**Diff** — a diferença entre duas versões, linha por linha. Quando o Claude "lê o diff",
ele lê só o que mudou, não os arquivos inteiros. É barato e é por isso que revisão custa
pouco.

**Rebase** — atualizar sua branch com o que entrou na main enquanto você trabalhava.
Deixa o histórico linear, sem commits de merge no meio.

**Remote / origin** — o repositório na nuvem (o GitHub). `origin` é o apelido padrão dele.

**Push / pull** — enviar seus commits para o remote / trazer os de lá.

**PR (pull request)** — pedido de merge feito pelo GitHub, com espaço para revisão antes
de juntar.

**Worktree** — uma segunda pasta ligada ao mesmo repositório, parada em outra branch.
Só importa se você for usar duas IAs ao mesmo tempo. Ver guia 05.

## O ciclo de uma task

```bash
# 1. partir da main atualizada
git checkout main
git pull

# 2. criar a branch da task
git checkout -b task/007-02-endpoint-download

# 3. ... o Claude implementa ...

# 4. conferir o que mudou antes de salvar
git status
git diff

# 5. salvar
git add .
git commit -m "feat: endpoint de download com token expirável

Atende REQ-002, REQ-003, REQ-005."

# 6. atualizar com a main e enviar
git rebase origin/main
git push -u origin task/007-02-endpoint-download

# 7. abrir o PR
gh pr create --fill
```

O `/task` e o `/close` montam esse bloco para você colar. **Você executa, não a IA.**
É proposital: comando de Git errado é caro de desfazer.

## Convenções deste fluxo

**Branches**

| Prefixo | Para |
|---|---|
| `task/NNN-NN-descricao` | task do board |
| `fix/descricao` | correção fora do fluxo |
| `spec/NNN-nome` | trabalho só de spec, sem código |

**Mensagens de commit** — prefixo do tipo, e o REQ atendido no corpo:

```
feat: exportação de agendamentos em CSV
fix: link de download aceitava token expirado
docs: contrato do endpoint de exportação
chore: atualiza dependências
```

Tipos: `feat`, `fix`, `docs`, `test`, `refactor`, `chore`.

## GitHub

### Configuração

```bash
gh auth login       # uma vez por máquina
gh auth status      # conferir
```

Em `.spec/profile.md`, marque `GitHub: gh-cli`.

Prefira a CLI ao MCP do GitHub: a CLI não ocupa nada do contexto, o MCP carrega o schema
de todas as ferramentas em toda sessão. Detalhes no guia 08.

### O que vem no pacote

**`.github/ISSUE_TEMPLATE/task.md`** — template de issue com a tabela de REQs. Toda task
deve citar pelo menos um requisito; se não cita, o spec está incompleto.

**`.github/pull_request_template.md`** — template de PR, também com a tabela de REQs e o
teste que prova cada um. É a linha que amarra spec e código.

**`.github/workflows/ci.yml`** — roda `./scripts/verify.sh` a cada push e a cada PR.

Esse último é o mais importante do pacote. Sem ele, "está verde" é uma afirmação da mesma
IA que escreveu o código. Com ele, é um fato conferido por uma máquina que não tem
interesse em te agradar. **Abra o arquivo e descomente o bloco da sua stack** antes de
usar, senão o job não instala nada.

### IDs alinhados

Quando o GitHub está ativo, o `/plan` anota o número da issue ao lado do ID da task:

```
007-02 · #42
```

E aí tudo fala a mesma língua: task `007-02`, issue `#42`, branch `task/007-02-...`,
PR com `closes #42` na descrição. O GitHub fecha a issue sozinho no merge, sem workflow
extra para isso.

### O que eu tirei da v2

Os workflows `auto-label.yml` e `close-issue-on-merge.yml` saíram. O primeiro era
cosmético; o segundo fazia o que o próprio GitHub já faz com `closes #N`. Se você usava o
Projects e quer o movimento automático de cartão de volta, dá para recuperar o arquivo do
pacote antigo.

## Quando algo dá errado

```bash
git status                    # sempre o primeiro comando
git diff                      # o que mudou e ainda não foi salvo
git log --oneline -10         # últimos commits
git restore <arquivo>         # descarta alteração não commitada
git reset --soft HEAD~1       # desfaz o último commit, mantém as alterações
git stash                     # guarda o trabalho de lado temporariamente
```

Em dúvida, rode `git status` e cole a saída no Claude antes de executar qualquer coisa
que mude o histórico.
