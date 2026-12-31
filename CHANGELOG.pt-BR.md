# Changelog

[English](CHANGELOG.md) · **Português**

Cada entrada diz **o que mudou** e **por que** — o motivo é o que permite decidir, daqui a
um ano, se a mudança ainda faz sentido.

---

## 4.3.0

### Novo

**Preferências de cada pessoa, fora do Git.** Push pelo agente, quem escreve o código, modo didático e dados da máquina passam para `.spec/profile.local.md`, e mudam conversando, no `/prefs`. Antes, a escolha de uma pessoa mudava o arquivo
compartilhado e valia para a equipe toda, e caminhos e contas iam para o Git. **Num projeto que já existe, a atualização não move nada:** ela lista o que parece pessoal no `.spec/profile.md`, e o `/prefs` pergunta, item por item, se é só seu ou da equipe. O histórico do Git continua com o que estava lá.

**Preferências nas worktrees.** O Claude Code copia o arquivo pessoal para as worktrees que ele cria, por causa do `.worktreeinclude`. Nas outras, o `/start` avisa e oferece a cópia.

**Avisos sobre arquivos pessoais.** O `verify.sh --check` avisa quando um arquivo pessoal está no Git, quando o Git não o ignora, quando uma preferência tem um valor que não existe e quando a worktree não tem as suas preferências. Nunca reprova por isso.

### Mudado

**Nove comandos no menu, em vez de dezessete.** São os seis do ciclo (`/start`, `/spec`, `/plan`, `/task`, `/review`, `/close`), mais `/fix`, `/security` e `/prefs`. Os outros oito continuam existindo, e o agente os usa na etapa certa ou quando você pede com as suas palavras.
**Os nomes deles não funcionam mais digitados no Claude Code.** No Codex, nada muda. Muitos comandos quase nunca eram usados, e era preciso lembrar deles.

| Antes | Agora |
|---|---|
| `setup`, `budget` | `/prefs` |
| `setup previous` | `/prefs previous` |
| `clarify` | oferecida no fim do `/spec` |
| `analyze` | roda no fim do `/plan` |
| `adr` | oferecida no `/plan` e no `/task`, ou peça |
| `verify`, `docs`, `handoff` | peça com as suas palavras |

As descrições dessas skills passam a entrar no contexto: cerca de 150 tokens a mais por sessão.

**Push com aprovação de fábrica.** Cada pessoa pode proibi-lo só para si, em `.claude/settings.local.json`. No Claude Code, uma proibição no arquivo compartilhado não pode ser afrouxada por um arquivo pessoal, e por isso o padrão antigo obrigava todos.
**A atualização não retira nenhuma proteção:** um projeto que proíbe o push continua proibindo, e a atualização diz como deixar cada pessoa escolher.
`git subtree push` e `gh pr merge` também passam a pedir aprovação, e `git log` ou `git diff` com `--output`, que grava um arquivo.

**Na Lite, os documentos do projeto em `.spec/` nunca são trocados**, nem com `--replace all`. Antes, o perfil preenchido ia para `_previous-flow/`.

**Na Lite, o instalador não substitui um `.claude/settings.json` com outras configurações**, como hooks: a versão do fluxo não as tem, e elas se perderiam. Ele também lista os comandos que deveriam pedir aprovação e ainda não pedem.

**`/fix` e `/plan` conseguem gravar depois da verificação.** As skills `verify` e `analyze` negavam edição até o fim da resposta, também para quem as chamou. O `/start` tinha o mesmo efeito sobre a `setup`.

**Actions do GitHub presas a um commit.** Uma tag pode ser movida por quem a publicou; o commit, não.

### Mudado na Pro

**`sdd push` vale só para você.** Com `--project`, muda a regra da equipe. Sem opção, diz o que vale e de onde vem: organização, projeto ou escolha sua. A proibição da organização vale para todos.

**`sdd help` mais curto.** Mostra os comandos de uso comum; `sdd help --all` mostra todos. Nenhum foi retirado.

## 4.2.1

### Corrigido na Pro

**Comando no fim da frase com o nome certo.** Seguido de ponto, ele aparecia sem o prefixo do plugin: `/security.` em vez de `/sdd:security.`. Acontecia no tutorial e na descrição do subagente `implementer`. O `sdd budget` também citava `/spec` e `/plan` sem o prefixo.

