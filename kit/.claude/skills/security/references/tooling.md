# Ferramentas por stack

Rode apenas o que já estiver instalado. Se algo útil faltar, **sugira** o comando de
instalação ao usuário em vez de instalar por conta própria.

| Stack | Código | Dependências | Segredos |
|---|---|---|---|
| Python | `bandit -r . -ll -x .venv,node_modules` | `pip-audit` | `detect-secrets scan` |
| Node/TS | `npx eslint --plugin security` | `npm audit --audit-level=high` | `npx secretlint "**/*"` |
| Go | `gosec ./...` | `govulncheck ./...` | `gitleaks detect` |
| Rust | `cargo clippy` | `cargo audit` | `gitleaks detect` |
| Java | `spotbugs` + FindSecBugs | `mvn dependency-check` | `gitleaks detect` |
| PHP | `psalm --taint-analysis` | `composer audit` | `gitleaks detect` |
| Swift | `swiftlint` | `swift package audit` (se disponível) | `gitleaks detect` |
| Qualquer | `opengrep scan --config auto` | — | `gitleaks detect` |

**opengrep** é o fork livre da Semgrep (LGPL 2.1), mantido por um consórcio de empresas de
segurança justamente para não ter dono comercial. Cobre mais de 30 linguagens, aceita as
regras da Semgrep sem alteração e emite SARIF. É a escolha padrão de SAST deste fluxo.

```bash
curl -fsSL https://raw.githubusercontent.com/opengrep/opengrep/main/install.sh | bash
```

**OWASP ZAP** testa a aplicação no ar, não o código. Fica fora do `security-scan.sh` de
propósito: é um scanner ativo e precisa ser disparado pelo usuário contra o próprio app.

```bash
docker run -t ghcr.io/zaproxy/zaproxy zap-baseline.py -t https://seu-app.com
```

## Como ler a saída

- **Bandit / gosec / clippy** — muito falso positivo em teste e script. Filtre por severidade
  alta e por caminho de produção antes de reportar.
- **npm audit** — vulnerabilidade em dependência de desenvolvimento raramente é explorável
  em produção. Separe as duas coisas no relatório.
- **detect-secrets / gitleaks** — chave de exemplo em fixture é ruído; chave que casa com
  formato real de provedor é achado crítico, mesmo que já tenha sido rotacionada.

- **opengrep** — `--config auto` traz muita regra genérica. Agrupe por `ruleId` antes de
  reportar; três achados da mesma regra são um problema, não três.

Nunca cole a saída bruta. Conte os achados, agrupe por categoria, reporte os relevantes.

O `scripts/security-scan.sh` já faz a orquestração: roda só o que está instalado, escreve
em `.tmp/sec-*` e imprime a contagem. Use ele em vez de chamar as ferramentas uma a uma.
