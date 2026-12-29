#!/usr/bin/env bash
# Security scan. Runs only what is ALREADY installed and never installs anything: a missing tool becomes a
# suggestion.
#
#   ./scripts/security-scan.sh            full scan
#   ./scripts/security-scan.sh --quick    secrets only (fast)
#   ./scripts/security-scan.sh --deps     known vulnerabilities in the dependencies (osv-scanner)
#   ./scripts/security-scan.sh --areas [base]   security areas touched by the files changed since the
#                                         base (default: main)
#
# Exit: 0 = ran, no secrets · 1 = secret or versioned .env · 3 = secret scanner missing or failed (in full
# mode: no scanner installed). Findings of the other scanners do not change the exit code: they need reading.
#
# --deps: 0 = nothing serious · 1 = high, critical or malicious package · 3 = not checked
#
# Detailed output goes to .tmp/sec-* (in the project, outside Git). The terminal gets only the count.
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

QUICK=0
[ "${1:-}" = "--quick" ] && QUICK=1
OUT="${SDD_TMP:-.tmp}"
mkdir -p "$OUT"
RAN=0
MISSING=()

have() { command -v "$1" >/dev/null 2>&1; }
head_() { echo; echo "─── $1 ───"; }

# Known vulnerabilities, from the lockfiles. Returns 0 = nothing serious · 1 = high, critical or malicious ·
# 3 = not completed · 4 = no lockfile
osv_run() {
  osv-scanner scan -r --format json --output-file "$OUT/sec-osv.json" . > "$OUT/sec-osv.log" 2>&1; local rc=$?
  case $rc in
    0|1) SEC_L="$SDD_L" SEC_OSV="$OUT/sec-osv.json" python3 - << 'PY'
import json, os, sys
pt = os.environ['SEC_L'] == 'pt-BR'
try:
    res = json.load(open(os.environ['SEC_OSV'])).get('results') or []
    found = []
    for r in res:
        for p in r.get('packages') or []:
            for g in p.get('groups') or []:
                ids = g.get('ids') or ['?']
                sev = float(g.get('max_severity') or 0)
                mal = any(i.startswith('MAL-') for i in ids)
                found.append((10.1 if mal else sev, mal, p['package'].get('name'), p['package'].get('version'), ids[0]))
except Exception as e:
    print(('osv-scanner: ERRO ao ler o resultado: ' if pt else 'osv-scanner: ERROR reading the result: ') + str(e)[:120]); sys.exit(3)
found = sorted(set(found), key=lambda x: -x[0])
high = [x for x in found if x[0] >= 7]
print(f"osv-scanner: {len(found)} vulnerabilidade(s), {len(high)} alta(s) ou crítica(s)" if pt else f"osv-scanner: {len(found)} vulnerabilities, {len(high)} high or critical")
for s, mal, name, ver, i in high[:15]:
    print(f"  {name} {ver}  {i}  " + (('PACOTE MALICIOSO' if pt else 'MALICIOUS PACKAGE') if mal else f"CVSS {s}"))
if len(high) > 15: print(f"  +{len(high) - 15}")
sys.exit(1 if high else 0)
PY
         return $? ;;
    128) echo "$(m "osv-scanner: no lockfile found. Dependencies NOT checked." "osv-scanner: nenhum lockfile encontrado. Dependências NÃO verificadas.")"; return 4 ;;
    *)   echo "$(m "osv-scanner: ERROR ($rc). See $OUT/sec-osv.log" "osv-scanner: ERRO ($rc). Veja $OUT/sec-osv.log")"; return 3 ;;
  esac
}