## 4.2.0

### Novo

**Modo rápido para mudanças médias: `/spec --quick`.** Um arquivo só, com requisitos e tarefas, e uma aprovação; depois o Claude implementa com o teste antes, verifica e revisa. Entre o `/fix` e o ciclo completo não havia nada.
Ele recusa pagamento, login, permissão, dado pessoal, decisão de arquitetura e pedidos com mais de cinco requisitos, e indica o ciclo completo.

**Escolha de quem escreve o código do `/task`.** No `/setup` ou no `/prefs`: a própria sessão, ou o subagente novo `implementer`, em Sonnet ou Opus. O padrão é a própria sessão, que custou menos na nossa medição.

**Push com aprovação, se você quiser.** No `/setup` ou no `/prefs`, você pode deixar o agente enviar, perguntando a cada vez. De fábrica, continua proibido. A atualização mantém a sua escolha, também na Lite com `--replace all`, e diz quais proteções a sua configuração ainda não tem.

**Dois avisos na revisão.** `change-check.sh` avisa quando um teste que cita um requisito mudou e o requisito não, e quando a mudança passa de 400 linhas. Um teste ajustado para caber no código esconde o erro.

**Lista de dependências (SBOM) no CI.** Sai em CycloneDX e fica guardada na execução, para saber depois se uma versão com falha estava no projeto.

### Mudado

**Uma sessão, um modelo.** A recomendação agora é abrir em Opus, `claude --model opus`, e não trocar no meio: cada troca relê a conversa sem cache e costuma custar mais do que economiza. O modelo do cabeçalho de um comando vale só
para a primeira resposta. `opusplan` deixa de ser recomendado, porque o plan mode normalmente bloqueia os arquivos que o `/spec` e o `/plan` gravam.

**Modelos dos comandos e subagentes.** Decisão e investigação usam Opus, inclusive `/fix`, `/review`, `/security`, `reviewer` e `security-auditor`; os dois últimos com `effort: high`. `explorer` e `verifier` usam Sonnet. Os demais comandos usam
o modelo da sessão, e nada usa Haiku. As revisões gastam mais tokens.

**O rastreio só conta citação em arquivo de teste.** Antes, um requisito citado num documento ou num comentário podia aparecer como testado. Quando a citação está em outro lugar, a mensagem mostra o arquivo e como declarar a pasta. A
atualização declara sozinha as pastas, ou só os arquivos, que o projeto já usava.

**O `reviewer` procura teste ou CI enfraquecido e código duplicado.** São formas comuns de um agente fazer a verificação passar sem resolver o problema.

**Visual novo do tutorial.** É o mesmo do mapa do projeto: ícones e cores por seção, cartões e passos numerados, nos temas claro e escuro. Os textos não mudaram.

### Corrigido

**`git push`, `git reset --hard` e `git clean` também são proibidos com `git -C pasta`.** Antes, essa forma passava pela proteção. No push, vale qualquer opção antes do comando, como em `git --no-pager push`.

**As ferramentas do CI têm versão fixa e SHA-256 conferido antes de executar.** O opengrep era instalado por um script que podia mudar sem aviso. Os jobs e os downloads também passaram a ter limite de tempo. Na Lite, se você editou o `ci.yml`, acrescente `fetch-depth: 0` ao `actions/checkout`: sem isso, a mudança não pode ser comparada no CI.

**`security-scan.sh --areas` encontra a branch principal com outro nome**, como `develop`. Antes, dizia que nada tinha mudado. Se não encontrar, agora avisa.

## 4.1.6

A Lite não mudou; o número acompanha o da Pro.

## 4.1.5

A Lite não mudou; o número acompanha o da Pro.

## 4.1.4

### Mudado

**“Claude Code e Codex” e “Conferir” no tutorial.** A primeira explica as três formas de uso: só o Claude Code, só o Codex ou os dois juntos, com o passo a passo de cada uma. A segunda explica o que a conferência faz, como
ler o resultado e o que fazer numa falha. Antes, os dois assuntos apareciam só em frases soltas, e o Codex não dizia se era no lugar do Claude Code ou junto.

**Avisos no começo.** A tela “Por onde começar” e as de cada situação lembram que existe a conferência, que nada se atualiza sozinho e onde está o passo a passo do Codex.

## 4.1.3

