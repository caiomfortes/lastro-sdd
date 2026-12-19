#!/usr/bin/env bash
# Confere, com a aplicação NO AR, o que a leitura do código não confirma: HTTPS, cabeçalhos,
# cookies, CORS, métodos, arquivos expostos e limite de requisições.
#
#   ./scripts/http-check.sh http://localhost:3000
#   ./scripts/http-check.sh http://localhost:3000 --limite /api/login [N]
#   ./scripts/http-check.sh https://meu-app.com --externo
#
# --externo   obrigatório fora do localhost. Use só em servidor seu ou com autorização.
#             Faz cerca de 20 requisições, sem enviar dados nem tentar explorar falhas.
# --limite    envia N (padrão 20) POST com credencial inválida e espera 429. Só em localhost.
#
# Saída: 0 = sem FALHA · 1 = há FALHA · 2 = uso incorreto ou servidor inacessível
set -uo pipefail

uso() { sed -n '5,7p' "$0" | sed 's/^# *//'; exit 2; }
URL="${1:-}"; [ -z "$URL" ] && uso; shift
EXT=0; ROTA=""; N=20
while [ $# -gt 0 ]; do case "$1" in
  --externo) EXT=1 ;;
  --limite) ROTA="${2:-}"; [ -z "$ROTA" ] && uso; shift; [[ "${2:-}" =~ ^[0-9]+$ ]] && { N="$2"; shift; } ;;
  *) uso ;;
esac; shift; done

[[ "$URL" =~ ^(https?)://(\[::1\]|[A-Za-z0-9.-]+)(:[0-9]+)?(/[^[:space:]@]*)?$ ]] || { echo "URL inválida."; uso; }
PROTO="${BASH_REMATCH[1]}"; HOST="${BASH_REMATCH[2]}"; PORT="${BASH_REMATCH[3]:-}"
ORIG="$PROTO://$HOST$PORT"
LOCAL=0; case "$HOST" in localhost|127.0.0.1|"[::1]") LOCAL=1 ;; esac
if [ "$LOCAL" -eq 0 ] && [ "$EXT" -eq 0 ]; then
  echo "Endereço externo. Se o servidor é seu ou você tem autorização, acrescente --externo."; exit 2; fi
if [ "$LOCAL" -eq 0 ] && [ -n "$ROTA" ]; then echo "--limite só funciona em localhost."; exit 2; fi
[ "$N" -gt 100 ] && N=100

FAIL=0
ok()    { printf 'OK     %-8s %s\n' "$1" "$2"; }
falha() { printf 'FALHA  %-8s %s\n' "$1" "$2"; FAIL=$((FAIL + 1)); }
info()  { printf 'INFO   %-8s %s\n' "$1" "$2"; }
req()   { curl -s -m 10 --max-redirs 0 -g "$@"; }
code()  { req -o /dev/null -w '%{http_code}' "$@"; }

H=$(req -D - -o /dev/null "$URL" | tr -d '\r')
[ -z "$H" ] && { echo "Sem resposta de $URL"; exit 2; }
hdr() { echo "$H" | grep -i "^$1:" | head -1 | cut -d: -f2- | sed 's/^ *//'; }
echo "Alvo: $URL · $(echo "$H" | head -1)"; echo

# ─── HTTPS ──────────────────────────────────────────────────────────────────
if [ "$LOCAL" -eq 1 ]; then info REDE-01 "HTTPS, HSTS e TLS não se aplicam ao localhost. Rode no endereço publicado."
else
  if [ "$PROTO" = http ]; then falha REDE-01 "o endereço informado usa HTTP"; fi
  if [ -z "$PORT" ]; then
    L=$(req -D - -o /dev/null "http://$HOST/" | tr -d '\r' | grep -i '^location:' | head -1)
    C=$(code "http://$HOST/")
    case "$C" in
      000) ok REDE-01 "HTTP não responde" ;;
      30*) echo "$L" | grep -qi 'https://' && ok REDE-01 "HTTP redireciona para HTTPS" || falha REDE-01 "HTTP redireciona, mas não para HTTPS" ;;
      *)   falha REDE-01 "HTTP responde $C sem redirecionar" ;;
    esac
  fi
  if [ "$PROTO" = https ]; then
    M=$(hdr strict-transport-security | grep -oiE 'max-age="?[0-9]+' | grep -oE '[0-9]+' || true)
    if [ -z "$M" ]; then falha REDE-03 "sem Strict-Transport-Security"
    elif [ "$M" -lt 31536000 ]; then falha REDE-03 "HSTS de $M s, menor que 1 ano"; else ok REDE-03 "HSTS de $M s"; fi
    curl -s -m 10 -o /dev/null --tlsv1.2 "$ORIG/" && ok REDE-04 "TLS 1.2 ou superior aceito"
    curl -s -m 10 -o /dev/null --tlsv1.0 --tls-max 1.1 "$ORIG/"; R=$?
    case $R in
      0) falha REDE-04 "o servidor aceita TLS 1.1 ou anterior" ;;
      35) info REDE-04 "TLS 1.1 não negociado. O curl local também pode tê-lo recusado" ;;
      *) info REDE-04 "não foi possível testar TLS antigo (curl $R)" ;;
    esac
  fi
