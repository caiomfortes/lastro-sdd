#!/usr/bin/env bash
# Checks, with the application RUNNING, what reading the code does not confirm: HTTPS, headers, cookies,
# CORS, methods, exposed files and request limit.
#
#   ./scripts/http-check.sh http://localhost:3000
#   ./scripts/http-check.sh http://localhost:3000 --limit /api/login [N]
#   ./scripts/http-check.sh https://my-app.com --external
#
# --external  required outside localhost. Use it only on your own server or with authorization.
#             Makes about 20 requests, sends no data and does not try to exploit flaws.
# --limit     sends N (default 20) POSTs with an invalid credential and expects 429. Only on localhost.
# --externo and --limite, from versions up to 3.9, are still accepted.
#
# Exit: 0 = no FAIL · 1 = there is a FAIL · 2 = incorrect use or unreachable server
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

uso() { sed -n '5,7p' "$0" | sed 's/^# *//'; exit 2; }
URL="${1:-}"; [ -z "$URL" ] && uso; shift
EXT=0; ROTA=""; N=20
while [ $# -gt 0 ]; do case "$1" in
  --external|--externo) EXT=1 ;;
  --limit|--limite) ROTA="${2:-}"; [ -z "$ROTA" ] && uso; shift; [[ "${2:-}" =~ ^[0-9]+$ ]] && { N="$2"; shift; } ;;
  *) uso ;;
esac; shift; done

[[ "$URL" =~ ^(https?)://(\[::1\]|[A-Za-z0-9.-]+)(:[0-9]+)?(/[^[:space:]@]*)?$ ]] || { echo "$(m "Invalid URL." "URL inválida.")"; uso; }
PROTO="${BASH_REMATCH[1]}"; HOST="${BASH_REMATCH[2]}"; PORT="${BASH_REMATCH[3]:-}"
ORIG="$PROTO://$HOST$PORT"
LOCAL=0; case "$HOST" in localhost|127.0.0.1|"[::1]") LOCAL=1 ;; esac
if [ "$LOCAL" -eq 0 ] && [ "$EXT" -eq 0 ]; then
  echo "$(m "External address. If the server is yours or you are authorized, add --external." "Endereço externo. Se o servidor é seu ou você tem autorização, acrescente --externo.")"; exit 2; fi
if [ "$LOCAL" -eq 0 ] && [ -n "$ROTA" ]; then echo "$(m "--limit works only on localhost." "--limite só funciona em localhost.")"; exit 2; fi
[ "$N" -gt 100 ] && N=100

FAIL=0
ok()    { printf 'OK     %-8s %s\n' "$1" "$2"; }
falha() { printf '%-6s %-8s %s\n' "$(m FAIL FALHA)" "$1" "$2"; FAIL=$((FAIL + 1)); }
info()  { printf 'INFO   %-8s %s\n' "$1" "$2"; }
req()   { curl -s -m 10 --max-redirs 0 -g "$@"; }
code()  { req -o /dev/null -w '%{http_code}' "$@"; }

H=$(req -D - -o /dev/null "$URL" | tr -d '\r')
[ -z "$H" ] && { echo "$(m "No response from $URL" "Sem resposta de $URL")"; exit 2; }
hdr() { echo "$H" | grep -i "^$1:" | head -1 | cut -d: -f2- | sed 's/^ *//'; }
echo "$(m Target Alvo): $URL · $(echo "$H" | head -1)"; echo

# ─── HTTPS ──────────────────────────────────────────────────────────────────
if [ "$LOCAL" -eq 1 ]; then info NET-01 "$(m "HTTPS, HSTS and TLS do not apply to localhost. Run it on the published address." "HTTPS, HSTS e TLS não se aplicam ao localhost. Rode no endereço publicado.")"
else
  if [ "$PROTO" = http ]; then falha NET-01 "$(m "the address given uses HTTP" "o endereço informado usa HTTP")"; fi
  if [ -z "$PORT" ]; then
    L=$(req -D - -o /dev/null "http://$HOST/" | tr -d '\r' | grep -i '^location:' | head -1)
    C=$(code "http://$HOST/")
    case "$C" in
      000) ok NET-01 "$(m "HTTP does not respond" "HTTP não responde")" ;;
      30*) echo "$L" | grep -qi 'https://' && ok NET-01 "$(m "HTTP redirects to HTTPS" "HTTP redireciona para HTTPS")" || falha NET-01 "$(m "HTTP redirects, but not to HTTPS" "HTTP redireciona, mas não para HTTPS")" ;;
      *)   falha NET-01 "$(m "HTTP responds $C without redirecting" "HTTP responde $C sem redirecionar")" ;;
    esac
  fi
  if [ "$PROTO" = https ]; then
    M=$(hdr strict-transport-security | grep -oiE 'max-age="?[0-9]+' | grep -oE '[0-9]+' || true)
    if [ -z "$M" ]; then falha NET-03 "$(m "no Strict-Transport-Security" "sem Strict-Transport-Security")"
    elif [ "$M" -lt 31536000 ]; then falha NET-03 "$(m "HSTS of $M s, less than 1 year" "HSTS de $M s, menor que 1 ano")"; else ok NET-03 "$(m "HSTS of $M s" "HSTS de $M s")"; fi
    curl -s -m 10 -o /dev/null --tlsv1.2 "$ORIG/" && ok NET-04 "$(m "TLS 1.2 or higher accepted" "TLS 1.2 ou superior aceito")"
    curl -s -m 10 -o /dev/null --tlsv1.0 --tls-max 1.1 "$ORIG/"; R=$?
    case $R in
      0) falha NET-04 "$(m "the server accepts TLS 1.1 or earlier" "o servidor aceita TLS 1.1 ou anterior")" ;;
      35) info NET-04 "$(m "TLS 1.1 not negotiated. The local curl may also have refused it" "TLS 1.1 não negociado. O curl local também pode tê-lo recusado")" ;;
      *) info NET-04 "$(m "could not test old TLS (curl $R)" "não foi possível testar TLS antigo (curl $R)")" ;;
    esac
  fi
