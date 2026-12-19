#!/usr/bin/env bash
# Varredura de segurança. Roda apenas o que JÁ estiver instalado.
# NUNCA instala nada: instalar altera o ambiente e pode conflitar com o
# gerenciador de pacotes do usuário. Ferramenta ausente vira sugestão.
#
#   ./scripts/security-scan.sh            varredura completa
#   ./scripts/security-scan.sh --quick    só segredos (rápido)
#   ./scripts/security-scan.sh --areas [base]   áreas de segurança tocadas pelos arquivos
#                                         alterados desde a base (padrão: main)
#
# Saída: 0 = rodou, sem segredo · 1 = segredo ou .env versionado · 3 = scanner de segredos
# ausente ou com erro (no modo completo: nenhum scanner instalado). Achados dos demais scanners
# não mudam o código de saída: exigem leitura.
#
# Toda saída detalhada vai para .tmp/sec-* (no projeto, fora do Git). O terminal recebe
# só contagem. Não usamos /tmp: agentes em worktrees paralelas sobrescreveriam um ao outro.
set -uo pipefail

QUICK=0
[ "${1:-}" = "--quick" ] && QUICK=1
OUT="${SDD_TMP:-.tmp}"
mkdir -p "$OUT"
RAN=0
MISSING=()

have() { command -v "$1" >/dev/null 2>&1; }
head_() { echo; echo "─── $1 ───"; }

# ─── 0. ÁREAS TOCADAS ───────────────────────────────────────────────────────
# Busca por padrões no nome e no conteúdo dos arquivos alterados. Serve para decidir quais
# controles auditar; não encontra falhas. Pode errar nos dois sentidos.
if [ "${1:-}" = "--areas" ]; then
  git rev-parse --git-dir >/dev/null 2>&1 || { echo "Sem Git: informe as áreas manualmente."; exit 3; }
  BASE="${2:-}"
  if [ -z "$BASE" ]; then
    for b in origin/main main origin/master master; do
      git rev-parse -q --verify "$b" >/dev/null 2>&1 && { BASE=$b; break; }
    done
  fi
  MB=$(git merge-base HEAD "${BASE:-HEAD}" 2>/dev/null || echo "")
  FILES=$( { [ -n "$MB" ] && git diff --name-only --diff-filter=d "$MB"; git ls-files --others --exclude-standard; } 2>/dev/null \
    | grep -vE '^(\.spec|\.claude|\.agents|\.sdd|docs|referencias|scripts)/|\.(md|png|jpe?g|svg|gif|ico|woff2?|pdf)$' | sort -u)
  [ -z "$FILES" ] && { echo "Nenhum arquivo de código alterado em relação a ${BASE:-HEAD}."; exit 0; }
  echo "Base: ${BASE:-HEAD} · $(echo "$FILES" | wc -l | tr -d ' ') arquivo(s)"
  area() { local id="$1" desc="$2" pat="$3" hit=""
    while IFS= read -r f; do
      { echo "$f" | grep -qiE "$pat" || grep -qIiE "$pat" "$f" 2>/dev/null; } && hit="$hit $f"
    done <<< "$FILES"
    [ -n "$hit" ] && { printf '%-5s %-24s %s\n' "$id" "$desc" "$(echo $hit | cut -d' ' -f1-3)"; FOUND=1; }; }
  FOUND=0
  area AUTH "login e sessão"        'login|logout|passw|senha|session|jwt|token|signin|signup|bcrypt|argon|oauth'
  area ACES "autorização"           'role|permiss|isadmin|is_admin|authorize|current_user|req\.user|request\.user|tenant|owner|params\.[a-z_]*id|/:[a-z_]*id|<int:|\{[a-z_]*id\}'
  area API  "endpoints"             '(app|router|api|server)\.(get|post|put|patch|delete|all|use|route)\(|@(get|post|put|patch|delete|request)mapping|apiview|viewset|urlpatterns|graphql|route\.(ts|js)$|/api/|(^|/)(routes?|controllers?|views|endpoints?)(/|\.)|multer|upload'
  area NAV  "navegador"             '\.(tsx|jsx|vue|svelte|html|ejs|hbs|erb|blade\.php)$|localstorage|sessionstorage|innerhtml|dangerouslyset|postmessage|set-cookie|cookie|csrf|cors|redirect'
  area REDE "servidor e HTTPS"      'nginx|caddy|traefik|dockerfile|compose\.ya?ml|\.tf$|vercel\.json|netlify\.toml|https?\.createserver|helmet|websocket|wss?://|verify=false|rejectunauthorized|trust proxy'
  area DADO "dado sensível"         'cpf|cnpj|email|phone|telefone|address|endereco|birth|nascimento|card|cartao|salary|encrypt|decrypt|cipher|crypto|hash|logger|console\.(log|error)|s3|bucket'
  area INT  "integrações"           'axios|fetch\(|requests\.|httpx|urllib|http\.client|resttemplate|webhook|stripe|twilio|sendgrid|openai|anthropic|callback|signature'
  area DEP  "dependências"          '(^|/)(package(-lock)?\.json|pnpm-lock\.yaml|yarn\.lock|requirements[^/]*\.txt|pyproject\.toml|uv\.lock|poetry\.lock|go\.mod|cargo\.toml|gemfile|composer\.json|pom\.xml)$'
  [ "$FOUND" -eq 0 ] && echo "Nenhuma área reconhecida pelos padrões."
  exit 0
