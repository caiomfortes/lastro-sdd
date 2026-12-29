# Tools per stack

Run only what is already installed. If something useful is missing, **suggest** the install command to the user instead of installing it.

| Stack | Code | Dependencies | Secrets |
|---|---|---|---|
| Python | `bandit -r . -ll -x .venv,node_modules` | `pip-audit` | `detect-secrets scan` |
| Node/TS | `npx eslint --plugin security` | `npm audit --audit-level=high` | `npx secretlint "**/*"` |
| Go | `gosec ./...` | `govulncheck ./...` | `gitleaks detect` |
| Rust | `cargo clippy` | `cargo audit` | `gitleaks detect` |
| Java | `spotbugs` + FindSecBugs | `mvn dependency-check` | `gitleaks detect` |
| PHP | `psalm --taint-analysis` | `composer audit` | `gitleaks detect` |
| Swift | `swiftlint` | `swift package audit` (if available) | `gitleaks detect` |
| Any | `opengrep scan --config auto` | — | `gitleaks detect` |

**opengrep** is the free fork of Semgrep (LGPL 2.1), maintained by a consortium of security companies. It covers more than 30 languages, accepts Semgrep rules
without changes and outputs SARIF. It is this flow's default for static analysis.

Install the binary of a release (https://github.com/opengrep/opengrep/releases), checking its SHA-256. Do not pipe the installation script into the shell: it
changes without a version.

**OWASP ZAP** tests the running application, not the code. It is not part of `security-scan.sh` on purpose: it is an active scanner and must be started by the
user against their own app.

```bash
docker run -t ghcr.io/zaproxy/zaproxy zap-baseline.py -t https://your-app.com
```

## How to read the output

- **Bandit / gosec / clippy:** many false positives in tests and scripts. Filter by high severity and production path before reporting.
- **npm audit:** a vulnerability in a development dependency is rarely exploitable in production. Separate the two in the report.
- **detect-secrets / gitleaks:** a sample key in a fixture is noise; a key that matches a provider's real format is a critical finding, even if it has already
  been rotated.
- **opengrep:** `--config auto` brings many generic rules. Group by `ruleId` before reporting; three findings of the same rule are one problem.

Never paste the raw output. Count the findings, group by category, report the relevant ones.

`scripts/security-scan.sh` already does the orchestration: it runs only what is installed, writes to `.tmp/sec-*` and prints the count. Use it instead of calling
the tools one by one.