fi

# ─── headers ───────────────────────────────────────────────────────────────
CSP=$(hdr content-security-policy)
[ "$(hdr x-content-type-options | tr 'A-Z' 'a-z')" = nosniff ] && ok WEB-11 "X-Content-Type-Options: nosniff" || falha WEB-11 "$(m "no X-Content-Type-Options: nosniff" "sem X-Content-Type-Options: nosniff")"
if hdr content-type | grep -qi html; then
  if [ -z "$CSP" ]; then falha WEB-11 "$(m "no Content-Security-Policy" "sem Content-Security-Policy")"
  elif echo "$CSP" | grep -qE "unsafe-inline|unsafe-eval"; then info WEB-11 "$(m "CSP present, with unsafe-inline or unsafe-eval" "CSP presente, com unsafe-inline ou unsafe-eval")"; else ok WEB-11 "$(m "Content-Security-Policy present" "Content-Security-Policy presente")"; fi
  if echo "$CSP" | grep -q frame-ancestors || [ -n "$(hdr x-frame-options)" ]; then ok WEB-11 "$(m "protection against framing" "proteção contra incorporação em frame")"; else falha WEB-11 "$(m "no frame-ancestors or X-Frame-Options" "sem frame-ancestors nem X-Frame-Options")"; fi
fi
[ -n "$(hdr referrer-policy)" ] && ok WEB-11 "$(m "Referrer-Policy present" "Referrer-Policy presente")" || falha WEB-11 "$(m "no Referrer-Policy" "sem Referrer-Policy")"
V="$(hdr server) $(hdr x-powered-by)"; echo "$V" | grep -qE '[0-9]+\.[0-9]|[A-Za-z]{3,}.*(Express|PHP|ASP)|Express' && info NET-06 "$(m "the server reveals technology or version: $V" "servidor informa tecnologia ou versão: $V")"

# ─── cookies (shows the name, never the value) ─────────────────────────────────
CK=$(echo "$H" | grep -i '^set-cookie:' | cut -d: -f2- || true)
if [ -z "$CK" ]; then info WEB-06 "$(m "no cookies in this response. Also check the login response" "nenhum cookie nesta resposta. Confira também a resposta do login")"
else while IFS= read -r c; do
  nome=$(echo "$c" | cut -d= -f1 | tr -d ' '); falta=""
  for a in HttpOnly Secure SameSite; do echo "$c" | grep -qi "; *$a" || falta="$falta $a"; done
  [ -z "$falta" ] && ok WEB-06 "cookie $nome" && continue
  echo "$nome" | grep -qiE 'sess|auth|token|jwt|sid' && falha WEB-06 "$(m "cookie $nome without:$falta" "cookie $nome sem:$falta")" || info WEB-06 "$(m "cookie $nome without:$falta. FAIL if it is a session cookie" "cookie $nome sem:$falta. Falha, se for de sessão")"
done <<< "$CK"; fi