fi

# ─── 1. SEGREDOS (sempre roda) ──────────────────────────────────────────────
head_ "Segredos"
LEAK=0; SECRETS_OK=0
if have gitleaks; then
  RAN=1
  if [ -d .git ]; then
    gitleaks detect --source . --redact --report-path "$OUT/sec-gitleaks.json" --report-format json > "$OUT/sec-gitleaks.log" 2>&1
  else
    gitleaks detect --source . --no-git --redact --report-path "$OUT/sec-gitleaks.json" --report-format json > "$OUT/sec-gitleaks.log" 2>&1
  fi
  N=$(python3 -c "import json;print(len(json.load(open('$OUT/sec-gitleaks.json'))))" 2>/dev/null || echo "?")
  if [ "$N" = "?" ]; then echo "gitleaks: ERRO, varredura não concluída. Veja $OUT/sec-gitleaks.log"
  else
    SECRETS_OK=1
    echo "gitleaks: $N achado(s)  → $OUT/sec-gitleaks.json"
    [ "$N" != "0" ] && { LEAK=1; echo "  ATENÇÃO: chave encontrada deve ser considerada VAZADA. Revogue e gere outra."; }
  fi
else
  # Sem gitleaks: busca básica, só nos arquivos atuais e em poucos formatos. Mostra o arquivo
  # e a linha, nunca o valor.
  B=$(grep -rnIoE --exclude-dir={.git,.tmp,.sdd,node_modules,.venv,venv,dist,build,vendor,.next,coverage,.claude} \
      'AKIA[0-9A-Z]{16}|gh[pousr]_[A-Za-z0-9]{36}|sk-[A-Za-z0-9_-]{32,}|sk_live_[A-Za-z0-9]{20,}|xox[baprs]-[A-Za-z0-9-]{20,}|AIza[0-9A-Za-z_-]{35}|-----BEGIN [A-Z ]*PRIVATE KEY-----' . 2>/dev/null | cut -d: -f1,2 | sort -u | head -20)
  [ -n "$B" ] && { LEAK=1; echo "CRÍTICO: possível segredo em:"; echo "$B" | sed 's/^/  /'; }
  echo "gitleaks ausente: feita só uma busca básica, sem o histórico do Git. Isto NÃO confirma ausência de segredos."
  MISSING+=("gitleaks — segredos no código e no histórico do Git — https://github.com/gitleaks/gitleaks")
fi

# .env versionado por engano
if [ -d .git ]; then
  TRACKED=$(git ls-files 2>/dev/null | grep -E '(^|/)\.env($|\.)' | grep -v '\.example' || true)
  [ -n "$TRACKED" ] && { LEAK=1; echo "CRÍTICO: arquivo .env rastreado pelo Git:"; echo "$TRACKED" | sed 's/^/  /'; }
fi

if [ "$QUICK" -eq 1 ]; then
  [ "$SECRETS_OK" -eq 0 ] && { echo; echo "Instale o gitleaks: https://github.com/gitleaks/gitleaks"; }
  echo; echo "Modo rápido. Para a varredura completa: ./scripts/security-scan.sh"
  [ "$LEAK" -eq 1 ] && exit 1
  [ "$SECRETS_OK" -eq 0 ] && exit 3
  exit 0
fi

# ─── 2. SAST ────────────────────────────────────────────────────────────────
head_ "Análise estática"
if have opengrep; then
  RAN=1
  opengrep scan --config auto --exclude .tmp --exclude .sdd --sarif-output="$OUT/sec-opengrep.sarif" . > "$OUT/sec-opengrep.log" 2>&1
  N=$(python3 -c "import json;d=json.load(open('$OUT/sec-opengrep.sarif'));print(sum(len(r['results']) for r in d['runs']))" 2>/dev/null || echo "?")
  echo "opengrep: $N achado(s)  → $OUT/sec-opengrep.sarif"
