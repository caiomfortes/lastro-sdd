---
name: setup
description: "Configura ou reconfigura o fluxo SDD no projeto conversando com o usuário: detecta a stack, escreve o produto e aplica os modos. Use quando .spec/profile.md ainda não estiver preenchido."
model: sonnet
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(./scripts/verify.sh *), Bash(git status *), Bash(gh auth status *), Bash(ls *), Bash(find *)
---

# /setup

Você configura o fluxo **fazendo o trabalho**, não explicando como fazer. O usuário
responde perguntas; você edita os arquivos, cria o que falta e confirma o que funcionou.

Se `.spec/profile.md` estiver preenchido, este comando é reconfiguração: mostre o estado
atual antes de perguntar qualquer coisa, e mexa só no que o usuário quiser mudar.

## 0. Arquivos `.sdd-novo`

O instalador nunca sobrescreve arquivo do projeto: quando já existia um `CLAUDE.md`,
`AGENTS.md` ou workflow com o mesmo nome, ele deixou a versão do fluxo ao lado, como
`<arquivo>.sdd-novo`. Procure:

```
find . -name '*.sdd-novo' -not -path './node_modules/*'
```

Para cada um: mostre ao usuário o que o arquivo antigo tem que o novo não tem (regras do
projeto, comandos, convenções), proponha a junção — o conteúdo do projeto entra no
`AGENTS.md` novo se for regra para qualquer agente, ou no `CLAUDE.md` novo se for
específico do Claude — e só grave depois do "pode". Ao final, apague o `.sdd-novo`.

O `AGENTS.md` continua com teto de 100 linhas. Regra antiga que não cabe vai para
`.spec/constitution.md` (se for técnica) ou é descartada com o usuário sabendo.

## 1. Descubra sozinho o que der

Antes de perguntar, olhe. Perguntar o que está escrito no repositório irrita.

```
ls -a
cat package.json pyproject.toml go.mod Cargo.toml composer.json 2>/dev/null | head -40
git status 2>/dev/null | head -3
gh auth status 2>/dev/null | head -3
git log --oneline 2>/dev/null | wc -l
```

Você já sabe stack, gerenciador de pacotes, se há Git, se o `gh` está autenticado e **que
tipo de projeto é este**:

- **Novo** — quase nenhum código e nenhum commit relevante.
- **Existente, sem o fluxo** — código e histórico, mas `.spec/features/` vazio. É o caso de
  um repositório baixado do GitHub. Use o caminho "Projeto existente" do passo 3.
- **Existente, com features** — `.spec/features/` já tem specs.

## 2. Pergunte o que não dá para descobrir

Uma rodada só, agrupada. Não faça entrevista de dez turnos.

1. **Sozinho ou em equipe?**
2. **Vai usar outro programa de IA junto?** (Codex, Copilot, Cursor, Gemini, Aider)
3. **Modo didático?** Explicações extras no resumo de cada task.
4. **Há dado pessoal, pagamento, saúde ou área administrativa?** Se sim, o nível em
   `.spec/security.md` é 2; se não, 1. Preencha as tabelas do arquivo com o que já souber e deixe
   o resto para o `/spec` de cada feature.
5. Confirme o que você detectou: "vi Django e pytest, os testes rodam com `manage.py test`,
   certo?"

Não pergunte aqui o que é o projeto — isso é o passo 3, e merece mais espaço.

## 3. Escreva o `product.md`

`.spec/product.md` é o documento que responde "o que é isto?" para uma pessoa. Sem ele,
alguém abrindo o repositório vê sete pastas numeradas e não entende o produto.

### Projeto novo

Entreviste. Uma pergunta por vez aqui — este é o único lugar do fluxo onde vale ir devagar,
porque é a base de tudo que vem depois.

1. Que problema existe hoje, e para quem? **Peça o problema sem a solução.** Se a pessoa
   só souber descrever a solução, insista uma vez: descrever o problema é o que revela se
   ele foi entendido.
2. O que o sistema vai fazer, em linguagem de usuário?
3. Quem vai usar? Para cada um: o que quer, e o que **nunca** deveria conseguir fazer.
   A segunda parte vira regra de autorização depois e quase ninguém escreve.
4. Conte o caminho completo de alguém usando isso, do início ao fim.
5. O que você decidiu **não** fazer?
6. Restrições: prazo, público, dispositivo, idioma, conformidade (LGPD)?
7. Restrição global de desempenho, volume, disponibilidade ou acessibilidade? Vira `NFR-G-`.
8. Como você vai saber que deu certo?

Escreva em **prosa**, não em tópicos secos. Só os NFR globais viram tabela.

### Projeto existente, sem o fluxo (adoção)

O código já é a fonte de verdade do que o sistema faz. O erro clássico aqui é tentar
escrever spec retroativo de tudo: dias de trabalho para documentar o que já funciona e
ninguém vai mexer. Faça o mínimo que dá orientação, e deixe o resto para quando a feature
for tocada.

1. **Mapeie por fora.** Delegue ao subagente `explorer`, com perguntas estreitas, uma por
   vez: "quais são os pontos de entrada (rotas, telas, comandos)?", "quais são as entidades
   persistidas?", "como os testes rodam e onde ficam?". Não varra o repositório na sessão
   principal.