# ─── CORS and methods ─────────────────────────────────────────────────────────
O="https://unknown-origin.example"
R=$(req -D - -o /dev/null -H "Origin: $O" "$URL" | tr -d '\r')
A=$(echo "$R" | grep -i '^access-control-allow-origin:' | cut -d: -f2- | tr -d ' ')
CR=$(echo "$R" | grep -ic '^access-control-allow-credentials: *true' || true)
if [ "$A" = "$O" ]; then [ "$CR" -gt 0 ] && falha WEB-07 "$(m "CORS accepts any origin, with credentials" "CORS aceita qualquer origem, com credenciais")" || falha WEB-07 "$(m "CORS reflects any origin" "CORS reflete qualquer origem")"
elif [ "$A" = "*" ]; then info WEB-07 "$(m "CORS with *. Acceptable only for public content" "CORS com *. Aceitável só para conteúdo público")"
else ok WEB-07 "$(m "an unknown origin is not accepted" "origem desconhecida não é aceita")"; fi
T=$(code -X TRACE "$URL"); [ "$T" = 200 ] && falha API-03 "$(m "TRACE method enabled" "método TRACE ativo")" || ok API-03 "$(m "TRACE refused ($T)" "TRACE recusado ($T)")"

# ─── files and routes that should not respond ────────────────────────────
# A single-page application returns 200 with HTML for any path: check the content, not only the status.
expo() { local id="$1" path="$2" pat="$3" b
  b=$(req "$ORIG$path" -w '\n%{http_code}' | tr -d '\0'); [ "${b##*$'\n'}" = 200 ] || return 0
  echo "$b" | head -c 4000 | grep -qE "$pat" && { falha "$id" "$(m "$path is accessible" "$path está acessível")"; EXPO=1; }; }
EXPO=0
expo NET-07 /.env         '^[A-Z_]+='
expo NET-07 /.git/HEAD    '^(ref: |[0-9a-f]{40})'
expo NET-07 /.git/config  '^\[core\]'
expo API-11  /actuator/env '"(activeProfiles|propertySources)"'
expo API-11  /metrics      '^# (HELP|TYPE) '
expo API-11  /server-status 'Apache Server Status'
[ "$EXPO" -eq 0 ] && ok NET-07 "$(m "common internal files do not respond" "arquivos internos comuns não respondem")"
for d in /openapi.json /swagger.json /v3/api-docs; do
  req "$ORIG$d" | head -c 2000 | grep -qE '"(openapi|swagger)"' && info API-11 "$(m "$d is public. Confirm that it is intentional" "$d está público. Confirme se é intencional")"; done

# ─── error and source map ──────────────────────────────────────────────────────
E=$(req "$ORIG/nonexistent-route-%27%22-$$" | head -c 20000 | tr -d '\0')
echo "$E" | grep -qE 'Traceback \(most recent|at .+:[0-9]+:[0-9]+\)|SQLSTATE|DEBUG = True|Whitelabel Error' && falha API-09 "$(m "the error page shows internal details" "página de erro mostra detalhe interno")" || ok API-09 "$(m "a nonexistent route shows no internal details" "rota inexistente não mostra detalhe interno")"
JS=$(req "$URL" | tr -d '\0' | grep -oE 'src="?/[^" >]+\.js' | sed 's/^src="\{0,1\}//' | head -3)
for j in $JS; do req "$ORIG$j.map" | head -c 300 | grep -q '"version"' && { [ "$LOCAL" -eq 1 ] && info WEB-13 "$(m "$j.map accessible (expected in development)" "$j.map acessível (esperado em desenvolvimento)")" || falha WEB-13 "$(m "$j.map accessible" "$j.map acessível")"; }; done

# ─── request limit (localhost only) ───────────────────────────────────
if [ -n "$ROTA" ]; then
  B=0
  for i in $(seq 1 "$N"); do
    C=$(code -X POST -H 'Content-Type: application/json' -d '{"email":"test@example.com","username":"test@example.com","password":"invalid-password"}' "$ORIG$ROTA")
    [ "$C" = 429 ] && { B=$i; break; }
  done
  if [ "$B" -gt 0 ]; then ok API-07 "$(m "$ROTA blocked at attempt $B (429)" "$ROTA bloqueou na tentativa $B (429)")"
  elif [ "$C" = 404 ] || [ "$C" = 405 ] || [ "$C" = 000 ]; then info API-07 "$(m "$ROTA responded $C: wrong route or no POST. Test not done" "$ROTA respondeu $C: rota incorreta ou sem POST. Teste não realizado")"
  else falha API-07 "$(m "$ROTA accepted $N attempts without 429 (last status: $C)" "$ROTA aceitou $N tentativas sem 429 (último status: $C)")"; fi
else info API-07 "$(m "request limit not tested. Use --limit /route on localhost" "limite de requisições não testado. Use --limite /rota em localhost")"; fi

echo; echo "$(m "RESULT: $FAIL failure(s). This script does not test login, authorization or business rules." "RESULTADO: $FAIL falha(s). Este script não testa login, autorização nem regra de negócio.")"
[ "$FAIL" -eq 0 ]