elif have semgrep; then
  RAN=1
  semgrep --config auto --sarif -o "$OUT/sec-opengrep.sarif" . > "$OUT/sec-semgrep.log" 2>&1
  echo "semgrep: relatório em $OUT/sec-opengrep.sarif"
else
  MISSING+=("opengrep — SAST multi-linguagem, fork livre da Semgrep — https://github.com/opengrep/opengrep")
fi

if { [ -f pyproject.toml ] || [ -f requirements.txt ]; } && have bandit; then
  RAN=1
  bandit -r . -ll -f json -o "$OUT/sec-bandit.json" -x ./.venv,./node_modules,./tests > /dev/null 2>&1
  N=$(python3 -c "import json;print(len(json.load(open('$OUT/sec-bandit.json'))['results']))" 2>/dev/null || echo "?")
  echo "bandit: $N achado(s) de severidade média/alta  → $OUT/sec-bandit.json"
elif [ -f pyproject.toml ] || [ -f requirements.txt ]; then
  MISSING+=("bandit — SAST para Python — pip install bandit")
fi

# ─── 3. DEPENDÊNCIAS ────────────────────────────────────────────────────────
head_ "Dependências"
OSV=0
if have osv-scanner; then
  osv-scanner scan -r --format json --output-file "$OUT/sec-osv.json" . > "$OUT/sec-osv.log" 2>&1; RC=$?
  case $RC in
    0|1) RAN=1; OSV=1
         SEC_OSV="$OUT/sec-osv.json" python3 - << 'PY' 2>/dev/null || echo "osv-scanner: veja $OUT/sec-osv.json"
import json, os
g = [x for r in json.load(open(os.environ['SEC_OSV'])).get('results') or [] for p in r['packages'] for x in p.get('groups') or []]
alta = sum(float(x.get('max_severity') or 0) >= 7 for x in g)
print(f"osv-scanner: {len(g)} vulnerabilidade(s), {alta} alta(s) ou crítica(s)")
PY
         ;;
    128) echo "osv-scanner: nenhum lockfile encontrado. Dependências NÃO verificadas." ;;
    *)   echo "osv-scanner: ERRO ($RC). Veja $OUT/sec-osv.log" ;;
  esac
else
  MISSING+=("osv-scanner — vulnerabilidades em dependências, várias linguagens — https://google.github.io/osv-scanner")
fi
# As ferramentas por linguagem só rodam se o osv-scanner não cobriu.
if [ "$OSV" -eq 0 ]; then
if [ -f package.json ] && [ ! -f package-lock.json ]; then
  echo "npm audit: sem package-lock.json, não executado. Com pnpm ou yarn, use o audit do próprio gerenciador."
elif [ -f package.json ] && have npm; then
  RAN=1
  npm audit --json > "$OUT/sec-npm.json" 2>/dev/null
  SEC_NPM="$OUT/sec-npm.json" python3 - << 'PY' 2>/dev/null || echo "npm audit: veja $OUT/sec-npm.json"
import json, os
d = json.load(open(os.environ['SEC_NPM']))
if 'metadata' not in d:
    print("npm audit: ERRO, não concluído:", str(d.get('message') or d.get('error'))[:120]); raise SystemExit
v = d['metadata'].get('vulnerabilities', {})
print(f"npm audit: crítica={v.get('critical',0)} alta={v.get('high',0)} média={v.get('moderate',0)}")
print("  Vulnerabilidade só em devDependencies raramente é explorável em produção.")
PY
fi
{ [ -f pyproject.toml ] || [ -f requirements.txt ]; } && { have pip-audit && { RAN=1; pip-audit > "$OUT/sec-pipaudit.log" 2>&1; echo "pip-audit: $(grep -c '^' "$OUT/sec-pipaudit.log") linha(s) → $OUT/sec-pipaudit.log"; } || MISSING+=("pip-audit — vulnerabilidades em dependências Python — pip install pip-audit"); }
[ -f go.mod ] && { have govulncheck && { RAN=1; govulncheck ./... > "$OUT/sec-govuln.log" 2>&1; echo "govulncheck → $OUT/sec-govuln.log"; } || MISSING+=("govulncheck — go install golang.org/x/vuln/cmd/govulncheck@latest"); }
[ -f Cargo.toml ] && { have cargo-audit && { RAN=1; cargo audit > "$OUT/sec-cargoaudit.log" 2>&1; echo "cargo-audit → $OUT/sec-cargoaudit.log"; } || MISSING+=("cargo-audit — cargo install cargo-audit"); }