if [ "${1:-}" = "--deps" ]; then
  have osv-scanner || { echo "$(m "osv-scanner missing: dependencies NOT checked — https://google.github.io/osv-scanner" "osv-scanner ausente: dependências NÃO verificadas — https://google.github.io/osv-scanner")"; exit 3; }
  osv_run; RC=$?; [ "$RC" -eq 4 ] && RC=0
  exit "$RC"
fi

# ─── 0. AREAS TOUCHED ───────────────────────────────────────────────────────
# Pattern search in the name and content of the changed files. It helps decide which controls to audit; it
# does not find flaws. It can be wrong in both directions.
if [ "${1:-}" = "--areas" ]; then
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "$(m "No Git: give the areas manually." "Sem Git: informe as áreas manualmente.")"; exit 3; }
  BASE="${2:-}"
  if [ -z "$BASE" ]; then
    for b in origin/HEAD origin/main main origin/master master origin/develop develop origin/trunk trunk; do
      git rev-parse -q --verify "$b" >/dev/null 2>&1 && { BASE=$b; break; }
    done
    [ -z "$BASE" ] && echo "$(m "The main branch was not found: only what is not committed was compared. To choose the base: scripts/security-scan.sh --areas <branch>" "A branch principal não foi encontrada: só o que falta commitar foi comparado. Para escolher a base: scripts/security-scan.sh --areas <branch>")"
  fi
  MB=$(git merge-base HEAD "${BASE:-HEAD}" 2>/dev/null || echo "")
  FILES=$( { [ -n "$MB" ] && git diff --name-only -z --diff-filter=d "$MB"; git ls-files -z --others --exclude-standard; } 2>/dev/null | LC_ALL=C tr '\0' '\n' \
    | grep -vE '^(\.spec|\.claude|\.agents|\.sdd|docs|referencias|references|scripts)/|\.(md|png|jpe?g|svg|gif|ico|woff2?|pdf)$' | sort -u)
  [ -z "$FILES" ] && { echo "$(m "No code file changed relative to ${BASE:-HEAD}." "Nenhum arquivo de código alterado em relação a ${BASE:-HEAD}.")"; exit 0; }
  echo "Base: ${BASE:-HEAD} · $(echo "$FILES" | wc -l | tr -d ' ') $(m "file(s)" "arquivo(s)")"
  area() { local id="$1" desc="$2" pat="$3" hit=""
    while IFS= read -r f; do
      { echo "$f" | grep -qiE "$pat" || grep -qIiE "$pat" "$f" 2>/dev/null; } && hit="$hit $f"
    done <<< "$FILES"
    [ -n "$hit" ] && { printf '%-5s %-24s %s\n' "$id" "$desc" "$(echo $hit | cut -d' ' -f1-3)"; FOUND=1; }; }
  FOUND=0
  area AUTH "$(m "login and session" "login e sessão")"        'login|logout|passw|senha|session|jwt|token|signin|signup|bcrypt|argon|oauth'
  area ACC  "$(m "authorization" "autorização")"           'role|permiss|isadmin|is_admin|authorize|current_user|req\.user|request\.user|tenant|owner|params\.[a-z_]*id|/:[a-z_]*id|<int:|\{[a-z_]*id\}'
  area API  "endpoints"             '(app|router|api|server)\.(get|post|put|patch|delete|all|use|route)\(|@(get|post|put|patch|delete|request)mapping|apiview|viewset|urlpatterns|graphql|route\.(ts|js)$|/api/|(^|/)(routes?|controllers?|views|endpoints?)(/|\.)|multer|upload'
  area WEB  "$(m "browser" "navegador")"             '\.(tsx|jsx|vue|svelte|html|ejs|hbs|erb|blade\.php)$|localstorage|sessionstorage|innerhtml|dangerouslyset|postmessage|set-cookie|cookie|csrf|cors|redirect'
  area NET  "$(m "server and HTTPS" "servidor e HTTPS")"      'nginx|caddy|traefik|dockerfile|compose\.ya?ml|\.tf$|vercel\.json|netlify\.toml|https?\.createserver|helmet|websocket|wss?://|verify=false|rejectunauthorized|trust proxy'
  area DATA "$(m "sensitive data" "dado sensível")"         'cpf|cnpj|email|phone|telefone|address|endereco|birth|nascimento|card|cartao|salary|encrypt|decrypt|cipher|crypto|hash|logger|console\.(log|error)|s3|bucket'
  area INT  "$(m "integrations" "integrações")"           'axios|fetch\(|requests\.|httpx|urllib|http\.client|resttemplate|webhook|stripe|twilio|sendgrid|openai|anthropic|callback|signature'
  area DEP  "$(m "dependencies" "dependências")"          '(^|/)(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|requirements[^/]*\.txt|pyproject\.toml|uv\.lock|poetry\.lock|go\.mod|cargo\.toml|gemfile|composer\.json|pom\.xml)$'
  [ "$FOUND" -eq 0 ] && echo "$(m "No area recognized by the patterns." "Nenhuma área reconhecida pelos padrões.")"
  exit 0
fi

