# 2. Comandos

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto.

## Fluxo principal

```
/start → /spec → /plan → /task → /review → /close
```

Cada comando é uma **skill**: uma pasta em `.claude/skills/<nome>/` com um `SKILL.md`. No
Claude Code você chama com `/nome`; no Codex, com `$nome`. É o mesmo arquivo para os dois.

O menu tem só estes comandos e `/fix`, `/prefs` e `/security`. O resto você pede com as suas palavras.

## Referência

| Comando | Quando usar | Modelo | O que esperar |
|---|---|---|---|
| `/start` | abrir qualquer sessão | sessão | 8 linhas: onde você parou e o próximo passo; na primeira vez, configura o projeto |
| `/spec` | funcionalidade nova | Opus | entrevista, depois requisitos numerados e cenários de aceite para aprovar; oferece resolver pontos em aberto |
| `/plan` | spec aprovado | Opus | desenho da solução, estratégia de teste, depois tasks; no fim, confere se tudo concorda |
| `/task` | implementar | sessão | pega uma task, você libera, ele implementa e testa |
| `/fix` | bug fora do fluxo | Opus | localiza, propõe, corrige o mínimo |
| `/review` | task terminada | Opus | revisão por um agente que não implementou |
| `/review --deep` | dinheiro, login, permissão, dado pessoal, integração | Opus | revisão + auditores de segurança em paralelo |
| `/close` | fim de sessão | sessão | salva estado, poda histórico, faz o commit depois do seu sim |
| `/close --full` | fim de feature, ou a cada 5 sessões | sessão | acima + reconcilia spec e documentação |
| `/security --quick` | antes de push | Opus | só segredo vazado |
| `/security --area X` | auditar uma área (AUTH, ACC, API, WEB, NET, DATA, INT) | Opus | veredito por controle |
| `/security` | auditar o projeto, inclusive código antigo | Opus | scanners + controles das áreas presentes |
| `/security --deploy` | antes de subir para produção | Opus | checklist completo com veredito por item |
| `/prefs` | mudar configuração, ou sessões ficando caras | sessão | aplica a mudança: push, quem escreve o código, modos, idioma |
| `/prefs previous` | trazer as suas regras antigas para o fluxo | sessão | lê `_previous-flow/` e mostra cada parte antes de gravar |

### Sem comando

Oito skills não estão no menu. O agente as usa na etapa certa, ou quando você pede. Digitar o nome
delas com barra não funciona no Claude Code.

| Skill | Quando o agente usa | Como pedir |
|---|---|---|
| `setup` | no primeiro `/start`; no `/prefs`, para refazer a configuração | "configure o projeto de novo" |
| `clarify` | oferecida no fim do `/spec` | "procure pontos em aberto na spec" |
| `analyze` | no fim do `/plan` | "confira se a spec e o plano ainda concordam" |
| `verify` | antes de dizer que algo está pronto | "rode os testes" |
| `adr` | oferecida no `/plan` e no `/task` | "registre esta decisão" |
| `budget` | no `/prefs` | "por que as sessões estão caras?" |
| `docs` | só quando você pede | "gere o README", "desenhe o banco" |
| `handoff` | só quando você pede | "passe a task 007-02 para o Codex" (guia 05) |

`docs`, `adr` e `handoff` só gravam arquivo se você pediu ou aceitou. No Codex, os nomes continuam
funcionando, com `$`: `$verify`, `$analyze`.

**Vindo da 4.2 ou anterior:** esses nomes eram comandos até a 4.2. A atualização mostra o que usar no lugar.

## O que cada um faz de diferente

### `/spec`

Lê `.spec/product.md` antes de perguntar — não pergunta o que já está escrito lá. Se a
feature contradiz o escopo do produto, ele diz isso antes de continuar.

Pergunta **sempre** sobre requisitos não funcionais — tempo de resposta, volume, uso
simultâneo, conformidade. "Nenhum" é resposta aceita sem insistência, e é a mais comum.
Ela existe porque requisito não funcional não vira código: descobrir depois que precisava
aguentar 100 mil usuários é reescrita, não ajuste.

Também lê e atualiza `.spec/domain.md`, o glossário do projeto.

Se o domínio for novo, oferece uma entrevista mais funda (atores, eventos, o que dá errado).
Oferece uma vez.

Trabalha em **uma feature por vez**, em `.spec/features/NNN-nome/`. Isso é o que
faz o custo de contexto crescer com o tamanho da feature e não do projeto.

