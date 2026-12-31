# 6. Review and security

## Where security enters the cycle

| Step | What happens |
|---|---|
| the first `/start` | defines the project level (1 or 2) in `.spec/security.md` |
| `/spec` | identifies the areas touched and turns the decisions into requirements |
| `/plan` | defines the test of each security requirement |
| `/task` | writes the test before the code |
| `/review` | minimum security, areas touched and search for secrets |
| `/review --deep` | security auditors in parallel, using the controls of the areas touched |
| CI | secrets and static analysis in every PR |
| `/security --deploy` | whole application and running server, before a release |

## Basic and deep review

| | `/review` | `/review --deep` |
|---|---|---|
| Subagents | `reviewer` | `reviewer` and up to three `security-auditor` |
| Security | 7 minimum items | level 1 and 2 controls of the areas touched |
| Scanners | secrets | all installed |
| Use in | every task | login, permission, payment, personal data, integration, handoff, end of a feature |

Each auditor receives a group of areas, in its own context: AUTH and ACC; API, WEB and NET; DATA, INT and DEP. A group with no touched area is not
launched.

## Controls standard

Seven areas and 90 controls, in `.claude/skills/security/references/controls/`. Each one has an ID, level, how to verify it, expected test and the
corresponding item of OWASP ASVS 5.0.

| Area | Covers |
|---|---|
| **AUTH** | password, attempts, session, token, account recovery, second factor |
| **ACC** | object owner, role, fields the client may not write or see, isolation between companies |
| **API** | GET without effects, data out of the URL, methods, validation, injection, request limit, upload, concurrency |
| **WEB** | price and role recalculated on the server, hidden data sent, secret in JavaScript, XSS, CSRF, CORS, cookies |
| **NET** | HTTPS, HSTS, TLS, certificate validation, exposed files, proxy |
| **DATA** | logs, cache, files, cryptography, keys, retention |
| **INT** | third-party keys, webhook, SSRF, OAuth, timeout |

Dependencies and risks specific to agents (DEP) are in `ai-supply-chain.md`.

### What the browser lets users change

The user controls everything that runs in the browser and can repeat a request changing GET to POST, the ID or the price.

- Validation in the client improves usability; the one that protects is on the server (WEB-01, API-04).
- Hiding a field on the screen does not protect it: if it was sent, it can be read (WEB-02, ACC-06).
- Data encrypted in the client is not protected if the key was sent too (WEB-03, DATA-08).
- If the server decrypts and returns the value, the route must check who is asking (DATA-09).

### GET and POST

GET must not change data: links, prefetching and bots trigger it (API-01). URL parameters stay in history and logs, so sensitive data goes in the body
(API-02). POST alone is not protection: it still requires authentication, owner, validation and, with a cookie, CSRF protection (WEB-05).

## Beyond the standard

Edit `.spec/security.md`:

- **Level:** 2 when there is personal data, payment, health data or administrative access.
- **Own controls:** lines with the prefix `PROJ-`.
- **Exceptions:** a control that is not met, with reason, owner and expiry date. Once expired, it is a failure again.

For regulated industries, use ASVS level 3 as a source and hire a penetration test. The flow replaces neither.

## Verdicts

`OK` requires file and line. What depends on the provider's dashboard or the running server gets `NOT VERIFIED`, with how to verify it. In `--deploy`, if a
level 1 item was not verified, the answer is "not confirmed".

## Running server

```bash
./scripts/http-check.sh http://localhost:3000 --limit /api/login
./scripts/http-check.sh https://my-app.com --external
```

Use `--external` only on your own server or with authorization. For a broader scan, OWASP ZAP:

```bash
docker run -t ghcr.io/zaproxy/zaproxy zap-baseline.py -t https://my-app.com
```

## Scanners

Optional. `security-scan.sh` uses the installed ones and lists the missing ones; it never installs.

| Tool | What for | Installation |
|---|---|---|
| gitleaks | secrets | `brew install gitleaks` |
| osv-scanner | dependencies | `brew install osv-scanner` |
| opengrep | code analysis | [releases](https://github.com/opengrep/opengrep/releases) |
| bandit | Python code | in the project environment |

Install at least gitleaks. Without it, `--quick` exits with code 3, and the absence of secrets is not confirmed. A secret that was found must be revoked.

## CI

`.github/workflows/security.yml` runs, in every PR, **gitleaks** on the whole history and **opengrep**. Severity `ERROR` fails the PR;
the rest goes to the report. **osv-scanner** warns about vulnerable dependencies and generates the list of dependencies (SBOM, in CycloneDX), kept as `sbom` in
the "Artifacts" of the run. Without a lockfile, there is no list. The version and the SHA-256 of each tool are at the top of the file: change them together.

## Risks specific to code written by an agent

1. **Nonexistent package.** The agent suggests a plausible name, which someone may have registered with malicious code. Package installation asks for confirmation.
2. **Hidden instruction.** Text in an issue, page or README that tries to command the agent. Third-party content is treated as data.
3. **Secret in the context.** Reading `.env`, `*.pem` and `*.key` is blocked by permission.

## After a finding

- **Fix:** requirement in the spec, task on the board and a regression test citing the control.
- **Accept:** a line under "Exceptions" in `.spec/security.md`, with an expiry date.