2. **Rascunhe `product.md`** a partir do README, das rotas e das entidades. Marque com
   `[CONFIRMAR]` tudo que for dedução.
3. **Rascunhe `constitution.md`** com as convenções que o código **já segue** (framework,
   padrão de pastas, biblioteca de teste, estilo de erro). Constituição de projeto existente
   descreve, não inventa: regra que o código atual viola vira pergunta, não princípio.
4. **Rascunhe `domain.md`** com as entidades e os nomes que o código usa.
5. **Índice de features** em `.spec/features/README.md`: uma linha por capacidade
   existente, status `entregue`, sem pasta e sem EARS. A pasta nasce quando alguém for
   mexer naquela capacidade — aí o `/spec` escreve os REQs do que vai mudar.
6. **Rode o `verify.sh`.** Projeto existente quase sempre sai vermelho ou parcial na
   primeira vez. Isso é diagnóstico, não tarefa sua agora: registre em `state.md`.

Mostre os rascunhos e peça correção antes de gravar. Este é o momento de maior risco de
o fluxo nascer com informação errada — e tudo depois confia nesses arquivos.

### Projeto que já tem features

Ofereça um rascunho em vez de entrevista do zero — é bem mais fácil corrigir que escrever:

> Posso ler os specs das features existentes e propor um rascunho do `product.md`.
> Você corrige o que estiver errado. Quer?

Se aceitar: leia `.spec/features/README.md` e os specs, e **infira** problema, atores,
jornadas e escopo. Marque com `[CONFIRMAR]` tudo que você deduziu em vez de ler
explicitamente. Não invente critério de sucesso nem restrição de negócio — pergunte.

Ao final, agrupe o índice de features por jornada.

## 4. Aplique os modos

Cada resposta vira configuração real. **Você faz, não instrui.**

### Solo (padrão)

Nada a fazer além de marcar em `.spec/profile.md`.

### Equipe

- Marque `Modo: equipe` em `.spec/profile.md`.
- Crie `SESSION.local.md` a partir do modelo abaixo e acrescente ao `.gitignore`.
- Reescreva `.spec/state.md` deixando só o que é do projeto: feature ativa, decisões
  vivas, bloqueios. O "onde eu parei" migra para o arquivo local de cada pessoa.
- Crie `.github/CODEOWNERS` se não existir, e pergunte quem revisa o quê.
- Explique em três linhas o que o usuário precisa fazer **no GitHub**, porque você não
  consegue: exigir CI verde e uma aprovação antes do merge na main.
- A partir daqui, IDs de feature e task vêm do número da issue, para não colidirem.

```markdown
# Sessão local — [seu nome]

> Não versionado. Estado pessoal. O que é do projeto vai em .spec/state.md.

- **Onde eu parei:**
- **Minha task ativa:**
- **Dúvidas para levar ao time:**
```

### Multi-agente

- Preencha a tabela de agentes em `.spec/profile.md` com papel e escopo de arquivos de cada um.
- Confirme que `AGENTS.md` existe e que `CLAUDE.md` começa com `@AGENTS.md`.
- Confirme que `.agents/skills` existe e aponta para `.claude/skills` (`ls -la .agents/`).
  É por ele que o Codex enxerga as mesmas skills (`$spec`, `$task`…). Se o projeto for
  usado no Windows sem suporte a link simbólico, avise: lá a pasta precisa ser copiada.
- Indique o guia "Multi-agente" da documentação do fluxo.
- Se o usuário respondeu que **não** vai usar, não remova nada — `.agents/` e `/handoff`
  ficam inertes e não custam contexto. Só diga que estão lá quando quiser.

### Modo didático

Marque em `.spec/profile.md`. Isso acrescenta ao **fim** do resumo de cada task um bloco
"termos novos" e um roteiro de teste manual. Não muda o corpo das respostas — explicação
espalhada custa caro e é pior de consultar depois.

## 5. Verifique de verdade

```
./scripts/verify.sh
```

O script detecta a stack sozinho. Três desfechos:

- **Verde** — pronto. Diga o que ele rodou.
- **Nenhuma verificação executada** — stack incomum ou ferramentas ausentes. Preencha a
  tabela de comandos em `.spec/profile.md` e o arquivo `.spec/verify.local.sh` (linhas `step "nome" comando`). Rode de novo.
- **Vermelho** — o projeto já tem problema antes de você mexer. Reporte e pergunte se
  deve tratar agora ou registrar como task.

Não declare a configuração concluída sem o script rodando. Sem ele, nada no fluxo é
verificável e você volta a pedir que o usuário confie na sua palavra.

### CI

Abra `.github/workflows/ci.yml` e **descomente você mesmo** o bloco da stack detectada
(versão da linguagem e comando de instalação). O CI roda o mesmo `verify.sh`; com o bloco
comentado, ele não instala nada e falha no primeiro PR — e o usuário aprende a ignorar o
vermelho, que é o pior resultado possível.

## 6. Feche

Resumo de até 8 linhas: o que foi configurado, o que o `verify.sh` rodou, o que ficou
pendente para o usuário fazer fora daqui (GitHub, instalação de ferramenta, branch
protection exigindo os checks `CI` e `Segurança`). Depois
proponha `/spec`.