Os requisitos saem em formato EARS, com ID:

> `REQ-014` — QUANDO o e-mail é inválido, O SISTEMA DEVE responder 422 identificando o campo.

Parece burocrático e resolve um problema real: um requisito assim é testável. "O sistema
deve validar e-mails" não é.

Ele consulta `references/` listando os nomes dos arquivos e pergunta antes de abrir
qualquer coisa. Coloque wireframes e regras de negócio lá antes de rodar.

### Consistência: `analyze`

Portão entre planejar e implementar. Nove checagens objetivas: todo REQ e NFR virou task,
toda task cita requisito, todo componente do plano foi tasqueado, nada contradiz a
constituição, todo requisito tem verificação nomeada, a feature é coerente com o produto,
não há decisão pendente, **nenhum requisito usa linguagem vaga** ("rápido", "adequado") e
**todo requisito tem nível de teste decidido** no plano.

As duas últimas são novas na 3.5. A de linguagem vaga é a ideia do `/checklist` do spec-kit
do GitHub — testar o texto do requisito antes de testar o código — sem criar mais um
comando.

Roda sozinha no fim do `/plan`. Se você mexeu no spec depois, peça de novo.

Relatório vazio é bom relatório — ele não inventa achado para parecer útil.

### Decisões e documentação: `adr` e `docs`

Ver guia 07. Em resumo: `adr` registra decisão que **some** se não for capturada na hora
(as alternativas rejeitadas nunca aparecem no código). `docs` gera o que é **projeção**
do que já existe, sob demanda, com carimbo de data.

#### Modo rápido: `/spec --quick`

Para mudança média: até cinco requisitos, sem pagamento, login, permissão, dado pessoal nem decisão
de arquitetura. Escreve um só arquivo, com requisitos, fora de escopo, decisões e tarefas, e pede
**uma aprovação**. Depois dela, tudo é implementado, com o teste antes do código, verificado e
revisado sem outra parada. Só para se surgir uma decisão que o arquivo não cobre. Se a mudança não
cabe, diz o motivo e indica o fluxo completo.

`/spec --quick NNN` retoma uma que foi interrompida. Commit e push seguem como no resto do fluxo.

### Pontos em aberto: `clarify`

Inspirada no comando de mesmo nome do spec-kit. O `/spec` a oferece no fim, antes do `/plan`, e ela
é opcional.

A diferença: a entrevista do `/spec` pergunta o que você sabe que quer. A `clarify` varre
o spec por categorias (permissão, dados, estados, erros, números, integrações, termos) atrás
do que **ninguém pensou em dizer** — e que o `/plan` vai precisar decidir de qualquer jeito.
Se ninguém decidir, o agente decide sozinho no meio do `/task`, em silêncio.

Faz no máximo cinco perguntas, uma por vez, cada uma com uma recomendação. Grava a resposta
no spec **na hora**, numa seção "Esclarecimentos", e já aplica no requisito afetado.

### `/plan`

Discute antes de escrever. Se ele já sair gravando arquivo sem conversar, algo está errado.

Para entender o código existente, ele dispara o subagente `explorer`, que varre o
repositório por fora e devolve um resumo. É por isso que `/plan` não fica caro mesmo
em projeto grande.

### `/task`

Funde o que na v2 eram `/next-task` e `/implement`. Ele lê **só** os requisitos citados
pela task, não o spec inteiro.

Se ele parar no meio e perguntar algo, isso é o comportamento correto, não uma falha:
significa que apareceu uma decisão que o plano não cobria.

### `/review`

O revisor roda em contexto isolado e não viu você implementar. Isso é intencional: quem
acabou de escrever um código defende o próprio código, e isso vale para qualquer modelo.

Ele lista as áreas de segurança tocadas e recomenda o `--deep` quando há login, permissão,
dinheiro, dado pessoal ou integração. O `--deep` acrescenta até três subagentes
`security-auditor`, cada um com um grupo de controles, e custa várias vezes mais. Ver guia 06.

### `/prefs` e o primeiro `/start`

Configuração é feita conversando, nunca editando arquivo à mão. A primeira, no `/start`, também escreve
o `.spec/product.md`, entrevistando você — e num projeto que já tem features, ela oferece
ler os specs e propor um rascunho para você corrigir, marcando com `[CONFIRMAR]` tudo que
deduziu. Ela roda sozinha
no primeiro `/start` de um projeto novo — detecta o que der (stack, Git, `gh`),
pergunta o resto e **aplica**.