fi

# ─── cabeçalhos ─────────────────────────────────────────────────────────────
CSP=$(hdr content-security-policy)
[ "$(hdr x-content-type-options | tr 'A-Z' 'a-z')" = nosniff ] && ok NAV-11 "X-Content-Type-Options: nosniff" || falha NAV-11 "sem X-Content-Type-Options: nosniff"
if hdr content-type | grep -qi html; then
  if [ -z "$CSP" ]; then falha NAV-11 "sem Content-Security-Policy"
  elif echo "$CSP" | grep -qE "unsafe-inline|unsafe-eval"; then info NAV-11 "CSP presente, com unsafe-inline ou unsafe-eval"; else ok NAV-11 "Content-Security-Policy presente"; fi
  if echo "$CSP" | grep -q frame-ancestors || [ -n "$(hdr x-frame-options)" ]; then ok NAV-11 "proteção contra incorporação em frame"; else falha NAV-11 "sem frame-ancestors nem X-Frame-Options"; fi
fi
[ -n "$(hdr referrer-policy)" ] && ok NAV-11 "Referrer-Policy presente" || falha NAV-11 "sem Referrer-Policy"
V="$(hdr server) $(hdr x-powered-by)"; echo "$V" | grep -qE '[0-9]+\.[0-9]|[A-Za-z]{3,}.*(Express|PHP|ASP)|Express' && info REDE-06 "servidor informa tecnologia ou versão: $V"

# ─── cookies (mostra o nome, nunca o valor) ─────────────────────────────────
CK=$(echo "$H" | grep -i '^set-cookie:' | cut -d: -f2- || true)
if [ -z "$CK" ]; then info NAV-06 "nenhum cookie nesta resposta. Confira também a resposta do login"
else while IFS= read -r c; do
  nome=$(echo "$c" | cut -d= -f1 | tr -d ' '); falta=""
  for a in HttpOnly Secure SameSite; do echo "$c" | grep -qi "; *$a" || falta="$falta $a"; done
  [ -z "$falta" ] && ok NAV-06 "cookie $nome" && continue
  echo "$nome" | grep -qiE 'sess|auth|token|jwt|sid' && falha NAV-06 "cookie $nome sem:$falta" || info NAV-06 "cookie $nome sem:$falta. Falha, se for de sessão"
done <<< "$CK"; fi