A Lite não mudou; o número acompanha o da Pro.

## 4.1.2

A Lite não mudou; o número acompanha o da Pro.

## 4.1.1

### Mudado

**Três situações separadas.** As instruções começam pela escolha: entrei num projeto que já usa o Lastro, vou criar um projeto novo ou tenho um projeto em andamento. Cada uma tem os seus passos completos e diz
o que não é necessário. Antes, uma página só reunia tudo, e quem acabava de entrar num projeto podia executar uma instalação à toa.

**O que trocar nos comandos.** Tudo o que a pessoa precisa preencher aparece entre colchetes e em maiúsculas, como `[PASTA-DO-PROJETO]`, com a explicação ao lado. Antes, os exemplos usavam nomes que
pareciam reais, e era fácil copiar o comando sem perceber que faltava trocar.

## 4.1.0

### Novo

**Escolha do que é substituído.** Quando o projeto já tem um arquivo com o mesmo nome, o instalador mostra a lista e você liga ou desliga cada um. O original do que for substituído fica em
`_previous-flow/`, e o `/setup previous` traz de volta o que é do projeto. Antes, o instalador só avisava que não tinha substituído, e juntar as versões ficava por conta da pessoa. Opção sem perguntas:
`--replace all|none|arquivo,arquivo`.

**Dependências vulneráveis no CI.** Um job novo roda o osv-scanner, com versão fixa e hash conferido. Ele avisa, e pode ser configurado para bloquear. O `security-scan.sh --deps` faz o mesmo na
máquina e lista as graves por pacote.

**“Antes de instalar” e “Projeto com outro fluxo” no tutorial.** O que existe, onde digitar cada comando e o que dá para configurar, antes dos comandos de instalação.

## 4.0.0

### Novo

**Inglês e português.** Os modelos, o tutorial, o guia e as mensagens dos scripts existem nos dois idiomas. O inglês é o padrão;
`./install.sh <projeto> --lang pt-BR` instala em português. O idioma fica em `.spec/lang` e pode ser trocado com `/prefs`.
O build recusa uma versão em que falte a tradução de um arquivo.

**Atualização sem cópias desnecessárias.** O instalador reconhece os arquivos de versões anteriores que o projeto não editou e os
substitui. Antes, cada um ganhava uma cópia ao lado para comparar.

### Mudado

**Skills só em inglês.** São instruções para o agente. Manter duas cópias dobraria o trabalho e permitiria que divergissem. O agente
conversa no idioma do usuário.

**Nomes neutros.** `instalar.sh` é `install.sh`, `.sdd-novo` é `.sdd-new`, `referencias/` é `references/`. No `http-check.sh`, `--externo` e
`--limite` são `--external` e `--limit`; os antigos continuam aceitos.

**Códigos das áreas de segurança.** ACES é ACC, NAV é WEB, REDE é NET e DADO é DATA. Os números são os mesmos. Specs e testes antigos não
precisam mudar.

### Para atualizar

Execute o instalador de novo. Um projeto já configurado em português continua em português. Os arquivos que você editou não são tocados: a versão nova fica
ao lado, com final `.sdd-new`.

## 3.9.1

### Mudado

**Autoria na licença** e descrição do tutorial restrita ao que a edição contém.

## 3.9.0

### Novo

**Trabalhar com IA.** Tela no tutorial e seção na apresentação: como pedir, o que conferir, quando interromper e que
dados não enviar. O fluxo descrevia os comandos, mas não o que a pessoa deve avaliar em cada aprovação.

## 3.8.0

### Mudado

**O tutorial da Lite mostra só a Lite.** Antes trazia telas sobre outra forma de instalar, que não se aplicam a
quem está com o kit.

### Corrigido

**`verify.sh` em projeto Node sem dependências.** Exigia `node_modules`, pasta que a instalação não cria nesse
caso, e o CI reprovava.

---

## 3.7.0

### Mudado

**Verificações próprias em `.spec/verify.local.sh`**, e não mais dentro do `verify.sh`. Antes, atualizar
o fluxo apagava os comandos do projeto.

**Tutorial refeito**: um assunto por tela, fonte de leitura, itens que se abrem. Cada
tela diz para que serve, como acontece e o que cabe ao leitor.

---

## 3.6.0

### Mudado: revisão profunda