`/prefs` é o mesmo para mudar depois. Dizer "agora somos três no projeto" faz ele marcar
o modo equipe, criar o `SESSION.local.md`, ajustar o `.gitignore`, podar o `state.md`,
criar o `CODEOWNERS` e listar o que você precisa configurar no GitHub.

**O que é seu e o que é do projeto.** Push pelo agente, quem escreve o código, modo didático e dados da
sua máquina são escolhas de cada pessoa. O `/prefs` as grava em `.spec/profile.local.md`, fora do
Git, e diz que a mudança é só para você. Solo ou equipe, multi-agente e idioma são do projeto. Para
mudar o padrão para todos, diga isso.

**Vindo de uma versão anterior à 4.3?** As suas escolhas ainda estão no perfil do projeto. A atualização as
lista, e o `/prefs` pergunta se cada uma é só sua ou da equipe.

**Push.** De fábrica, o agente pergunta antes de cada um. Se você proibir, a regra vai para
`.claude/settings.local.json`, fora do Git, e o agente só deixa o comando pronto. Se o
`.claude/settings.json` do projeto proíbe o push, isso vale para todos, e só sai com um pedido explícito.

### `/close`

O padrão é barato de propósito. Ele reescreve `.spec/state.md` inteiro respeitando o teto
de 40 linhas e joga o resto no archive.

Use `--full` no fim de uma feature. Aí ele confere requisito por requisito e atualiza a
documentação.

### Sessões caras: `budget`

Pergunte no `/prefs` por que as sessões estão caras. Ela roda `scripts/ctx-budget.sh` e mostra quanto o projeto custa antes de você digitar nada.
Abaixo de 5.000 tokens é saudável. Acima de 15.000, alguma coisa cresceu que não devia.

## Cabeçalho das skills: quem pode o quê

Cada skill declara no cabeçalho (o bloco entre `---`) modelo e ferramentas. O `/review`, resumido:

```yaml
model: opus
allowed-tools: Read, Glob, Grep, Bash(git diff *), Bash(./scripts/req-trace.sh *)
disallowed-tools: Edit, Write, NotebookEdit
```

São campos diferentes, e a v3.4 confundia dois deles:

| Campo | O que faz de verdade |
|---|---|
| `allowed-tools` | **pré-aprova**: essas ferramentas rodam sem te pedir permissão. As outras continuam disponíveis, só que pedindo. |
| `disallowed-tools` | **bloqueia**: até o fim da resposta, chamar essas ferramentas é negado, também para a skill que chamou esta. |
| `disable-model-invocation: true` | só **você** dispara a skill, digitando `/nome`. O modelo não a chama sozinho, e a descrição dela não ocupa contexto. |
| `user-invocable: false` | só **o agente** chama a skill. Ela sai do menu, e o nome dela não funciona digitado. |

A v3.4 dizia que a `verify` "não consegue editar arquivo nem que queira" por causa do
`allowed-tools`. Não era verdade: aquele campo só dispensava a pergunta de permissão. Quem
de fato tranca é o `disallowed-tools`, que `/review` e `/security` usam para negar edição.
O `/start` também deixou de usá-lo na 4.3, porque pode chamar a `setup`, que grava.
A `verify`, a `analyze` e a `budget` não o usam desde a 4.3: o `/plan` e o `/fix` ainda precisam gravar
depois de chamá-las. Nelas, uma edição segue as permissões normais.

**Quais skills o modelo pode chamar sozinho:** as oito fora do menu e a `security`. As outras oito do menu
exigem que você digite o comando. Quando uma skill chama outra, o Claude Code pode pedir permissão: só
`analyze`, `budget` e `verify`, que não editam arquivo, rodam sem perguntar. É o que garante a regra "nunca avance de fase sem o usuário pedir".

## Personalizando

As skills são pastas em `.claude/skills/`. Edite o `SKILL.md` à vontade: o cabeçalho
controla modelo e ferramentas; o resto é a instrução, em inglês nos dois idiomas de instalação. Material de apoio de uma
skill fica em `references/` dentro da pasta dela e só é lido quando a skill precisa.

Arquivos em `.claude/commands/` (formato da v3.4) ainda funcionam no Claude Code, mas não
no Codex e não aceitam pasta de apoio — por isso o fluxo migrou para skills.