# ─── CORS e métodos ─────────────────────────────────────────────────────────
O="https://origem-desconhecida.example"
R=$(req -D - -o /dev/null -H "Origin: $O" "$URL" | tr -d '\r')
A=$(echo "$R" | grep -i '^access-control-allow-origin:' | cut -d: -f2- | tr -d ' ')
CR=$(echo "$R" | grep -ic '^access-control-allow-credentials: *true' || true)
if [ "$A" = "$O" ]; then [ "$CR" -gt 0 ] && falha NAV-07 "CORS aceita qualquer origem, com credenciais" || falha NAV-07 "CORS reflete qualquer origem"
elif [ "$A" = "*" ]; then info NAV-07 "CORS com *. Aceitável só para conteúdo público"
else ok NAV-07 "origem desconhecida não é aceita"; fi
T=$(code -X TRACE "$URL"); [ "$T" = 200 ] && falha API-03 "método TRACE ativo" || ok API-03 "TRACE recusado ($T)"

# ─── arquivos e rotas que não deveriam responder ────────────────────────────
# Aplicação de página única devolve 200 com HTML para qualquer caminho: por isso conferimos
# o conteúdo, e não só o status.
expo() { local id="$1" path="$2" pat="$3" b
  b=$(req "$ORIG$path" -w '\n%{http_code}' | tr -d '\0'); [ "${b##*$'\n'}" = 200 ] || return 0
  echo "$b" | head -c 4000 | grep -qE "$pat" && { falha "$id" "$path está acessível"; EXPO=1; }; }
EXPO=0
expo REDE-07 /.env         '^[A-Z_]+='
expo REDE-07 /.git/HEAD    '^(ref: |[0-9a-f]{40})'
expo REDE-07 /.git/config  '^\[core\]'
expo API-11  /actuator/env '"(activeProfiles|propertySources)"'
expo API-11  /metrics      '^# (HELP|TYPE) '
expo API-11  /server-status 'Apache Server Status'
[ "$EXPO" -eq 0 ] && ok REDE-07 "arquivos internos comuns não respondem"
for d in /openapi.json /swagger.json /v3/api-docs; do
  req "$ORIG$d" | head -c 2000 | grep -qE '"(openapi|swagger)"' && info API-11 "$d está público. Confirme se é intencional"; done

# ─── erro e source map ──────────────────────────────────────────────────────
E=$(req "$ORIG/rota-inexistente-%27%22-$$" | head -c 20000 | tr -d '\0')
echo "$E" | grep -qE 'Traceback \(most recent|at .+:[0-9]+:[0-9]+\)|SQLSTATE|DEBUG = True|Whitelabel Error' && falha API-09 "página de erro mostra detalhe interno" || ok API-09 "rota inexistente não mostra detalhe interno"
JS=$(req "$URL" | tr -d '\0' | grep -oE 'src="?/[^" >]+\.js' | sed 's/^src="\{0,1\}//' | head -3)
for j in $JS; do req "$ORIG$j.map" | head -c 300 | grep -q '"version"' && { [ "$LOCAL" -eq 1 ] && info NAV-13 "$j.map acessível (esperado em desenvolvimento)" || falha NAV-13 "$j.map acessível"; }; done

# ─── limite de requisições (só localhost) ───────────────────────────────────
if [ -n "$ROTA" ]; then
  B=0
  for i in $(seq 1 "$N"); do
    C=$(code -X POST -H 'Content-Type: application/json' -d '{"email":"teste@example.com","username":"teste@example.com","password":"senha-invalida"}' "$ORIG$ROTA")
    [ "$C" = 429 ] && { B=$i; break; }
  done
  if [ "$B" -gt 0 ]; then ok API-07 "$ROTA bloqueou na tentativa $B (429)"
  elif [ "$C" = 404 ] || [ "$C" = 405 ] || [ "$C" = 000 ]; then info API-07 "$ROTA respondeu $C: rota incorreta ou sem POST. Teste não realizado"
  else falha API-07 "$ROTA aceitou $N tentativas sem 429 (último status: $C)"; fi
else info API-07 "limite de requisições não testado. Use --limite /rota em localhost"; fi

echo; echo "RESULTADO: $FAIL falha(s). Este script não testa login, autorização nem regra de negócio."
[ "$FAIL" -eq 0 ]