**`/review --deep` usa o novo subagente `security-auditor`.** Antes executava a skill `security` na
conversa principal, sem o isolamento que o restante da revisão tem. Agora até três auditores rodam
em paralelo, cada um com um grupo de áreas.

**`/review` informa as áreas de segurança tocadas** e recomenda o `--deep` quando necessário. Antes, a
decisão dependia de o usuário lembrar.

### Novo

**Padrão de controles por área**, em `security/references/controles/`: 90 controles com ID, nível,
verificação, teste e referência ao OWASP ASVS 5.0. Substitui `checklist.md` e `owasp-api-top10.md`,
que quase não cobriam GET e POST, CSRF, dados alterados no navegador, HTTPS, webhook, OAuth e
criptografia.

**`.spec/security.md`**: nível, dados sensíveis, rotas públicas, limites, controles próprios e exceções
com validade. Permite exigir mais que o padrão e registrar o risco aceito.

**`scripts/http-check.sh`**: confere a aplicação no ar. Parte da configuração não está no repositório e
não podia ser verificada.

**`security-scan.sh --areas`** e novas buscas por padrão. **Seção "Segurança" no spec**, para a regra
virar requisito com teste.

**Documentação**: guia 09 (scripts); guia 06 reescrito; tutorial com a função de cada arquivo e script,
controles navegáveis.

### Corrigido

- `security-scan.sh --quick` saía com sucesso quando o gitleaks não estava instalado, sem ter
  procurado nada. Agora faz uma busca básica e sai com 3.
- `npm audit` sem lockfile aparecia como zero vulnerabilidades.
- A skill `security` mandava gravar no board, mas tinha a edição bloqueada. O registro passou para
  depois da resposta do usuário.
- O modelo de spec usava `REQ-0xx`, que o `req-trace.sh` lia como `REQ-0`.

---

## 3.5.0

Primeira versão gerada a partir da fonte única (`kit/`). Foco: corrigir o que estava
quebrado, fazer o fluxo funcionar no Codex sem duplicação, e dar ao teste o mesmo peso
que o spec já tinha.

### Nome: agora é Lastro SDD

O nome anterior, "SDD Flow", era genérico. Os guias de versões antigas mantêm o nome anterior.

### Corrigido (estava quebrado na 3.4)

**Quatro skills com cabeçalho inválido.**
Em `analyze`, `close`, `security` e `setup` a descrição tinha dois-pontos sem aspas, o que não é
YAML válido: um leitor estrito pode descartar a skill. Agora têm aspas, e o build falha se
acontecer de novo.

**CI vermelho em todo projeto Python.**
O `verify.sh` bloqueava (exit 2) quando não havia virtualenv ativo, e o `ci.yml` instala as
dependências direto no Python do runner, sem venv. Todo PR Python falhava antes de rodar um
teste. Agora o script reconhece o CI (`CI=true`, definido pelo GitHub), além de `uv` e
`poetry`, que gerenciam o próprio ambiente.

**Segurança no CI quebrava em repositório de empresa.**
A `gitleaks-action@v2` exige licença em repositório de organização. Trocada pelo binário do
gitleaks, que não exige. Ver "Segurança" abaixo.

**`cp -r` apagava arquivos do projeto.**
A instalação era copiar o pacote por cima do projeto. O pacote tinha `README.md`,
`.gitignore` e workflows — e num repositório baixado do GitHub, o `cp` sobrescrevia os
dele sem aviso. Agora há um `instalar.sh` que nunca sobrescreve: arquivo novo é copiado,
`.gitignore` recebe só as linhas que faltam, e conflito vira `<arquivo>.sdd-novo` para o
`/setup` juntar com você. O kit não tem mais `README.md`, e o build falha se alguém colocar.

**A "caixa" do modelo barato não existia.**
A 3.4 afirmava que o `/verify` em Haiku "não consegue editar arquivo nem que queira" por
causa do campo `allowed-tools`. Esse campo só **pré-aprova** ferramentas (dispensa a
pergunta de permissão); as outras continuam disponíveis. Quem bloqueia é o
`disallowed-tools`, que agora está em `/verify`, `/analyze`, `/review`, `/security`,
`/budget` e `/start`.