fi

# ─── 4. PISTAS DE CONFIGURAÇÃO (grep barato, alta taxa de acerto) ───────────
head_ "Configuração"
# Exclui a própria ferramentaria do fluxo: procurar padrão perigoso dentro do
# script que procura padrão perigoso só gera falso positivo.
hint() { local label="$1" pat="$2"; local r
  r=$(grep -rIl \
        --exclude-dir={.git,.tmp,.sdd,node_modules,.venv,venv,dist,build,vendor,__pycache__,.next,coverage} \
        --exclude-dir={scripts,.claude,.spec,.agents,referencias} \
        -E "$pat" . 2>/dev/null | head -5)
  [ -n "$r" ] && { echo "$label:"; echo "$r" | sed 's/^/  /'; }; }

hint "service_role ou chave de admin: confira se é código do servidor (ACES-08)" 'service_role|SERVICE_ROLE_KEY'
hint "CORS liberado para qualquer origem (NAV-07)" 'Access-Control-Allow-Origin.{0,10}\*|origin.{0,5}:.{0,5}["'"'"']\*'
hint "DEBUG ligado (REDE-06)" 'DEBUG[[:space:]]*=[[:space:]]*True|NODE_ENV.{0,5}development'
hint "possível chave em variável do cliente (NAV-03)" 'VITE_[A-Z_]*(KEY|SECRET|TOKEN)|NEXT_PUBLIC_[A-Z_]*(KEY|SECRET|TOKEN)|REACT_APP_[A-Z_]*(KEY|SECRET)'
hint "SQL montado por concatenação (API-05)" 'execute\(.*(\+|%s.*%|f")|query\(.*\$\{'
hint "renderização sem escape (NAV-04)" 'dangerouslySetInnerHTML|v-html|innerHTML[[:space:]]*='
hint "validação de certificado desligada (REDE-05)" 'verify[[:space:]]*=[[:space:]]*False|rejectUnauthorized.{0,4}false|InsecureSkipVerify.{0,4}true|NODE_TLS_REJECT_UNAUTHORIZED'
hint "proteção CSRF desligada (NAV-05)" 'csrf_exempt|csrf\(\)\.disable|csrf.{0,12}:[[:space:]]*false'
hint "token em armazenamento do navegador (NAV-08)" '(localStorage|sessionStorage)\.setItem\(.{0,30}([Tt]oken|[Jj]wt)'
hint "cifra ou hash fraco (AUTH-01, DADO-07)" 'MODE_ECB|aes-[0-9]+-ecb|createCipher\(|createHash\(.{1,2}(md5|sha1)|hashlib\.(md5|sha1)\('
hint "JWT lido sem conferir assinatura (AUTH-07)" 'jwt\.decode\(|verify_signature.{0,5}False|algorithms?.{0,6}none'
hint "valor aleatório previsível (DADO-06)" '([Tt]oken|[Ss]ecret|[Cc]ode|[Oo]tp).{0,30}Math\.random|random\.(randint|choice)\(.*([Tt]oken|[Cc]ode)'
hint "corpo da requisição no log (DADO-02)" '(console\.(log|info|error)|logger?\.[a-z]+)\(.{0,40}(req\.body|req\.headers|request\.(data|body|headers)|password|senha)'
hint "corpo inteiro gravado no banco (ACES-05)" '(create|update|insert|save)[A-Za-z]*\(.{0,30}(req\.body|\*\*request\.(data|json))|fields[[:space:]]*=[[:space:]]*.__all__'

# ─── resumo ─────────────────────────────────────────────────────────────────
echo
if [ ${#MISSING[@]} -gt 0 ]; then
  echo "─── Ferramentas ausentes (sugestão, não instale sem decidir) ───"
  printf '  %s\n' "${MISSING[@]}"
fi
[ "$RAN" -eq 0 ] && { echo; echo "Nenhum scanner instalado. Instale ao menos o gitleaks."; exit 3; }
echo
echo "Relatórios em $OUT/sec-*. Leia por recorte, nunca despeje o arquivo inteiro."
echo "Não coberto por scanner: autorização (ACES), regras de negócio (API-12, API-13) e servidor no ar (http-check.sh)."
[ "$LEAK" -eq 1 ] && exit 1
[ "$SECRETS_OK" -eq 0 ] && exit 3
exit 0
