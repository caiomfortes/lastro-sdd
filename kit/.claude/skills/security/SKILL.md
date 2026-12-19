---
name: security
description: "Auditoria de segurança: segredos (--quick), áreas de risco do projeto (padrão) ou checklist pré-deploy (--deploy). Use ao fechar feature, ao tocar autenticação, pagamento ou dado pessoal, ou quando pedirem análise de segurança."
argument-hint: "[--quick|--area X|--deploy] [escopo]"
model: sonnet
allowed-tools: Read, Glob, Grep, Bash(./scripts/security-scan.sh *), Bash(grep *), Bash(head *), Bash(tail *), Bash(git ls-files *), Bash(git log *), Bash(jq *)
disallowed-tools: Edit, Write, NotebookEdit
---

# /security

Audita e reporta. Não corrige.

| Chamada | Escopo | Faz |
|---|---|---|
| `/security --quick` | repositório | busca de segredos e de `.env` versionado |
| `/security --area API` | uma área | controles da área, níveis 1 e 2 |
| `/security` | o que você indicar | scanners e controles das áreas presentes |
| `/security --deploy` | aplicação inteira | tudo acima, `http-check` e checklist de publicação |

Diferença para o `/review --deep`: aquele cobre os arquivos da **task**; este cobre o **projeto**,
inclusive código antigo.

Referências, nesta pasta, abertas só quando necessário:

| Arquivo | Conteúdo |
|---|---|
| `references/controles/README.md` | áreas, níveis e vereditos. Leia primeiro |
| `references/controles/<área>.md` | controles da área, com verificação e teste |
| `references/vibe-coding.md` | cinco falhas frequentes em código gerado por IA, com comandos de busca |
| `references/ai-supply-chain.md` | dependência inexistente, instrução escondida, segredo no contexto |
| `references/attack-tests.md` | como escrever testes de ataque |
| `references/deploy-checklist.md` | itens de publicação |
| `references/tooling.md` | como ler a saída de cada scanner |

## `--quick`

```
./scripts/security-scan.sh --quick
```

| Saída | Significado |
|---|---|
| 0 | gitleaks rodou e não encontrou nada |
| 1 | há segredo ou `.env` versionado |
| 3 | gitleaks ausente ou com erro: só a busca básica foi feita. **Não** reporte como limpo |

Segredo encontrado deve ser revogado e trocado, mesmo que o commit já tenha sido apagado.

## Padrão

1. **Escopo.** Pergunte, se não estiver claro. Leia `.spec/security.md`: nível, dados sensíveis,
   exceções e controles próprios.
2. **Scanners.** Não instale ferramenta; sugira o comando.
   ```
   mkdir -p .tmp; ./scripts/security-scan.sh > .tmp/sec.log 2>&1; tail -40 .tmp/sec.log
   ```
   Leia relatórios por recorte:
   ```
   jq '.[] | {file: .File, rule: .RuleID}' .tmp/sec-gitleaks.json | head -30
   jq -r '.runs[].results[] | "\(.ruleId) \(.locations[0].physicalLocation.artifactLocation.uri)"' .tmp/sec-opengrep.sarif | sort | uniq -c | sort -rn | head -20
   ```
3. **Controles.** Use o subagente `security-auditor`, até três em paralelo: AUTH e ACES; API, NAV e
   REDE; DADO, INT e DEP. Passe áreas, nível e arquivos. Sem subagentes, um grupo por vez.
   Scanner não detecta falta de autorização: ACES é sempre leitura manual.
4. **Confirme** no código cada achado crítico ou alto.
5. **Relate:**
   ```
   ## Auditoria — [escopo] · nível N
   ### Achados: N (críticos: X)
   #### [SEVERIDADE] ID — título
   - arquivo:linha · Como explorar · Correção · Teste de regressão
   ### Controles: OK n · FALHA n · EXCEÇÃO n · NÃO SE APLICA n · NÃO VERIFICADO n
   ### Não verificado
   [controle, motivo e como verificar]
   ### Descartados
   [achado de scanner considerado ruído, e por quê]
   ```

## `--deploy`

O padrão na aplicação inteira, nível 2, mais `references/deploy-checklist.md`. Para os controles que
dependem do servidor no ar, peça ao usuário para rodar e trazer a saída:

```
./scripts/http-check.sh https://endereco-do-usuario --externo
```

Não rode contra endereço externo por conta própria: você não tem como confirmar de quem é o
servidor. Contra `http://localhost`, pode. O mesmo vale para o OWASP ZAP (`references/tooling.md`).

Termine com uma frase: pode publicar, ou não pode e por quê. Há `NÃO VERIFICADO` de nível 1?
Então a resposta é "não confirmado", com a lista.

## Depois do relatório

Pergunte o que fazer com cada achado. Ao receber a resposta:

- **corrigir:** vira requisito no spec da feature e task em `.spec/board.md`, com teste de
  regressão citando o REQ e o controle;
- **aceitar o risco:** linha em "Exceções" de `.spec/security.md`, com motivo, responsável e
  validade. Achado crítico não se aceita sem essa linha.