**Logs em `/tmp` se atropelavam.**
`verify.sh` e `security-scan.sh` escreviam em `/tmp/verify.log` e `/tmp/sec-*`. Com dois
agentes em worktrees diferentes — o cenário que o `/handoff` propõe — um sobrescrevia o log
do outro, e o agente lia o resultado errado. Agora vão para `.tmp/` dentro do projeto,
fora do Git.

**Ferramenta inexistente nos subagentes.**
`explorer` e `reviewer` declaravam a ferramenta `LS`, que não existe mais no Claude Code.

**Documentação desencontrada.**
O guia 01 mandava copiar `sdd-flow-v3.1`, o 07 falava em `v3.2` e "13 comandos" (eram 16),
o 02 dizia "seis checagens" no `/analyze` (eram sete) e `/prefs` em Haiku (era Sonnet). O
README citava dois arquivos de atualização que não estavam no pacote. A pasta
`referencias/{design,docs,exemplos}` foi criada com esse nome literal — as chaves eram para
virar três pastas.

### Mudado

**Comandos viraram skills.** `.claude/commands/x.md` → `.claude/skills/x/SKILL.md`.
Três motivos:
1. *Agent Skills* é um formato aberto: o **Codex** lê a mesma pasta (via `.agents/skills`,
   que o instalador cria como atalho). O Codex passa a rodar `$spec`, `$task`, `$review` —
   antes ele só recebia as regras do `AGENTS.md`, não os comandos.
2. Skill tem pasta própria: material de apoio (`references/`) fica junto de quem usa, e só é
   lido quando ela roda. O `mermaid.md` foi para dentro de `docs/`; o checklist de deploy,
   para dentro de `security/`.
3. É o formato que o Claude Code recomenda daqui para frente; `commands/` continua
   funcionando, mas parou de evoluir.

**Quem pode disparar cada skill.** As de fase (`/spec`, `/plan`, `/task`, `/close`…) têm
`disable-model-invocation: true`: só você dispara, digitando o comando. Isso transforma a
regra "nunca avance de fase sem o usuário pedir" de pedido em garantia — e ainda tira a
descrição delas do contexto fixo. Só `setup`, `analyze`, `verify` e `security` podem ser
chamadas pelo modelo, porque outras skills dependem delas.

**`/security-review` e `/security` viraram uma skill só.** Eram dois arquivos dizendo
quase a mesma coisa, com risco de divergir.

**Documentação humana saiu do kit.** `instrucoes/` agora é `docs/guia/` no repositório do
fluxo. Ela nunca serviu ao agente (o próprio `AGENTS.md` mandava não ler), e copiá-la para
cada projeto só aumentava o pacote e o risco de um agente ler por engano.

**`settings.json` passou a impor regras.** Antes tinha uma variável e uma chave inventada
(`_comentarios`). Agora:
- **nega** leitura de `.env*`, `*.pem`, `*.key`, `secrets/` — o agente não consegue pôr um
  segredo no próprio contexto, nem por engano;
- **nega** `git push`, `git reset --hard`, `git clean` — a regra "Git é do usuário" deixa de
  depender de o modelo lembrar dela;
- **pergunta** antes de `git commit`, `git rebase` e de instalar pacote;
- **libera** os scripts do fluxo sem pergunta.

O `ENABLE_TOOL_SEARCH` saiu: virou comportamento padrão do Claude Code.

**IDs de requisito com a feature.** Fora do spec, `REQ-014` vira `F007-REQ-014`. Toda feature
tem um `REQ-001`; sem a feature no ID, o teste da feature 003 "cobria" o requisito da 007 e
qualquer contagem de cobertura mentia.

### Novo: tutorial dentro do projeto

**`docs/lastro/index.html` e `docs/lastro/APRESENTACAO.md`.**
Os guias ficam no repositório do fluxo, ao qual um novo membro da equipe pode não ter acesso. O
tutorial cobre instalação, ciclo de uma feature (solo, equipe, Claude e Codex), rastreabilidade,
arquivos, permissões, comandos e solução de problemas. Nenhuma skill o carrega: o custo de
contexto não muda.

### Novo

**`/clarify`** (inspirado no spec-kit). Entre `/spec` e `/plan`: varre o spec por categorias
(permissão, dados, estados, erros, números, integrações, termos) atrás do que ninguém pensou
em dizer, faz até cinco perguntas, uma por vez, e grava cada resposta no spec na hora.
*Por quê:* o que não é decidido aqui é decidido pelo agente no meio do `/task`, em silêncio.

