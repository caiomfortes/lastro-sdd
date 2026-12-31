# 9. Scripts em detalhe

> **Leitura humana.** Fica no repositório do fluxo, não no seu projeto. A função de cada arquivo,
> com o que entra, o que não entra e um exemplo, está na seção "Arquivos" do tutorial
> (`docs/lastro/index.html`).

## Por que scripts, e não só instruções

Pedir ao agente "rode os testes" dá um resultado diferente a cada vez: ele escolhe o comando, pode
esquecer o lint e resume como quiser. O script fixa o que é executado, o código de saída e o
formato. O agente, você e o CI obtêm o mesmo resultado.

| Script | Pergunta que responde |
|---|---|
| `verify.sh` | os testes e as checagens existentes passam? |
| `req-trace.sh` | todo requisito tem teste? |
| `change-check.sh` | algum teste mudou sem o requisito mudar? a mudança é grande demais para revisar? |
| `security-scan.sh` | há segredo, dependência vulnerável ou padrão de risco? |
| `http-check.sh` | o servidor no ar está configurado corretamente? |
| `ctx-budget.sh` | quanto cada sessão custa antes de começar? |

## `verify.sh`

**Contém**, nesta ordem:

1. **Função `step`**: executa um comando e imprime `OK` ou `FAIL`. Uma falha não interrompe as
   demais, para mostrar todos os problemas de uma vez.
2. **Pré-condições**: ambiente virtual do Python, `node_modules`, gerenciador de pacotes (pelo
   lockfile). Faltando algo, sai com 2 **sem rodar nada**: teste em ambiente errado gera erro falso.
3. **Um bloco por stack**: Python, Node, Go, Rust, Ruby, PHP, Java/Kotlin, Swift e Elixir. Projeto
   com duas stacks roda os dois blocos.
4. **`.spec/verify.local.sh`**, se existir: os comandos próprios do projeto.
5. **Resultado**: verde, vermelho ou nenhuma verificação.

| Saída | Significado | O que fazer |
|---|---|---|
| 0 | tudo passou | seguir |
| 1 | algo falhou | ler o trecho da falha em `.tmp/verify.log` |
| 2 | ambiente não preparado | ativar o venv ou instalar dependências |
| 3 | nada foi executado | preencher `profile.md` e criar `.spec/verify.local.sh` |

O código 3 é separado de propósito: "não verifiquei nada" não pode parecer "está tudo certo".

**Exemplo de `.spec/verify.local.sh`** em um monorepo:

```bash
step "api: testes"  bash -c 'cd apps/api && uv run pytest -q'
step "web: testes"  bash -c 'cd apps/web && npm test'
```

**Não faz:** instalar dependências, medir cobertura, testar segurança, avaliar se o teste é bom.

## `req-trace.sh`

Lê os IDs da primeira coluna das tabelas de cada `spec.md` e procura `F007-REQ-014` (ou
`f007_req_014`) nos arquivos de teste. `--strict` sai com 1 quando falta teste; use no CI para bloquear o merge.

O arquivo de teste é reconhecido pelo nome (`test_x.py`, `x.test.ts`, `XTest.java`) ou pela pasta
(`tests/`, `__tests__/`, `spec/`, `e2e/`). Em Rust, o teste dentro do arquivo de código também conta.
Se os seus testes ficam em outro lugar, declare no `.spec/profile.md`: `- **Pastas de teste:** `
seguido das pastas, cada uma entre crases. Requisito citado só fora de arquivo de teste aparece como
`FALTA`, com o arquivo encontrado.

**Não faz:** avaliar o teste. Um teste vazio com o nome certo conta como `ok`; o `/review` verifica.

## `change-check.sh`

Compara o seu trabalho com a branch principal, ou com a que você indicar: `./scripts/change-check.sh develop`. Só avisa, e sempre sai com 0.

- **Um teste que cita um requisito mudou, e o requisito não.** Ele pode ter sido ajustado para caber
  no código. Teste novo, só movido ou só reformatado não gera aviso. O `verify.sh` mostra este
  aviso, também no CI.
- **A mudança tem mais de 400 linhas,** sem contar `.spec/`, arquivos gerados e dependências. O
  `/review` mostra e sugere como dividir. Para deixar de fora outro arquivo gerado, marque-o com
  `linguist-generated` no `.gitattributes`.

**Não faz:** dizer se a mudança estava certa. Ele reconhece os testes pela forma como começam nas
linguagens mais comuns; em outra, o arquivo inteiro conta como um teste.

## `security-scan.sh`

| Etapa | Ferramenta | Sem ela |
|---|---|---|
| Segredos | gitleaks, no histórico inteiro | busca básica nos arquivos atuais, e saída 3 |
| Código | opengrep ou semgrep; bandit em Python | listada como ausente |
| Dependências | osv-scanner; senão `npm audit`, `pip-audit`, `govulncheck`, `cargo audit` | listada como ausente |
| Padrões | `grep`, com o ID do controle relacionado | sempre roda |

`--areas` compara os arquivos alterados com a branch principal e lista as áreas de segurança
tocadas. O `/review` usa isso para escolher os controles. Não encontra falhas: indica onde olhar.

Relatórios em `.tmp/sec-*`. O valor do segredo é ocultado para não entrar no contexto do agente.

## `http-check.sh`

Faz requisições à aplicação no ar e confere o que depende do servidor, do proxy ou da CDN. Fora do
localhost, exige `--external`: a URL deve ser sua ou você deve ter autorização. `--limit` envia
logins inválidos até receber 429 e só funciona em localhost, porque em produção bloquearia contas
e geraria alertas.

## `ctx-budget.sh`

Soma o que é carregado em toda sessão e compara com os limites. Estimativa por contagem de palavras:
serve para comparar duas medições, não como valor exato.

## Onde os scripts são chamados

| Momento | verify | req-trace | change-check | security-scan | http-check | ctx-budget |
|---|---|---|---|---|---|---|
| `/task` | sim | sim | pelo `verify` | | | |
| `/review` | | sim | sim | `--areas`, `--quick` | | |
| `/review --deep` | | sim | sim | completo | | |
| `/security --deploy` | | | | completo | sim, por você | |
| `/close --full` | | sim | | | | |
| skill `budget`, no `/prefs` | | | | | | sim |
| CI, em cada PR | sim | sim | pelo `verify` | gitleaks e opengrep direto | | |