# ─── 1. SECRETS (always runs) ──────────────────────────────────────────────
head_ "$(m "Secrets" "Segredos")"
LEAK=0; SECRETS_OK=0
if have gitleaks; then
  RAN=1
  if [ -d .git ]; then
    gitleaks detect --source . --redact --report-path "$OUT/sec-gitleaks.json" --report-format json > "$OUT/sec-gitleaks.log" 2>&1
  else
    gitleaks detect --source . --no-git --redact --report-path "$OUT/sec-gitleaks.json" --report-format json > "$OUT/sec-gitleaks.log" 2>&1
  fi
  N=$(python3 -c "import json;print(len(json.load(open('$OUT/sec-gitleaks.json'))))" 2>/dev/null || echo "?")
  if [ "$N" = "?" ]; then echo "$(m "gitleaks: ERROR, scan not completed. See $OUT/sec-gitleaks.log" "gitleaks: ERRO, varredura não concluída. Veja $OUT/sec-gitleaks.log")"
  else
    SECRETS_OK=1
    echo "gitleaks: $N $(m "finding(s)" "achado(s)")  → $OUT/sec-gitleaks.json"
    [ "$N" != "0" ] && { LEAK=1; echo "$(m "  WARNING: treat a key that was found as LEAKED. Revoke it and create another." "  ATENÇÃO: chave encontrada deve ser considerada VAZADA. Revogue e gere outra.")"; }
  fi