**Cenários de aceite (`CA-`) no spec.** Dado / Quando / Então, de ponta a ponta.
*Por quê:* REQ isolado prova peças; cenário prova que as peças montam um uso real. Vira o
roteiro manual do PR e, quando o plano pede, teste ponta a ponta.

**Estratégia de teste no plano.** O `/plan` decide em que nível cada REQ é provado
(unidade, integração, ponta a ponta) antes de quebrar em tasks.
*Por quê:* sem decisão, cada requisito é testado do jeito mais fácil, não do certo.
Autorização testada com mock passa no teste e falha em produção.

**Teste primeiro no `/task`.** Escrever o teste, vê-lo falhar, depois implementar.
*Por quê:* teste escrito depois do código descreve o código, não o requisito — e passa mesmo
quando o requisito está errado. Ver o teste falhar uma vez é a prova de que ele consegue.

**`scripts/req-trace.sh`.** Matriz de rastreabilidade automática: para cada REQ/NFR do spec,
existe teste citando `F007-REQ-014`? Roda no `/task`, `/review`, `/close --full`, `/analyze`
e no CI (informativo; `--strict` para bloquear).
*Por quê:* "todo REQ tem teste" era uma regra que ninguém conferia. Limite honesto: prova que
existe teste **citando** o requisito, não que o teste é bom — isso continua com o `/review`.

**`/analyze` com nove checagens.** Novas: **H — linguagem vaga** ("rápido", "adequado",
"seguro" dentro de requisito; ideia do `/checklist` do spec-kit) e **I — estratégia de teste**
(todo REQ com nível decidido, todo `CA-` com destino).

**Tasks paralelizáveis.** Coluna `Paralela` no `tasks.md`, preenchida pelo `/plan`.
*Por quê:* o `/handoff` precisa saber o que pode ir para outro agente ao mesmo tempo sem os
dois editarem o mesmo arquivo.

**`contracts/` opcional por feature.** API ou evento consumido por outra parte ganha contrato
formal e teste de contrato. *Por quê:* contrato escrito é o que permite dividir trabalho
entre agentes sem quebrar a fronteira — o ponto fraco que o próprio protocolo multi-agente
já apontava.

**Adoção de projeto existente no `/setup`.** Caminho próprio para repositório com código e
sem o fluxo: mapeia por subagente, rascunha produto, constituição (descrevendo o que o código
já faz, não inventando) e domínio, e lista as capacidades existentes como `entregue`, sem
escrever spec retroativo. Spec nasce quando alguém for mexer naquela parte.

**`/setup` liga o CI.** Descomenta o bloco da stack no `ci.yml`. *Por quê:* com o bloco
comentado, o CI falha no primeiro PR e a pessoa aprende a ignorar o vermelho.

### Segurança

- **Versões fixas no CI** (gitleaks e opengrep), com assinatura do opengrep conferida por
  `cosign`. Instalar "a última" via `curl | bash` significa que um instalador comprometido
  roda direto no seu pipeline.
- **SAST que bloqueia.** O `|| true` + `continue-on-error` faziam o job nunca falhar. Agora
  severidade `ERROR` reprova o PR.
- **`--redact` no gitleaks**: o relatório diz onde está o segredo, sem conter o segredo — o
  agente que lê o relatório não o coloca no próprio contexto.
- **`permissions: contents: read`** e `concurrency` no CI.
- **Riscos próprios de agente** (`references/ai-supply-chain.md`): pacote alucinado
  (*slopsquatting*), instrução escondida em conteúdo de terceiros (*prompt injection*
  indireta), segredo que passou pelo contexto. Viraram regra no `AGENTS.md`, permissão no
  `settings.json` e item no template de PR.
- **Checklist de deploy ampliado**: cadeia de suprimentos e cookies de sessão.

### Removido

- `README.md` do kit (sobrescrevia o do projeto).
- `instrucoes/` do kit (foi para `docs/guia/`).
- Guia de migração da v2 da documentação principal: não serve a
  quem nunca usou a v2, que é todo usuário novo.
- `.claude/mcp-setup.md` do kit (virou o guia 08).
- `docs/diagramas/.gitkeep` (o `/docs` cria a pasta quando gerar o primeiro diagrama).
