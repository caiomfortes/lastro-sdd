# Lastro SDD: apresentação técnica

> Documento para pessoas. Nenhuma skill o carrega. Versão navegável: `index.html`, nesta pasta.

## Definição

Lastro SDD é um fluxo de *Spec-Driven Development* para Claude Code e Codex. Cada feature
passa por especificação, plano, implementação e revisão. Cada etapa é um comando, grava
arquivos no repositório e termina aguardando o usuário.

## Ciclo

```
/start → /spec → /plan → /task → /review → commit e push → /close
```

No Codex, use `$` no lugar de `/`.

| Etapa | Entrada | Saída | Ação do usuário |
|---|---|---|---|
| `/start` | `.spec/state.md` | resumo em até 8 linhas | escolher a próxima ação |
| `/spec` | `product.md`, `domain.md`, respostas | `spec.md`: requisitos e cenários de aceite | aprovar |
| `/spec --quick` (mudança média) | a mesma do `/spec` | `spec.md` com tarefas, código, testes e revisão | aprovar uma vez |
| `clarify` (opcional, oferecida pelo `/spec`) | `spec.md` | `spec.md` atualizado | responder até 5 perguntas |
| `/plan` | `spec.md`, `constitution.md` | `plan.md`, `tasks.md` | aprovar antes da gravação |
| `/task` | requisitos da task, trecho do plano | teste, código, resultado do `verify.sh` | liberar o início |
| `/review` | arquivos alterados, requisitos | lista de achados | escolher o que corrigir |
| commit e push | mudanças verificadas | PR e execução do CI | aprovar cada um |
| `/close` | estado da sessão | `state.md` reescrito, histórico arquivado | — |

Frequência: `/spec` e `/plan` rodam uma vez por feature; `/task`, `/review` e o
commit, uma vez por task; `/start` e `/close`, uma vez por sessão. Ao concluir a feature,
`/close --full` confere cada requisito.

## Regras

1. O agente executa só a etapa chamada.
2. Decisão de produto, stack ou arquitetura é do usuário. O agente interrompe e pergunta.
3. O teste é escrito antes do código e precisa falhar uma vez.
4. O agente só informa que algo funciona depois de rodar `./scripts/verify.sh`.
5. A revisão roda em subagente sem acesso à conversa da implementação.
6. O agente só executa `commit` e `push` depois do sim do usuário, pedido a cada vez.

## Trabalho com IA

- Quem aprova responde pelo resultado. Spec, plano e diff são lidos antes da aprovação.
- Um pedido informa o problema, o resultado esperado, os limites e o que fica fora do escopo.
- Conclusão sem saída do `verify.sh` não é aceita.
- Teste apagado ou afrouxado sem mudança de requisito interrompe a task.
- Se o mesmo erro volta depois de duas correções, pede-se a causa antes de outra tentativa.
- O que precisa durar vai para arquivo: o agente não guarda a conversa entre sessões.
- Senhas, chaves e dados reais de clientes não entram na conversa.

## Do pedido ao teste

Cada coisa pedida recebe um número, repetido na task, no teste e no commit. Assim é possível
conferir, a qualquer momento, se o pedido foi feito e testado.

Requisitos usam o formato EARS e têm ID por feature:

> `REQ-014` — QUANDO o e-mail é inválido, O SISTEMA DEVE responder 422 identificando o campo.

Fora do spec, o ID inclui a feature: `F007-REQ-014`. No teste:
`test_f007_req_014_rejeita_email_invalido`.

`./scripts/req-trace.sh 007` lista os requisitos sem teste. O script verifica a citação do ID num arquivo de teste,
não a qualidade do teste; essa avaliação é feita no `/review`.

## Arquivos

| Arquivo | Conteúdo | Leitura pelo agente |
|---|---|---|
| `AGENTS.md`, `CLAUDE.md` | regras | toda sessão |
| `.spec/state.md` | feature ativa, próximo passo | toda sessão |
| `.spec/product.md`, `domain.md`, `constitution.md` | produto, glossário, princípios técnicos | sob demanda |
| `.spec/features/NNN-nome/` | spec, plano e tasks | só a feature ativa |
| `.spec/board.md` | tasks ativas e responsáveis | sob demanda |
| `.spec/lang` | idioma dos arquivos do projeto: `en` ou `pt-BR` | sob demanda |
| `.spec/archive/` | histórico | só a pedido |

## Modos de trabalho

- **Solo:** configuração padrão.
- **Equipe:** o número da feature vem da issue; o responsável pela task é a pessoa atribuída
  nela; o ponto de parada individual fica em `SESSION.local.md`, fora do Git.
- **Claude e Codex:** a pedido, o Claude escreve as instruções da task; o Codex executa numa
  worktree; o Claude revisa o diff.
- **Escolhas de cada pessoa:** push, modo didático e quem escreve o código ficam em
  `.spec/profile.local.md`, fora do Git. Mudam no `/prefs`.

## Controles

| Aplicado por configuração (Claude Code) | Definido por instrução |
|---|---|
| leitura de `.env` e chaves bloqueada na ferramenta de leitura | parar em decisão de produto |
| aprovação para cada `git commit` e `git push` | escrever o teste antes do código |
| edição bloqueada em `/review`, `/security`, `verify` e `analyze` | manter-se no escopo da task |
| `/spec`, `/plan`, `/task`, `/review` e `/close` só rodam por comando do usuário | enviar logs para `.tmp/` |

A configuração não se aplica ao Codex, que segue as instruções do `AGENTS.md` e suas próprias
proteções.

## Scripts

| Script | Função |
|---|---|
| `verify.sh` | lint, tipos, testes e build, com resultado único |
| `req-trace.sh` | requisitos sem teste |
| `change-check.sh` | testes que mudaram sem o requisito, e tamanho da mudança |
| `security-scan.sh` | segredos, dependências, padrões de risco e áreas tocadas |
| `http-check.sh` | HTTPS, cabeçalhos, cookies, CORS e limite de requisições, com a aplicação no ar |
| `ctx-budget.sh` | custo fixo de contexto |

## Revisão e segurança

- `/review`: correção, testes e segurança mínima dos arquivos da task.
- `/review --deep`: acrescenta até três subagentes `security-auditor`, com os controles das áreas
  tocadas: login (AUTH), autorização (ACC), endpoints (API), navegador (WEB), HTTPS e servidor
  (NET), dados e criptografia (DATA) e integrações (INT).
- `/security`: os mesmos controles aplicados ao projeto; `--deploy` antes de publicar.

São 90 controles, com referência ao OWASP ASVS 5.0. Exigências próprias e exceções com validade
ficam em `.spec/security.md`. A auditoria não substitui teste de invasão.

## Limitações

- Um spec incorreto aprovado resulta em código incorreto, ainda que testado.
- As etapas de spec e plano acrescentam trabalho. Para correções pontuais, use `/fix`.
- As instruções dependem do modelo; só a configuração, o CI e a proteção de branch impõem regras.