else
  # Without gitleaks: basic search, only in the current files and for a few formats. Shows the file and the
  # line, never the value.
  B=$(grep -rnIoE --exclude-dir={.git,.tmp,.sdd,node_modules,.venv,venv,dist,build,vendor,.next,coverage,.claude} \
      'AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36}|sk-[A-Za-z0-9_-]{32,}|sk_live_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{20,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----' . 2>/dev/null | cut -d: -f1,2 | sort -u | head -20)
  [ -n "$B" ] && { LEAK=1; echo "$(m "CRITICAL: possible secret in:" "CRÍTICO: possível segredo em:")"; echo "$B" | sed 's/^/  /'; }
  echo "$(m "gitleaks missing: only a basic search was done, without the Git history. This does NOT confirm the absence of secrets." "gitleaks ausente: feita só uma busca básica, sem o histórico do Git. Isto NÃO confirma ausência de segredos.")"
  MISSING+=("$(m "gitleaks — secrets in the code and Git history — https://github.com/gitleaks/gitleaks" "gitleaks — segredos no código e no histórico do Git — https://github.com/gitleaks/gitleaks")")
fi

# .env versioned by mistake
if [ -d .git ]; then
  TRACKED=$(git ls-files 2>/dev/null | grep -E '(^|/)\.env($|\.)' | grep -v '\.example' || true)
  [ -n "$TRACKED" ] && { LEAK=1; echo "$(m "CRITICAL: .env file tracked by Git:" "CRÍTICO: arquivo .env rastreado pelo Git:")"; echo "$TRACKED" | sed 's/^/  /'; }
fi

if [ "$QUICK" -eq 1 ]; then
  [ "$SECRETS_OK" -eq 0 ] && { echo; echo "$(m "Install gitleaks: https://github.com/gitleaks/gitleaks" "Instale o gitleaks: https://github.com/gitleaks/gitleaks")"; }
  echo; echo "$(m "Quick mode. For the full scan: ./scripts/security-scan.sh" "Modo rápido. Para a varredura completa: ./scripts/security-scan.sh")"
  [ "$LEAK" -eq 1 ] && exit 1
  [ "$SECRETS_OK" -eq 0 ] && exit 3
  exit 0
fi

# ─── 2. SAST ────────────────────────────────────────────────────────────────
head_ "$(m "Static analysis" "Análise estática")"
if have opengrep; then
  RAN=1
  opengrep scan --config auto --exclude .tmp --exclude .sdd --sarif-output="$OUT/sec-opengrep.sarif" . > "$OUT/sec-opengrep.log" 2>&1
  N=$(python3 -c "import json;d=json.load(open('$OUT/sec-opengrep.sarif'));print(sum(len(r['results']) for r in d['runs']))" 2>/dev/null || echo "?")
  echo "opengrep: $N $(m "finding(s)" "achado(s)")  → $OUT/sec-opengrep.sarif"
elif have semgrep; then
  RAN=1
  semgrep --config auto --sarif -o "$OUT/sec-opengrep.sarif" . > "$OUT/sec-semgrep.log" 2>&1
  echo "semgrep: $(m "report in" "relatório em") $OUT/sec-opengrep.sarif"
else
  MISSING+=("$(m "opengrep — static analysis for many languages — https://github.com/opengrep/opengrep" "opengrep — SAST multi-linguagem, fork livre da Semgrep — https://github.com/opengrep/opengrep")")
fi

if { [ -f pyproject.toml ] || [ -f requirements.txt ]; } && have bandit; then
  RAN=1
  bandit -r . -ll -f json -o "$OUT/sec-bandit.json" -x ./.venv,./node_modules,./tests > /dev/null 2>&1
  N=$(python3 -c "import json;print(len(json.load(open('$OUT/sec-bandit.json'))['results']))" 2>/dev/null || echo "?")
  echo "bandit: $N $(m "finding(s) of medium/high severity" "achado(s) de severidade média/alta")  → $OUT/sec-bandit.json"
elif [ -f pyproject.toml ] || [ -f requirements.txt ]; then
  MISSING+=("$(m "bandit — static analysis for Python — pip install bandit" "bandit — SAST para Python — pip install bandit")")
fi

# ─── 3. DEPENDENCIES ────────────────────────────────────────────────────────
head_ "$(m "Dependencies" "Dependências")"
OSV=0
if have osv-scanner; then
  osv_run; case $? in 0|1) RAN=1; OSV=1 ;; esac
else
  MISSING+=("$(m "osv-scanner — vulnerabilities in dependencies, many languages — https://google.github.io/osv-scanner" "osv-scanner — vulnerabilidades em dependências, várias linguagens — https://google.github.io/osv-scanner")")
fi
# The tools per language run only if osv-scanner did not cover them.
if [ "$OSV" -eq 0 ]; then
if [ -f package.json ] && [ ! -f package-lock.json ]; then
  echo "$(m "npm audit: no package-lock.json, not executed. With pnpm or yarn, use the manager's own audit." "npm audit: sem package-lock.json, não executado. Com pnpm ou yarn, use o audit do próprio gerenciador.")"
elif [ -f package.json ] && have npm; then
  RAN=1
  npm audit --json > "$OUT/sec-npm.json" 2>/dev/null
  SEC_L="$SDD_L" SEC_NPM="$OUT/sec-npm.json" python3 - << 'PY' 2>/dev/null || echo "npm audit: $OUT/sec-npm.json"
import json, os
d = json.load(open(os.environ['SEC_NPM'])); pt = os.environ['SEC_L'] == 'pt-BR'
if 'metadata' not in d:
    print("npm audit: ERRO, não concluído:" if pt else "npm audit: ERROR, not completed:", str(d.get('message') or d.get('error'))[:120]); raise SystemExit
v = d['metadata'].get('vulnerabilities', {})
c, h, o = (v.get(k, 0) for k in ('critical', 'high', 'moderate'))
print(f"npm audit: crítica={c} alta={h} média={o}" if pt else f"npm audit: critical={c} high={h} moderate={o}")
print("  Vulnerabilidade só em devDependencies raramente é explorável em produção." if pt else "  A vulnerability only in devDependencies is rarely exploitable in production.")
PY
fi
{ [ -f pyproject.toml ] || [ -f requirements.txt ]; } && { have pip-audit && { RAN=1; pip-audit > "$OUT/sec-pipaudit.log" 2>&1; echo "pip-audit: $(grep -c '^' "$OUT/sec-pipaudit.log") $(m "line(s)" "linha(s)") → $OUT/sec-pipaudit.log"; } || MISSING+=("$(m "pip-audit — vulnerabilities in Python dependencies — pip install pip-audit" "pip-audit — vulnerabilidades em dependências Python — pip install pip-audit")"); }
[ -f go.mod ] && { have govulncheck && { RAN=1; govulncheck ./... > "$OUT/sec-govuln.log" 2>&1; echo "govulncheck → $OUT/sec-govuln.log"; } || MISSING+=("govulncheck — go install golang.org/x/vuln/cmd/govulncheck@latest"); }
[ -f Cargo.toml ] && { have cargo-audit && { RAN=1; cargo audit > "$OUT/sec-cargoaudit.log" 2>&1; echo "cargo-audit → $OUT/sec-cargoaudit.log"; } || MISSING+=("cargo-audit — cargo install cargo-audit"); }

fi

# ─── 4. CONFIGURATION HINTS ───────────
head_ "$(m "Configuration" "Configuração")"
# Excludes the flow's own tools, which contain the patterns being searched.
hint() { local label="$1" pat="$2"; local r
  r=$(grep -rIl \
        --exclude-dir={.git,.tmp,.sdd,node_modules,.venv,venv,dist,build,vendor,__pycache__,.next,coverage} \
        --exclude-dir={scripts,.claude,.spec,.agents,referencias,references} \
        -E "$pat" . 2>/dev/null | head -5)
  [ -n "$r" ] && { echo "$label:"; echo "$r" | sed 's/^/  /'; }; }

hint "$(m "service_role or admin key: check that it is server code (ACC-08)" "service_role ou chave de admin: confira se é código do servidor (ACC-08)")" 'service_role|SERVICE_ROLE_KEY'
hint "$(m "CORS open to any origin (WEB-07)" "CORS liberado para qualquer origem (WEB-07)")" 'Access-Control-Allow-Origin.{0,10}\*|origin.{0,5}:.{0,5}["'"'"']\*'
hint "$(m "DEBUG on (NET-06)" "DEBUG ligado (NET-06)")" 'DEBUG[[:space:]]*=[[:space:]]*True|NODE_ENV.{0,5}development'
hint "$(m "possible key in a client variable (WEB-03)" "possível chave em variável do cliente (WEB-03)")" 'VITE_[A-Z_]*(KEY|SECRET|TOKEN)|NEXT_PUBLIC_[A-Z_]*(KEY|SECRET|TOKEN)|REACT_APP_[A-Z_]*(KEY|SECRET)'
hint "$(m "SQL built by concatenation (API-05)" "SQL montado por concatenação (API-05)")" 'execute\(.*(\+|%s.*%|f")|query\(.*\$\{'
hint "$(m "rendering without escaping (WEB-04)" "renderização sem escape (WEB-04)")" 'dangerouslySetInnerHTML|v-html|innerHTML[[:space:]]*='
hint "$(m "certificate validation off (NET-05)" "validação de certificado desligada (NET-05)")" 'verify[[:space:]]*=[[:space:]]*False|rejectUnauthorized.{0,4}false|InsecureSkipVerify.{0,4}true|NODE_TLS_REJECT_UNAUTHORIZED'
hint "$(m "CSRF protection off (WEB-05)" "proteção CSRF desligada (WEB-05)")" 'csrf_exempt|csrf\(\)\.disable|csrf.{0,12}:[[:space:]]*false'
hint "$(m "token in browser storage (WEB-08)" "token em armazenamento do navegador (WEB-08)")" '(localStorage|sessionStorage)\.setItem\(.{0,30}([Tt]oken|[Jj]wt)'
hint "$(m "weak cipher or hash (AUTH-01, DATA-07)" "cifra ou hash fraco (AUTH-01, DATA-07)")" 'MODE_ECB|aes-[0-9]+-ecb|createCipher\(|createHash\(.{1,2}(md5|sha1)|hashlib\.(md5|sha1)\('
hint "$(m "JWT read without checking the signature (AUTH-07)" "JWT lido sem conferir assinatura (AUTH-07)")" 'jwt\.decode\(|verify_signature.{0,5}False|algorithms?.{0,6}none'
hint "$(m "predictable random value (DATA-06)" "valor aleatório previsível (DATA-06)")" '([Tt]oken|[Ss]ecret|[Cc]ode|[Oo]tp).{0,30}Math\.random|random\.(randint|choice)\(.*([Tt]oken|[Cc]ode)'
hint "$(m "request body in the log (DATA-02)" "corpo da requisição no log (DATA-02)")" '(console\.(log|info|error)|logger?\.[a-z]+)\(.{0,40}(req\.body|req\.headers|request\.(data|body|headers)|password|senha)'
hint "$(m "whole body written to the database (ACC-05)" "corpo inteiro gravado no banco (ACC-05)")" '(create|update|insert|save)[A-Za-z]*\(.{0,30}(req\.body|\*\*request\.(data|json))|fields[[:space:]]*=[[:space:]]*.__all__'

# ─── summary ─────────────────────────────────────────────────────────────────
echo
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "$(m "─── Missing tools (suggestion) ───" "─── Ferramentas ausentes (sugestão, não instale sem decidir) ───")"
  printf '  %s\n' "${MISSING[@]}"
fi
[ "$RAN" -eq 0 ] && { echo; echo "$(m "No scanner installed. Install at least gitleaks." "Nenhum scanner instalado. Instale ao menos o gitleaks.")"; exit 3; }
echo
echo "$(m "Reports in $OUT/sec-*. Read them by excerpt; never dump the whole file." "Relatórios em $OUT/sec-*. Leia por recorte, nunca despeje o arquivo inteiro.")"
echo "$(m "Not covered by scanners: authorization (ACC), business rules (API-12, API-13) and the running server (http-check.sh)." "Não coberto por scanner: autorização (ACC), regras de negócio (API-12, API-13) e servidor no ar (http-check.sh).")"
[ "$LEAK" -eq 1 ] && exit 1
[ "$SECRETS_OK" -eq 0 ] && exit 3
exit 0
