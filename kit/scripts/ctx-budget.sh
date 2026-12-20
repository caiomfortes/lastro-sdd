#!/usr/bin/env bash
# Measures the FIXED context cost of a project: what is loaded in every session, before you type anything.
#
# Estimate: ~1.33 tokens per word. It is an approximation: what matters is the order of magnitude and the
# change between two measurements.
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

TOTAL=0
SEEN=""

est() { echo $(( $(wc -w < "$1") * 4 / 3 )); }

conta() {  # file, label
  local f="$1" label="${2:-}"
  [ -f "$f" ] || return
  case " $SEEN " in *" $f "*) return;; esac
  SEEN="$SEEN $f"
  local t; t=$(est "$f"); TOTAL=$((TOTAL + t))
  printf "%-34s %5s %s  ~%6s tokens %s\n" "$f" "$(wc -l < "$f")" "$(m lines linhas)" "$t" "$label"
}

# follows the @imports of a file (one level; Claude Code follows up to five)
imports() {
  [ -f "$1" ] || return
  grep -oE '^@[^ ]+' "$1" 2>/dev/null | tr -d '@' | while read -r i; do echo "$i"; done
}

echo "$(m "=== Fixed prefix (loaded in EVERY session) ===" "=== Prefixo fixo (carregado em TODA sessão) ===")"

for f in AGENTS.md CLAUDE.md; do conta "$f"; done
for f in $(imports CLAUDE.md); do conta "$f" "(@import)"; done
for f in $(imports AGENTS.md); do conta "$f" "(@import)"; done
# old format
for f in SESSION.md SESSION.local.md .spec/preferences.md docs/decisions.md; do conta "$f" "(v2)"; done
conta .spec/state.md

# Skills: the description of each skill the model may invoke on its own is loaded in every session.
# Those marked with disable-model-invocation: true are loaded only when called.
SK=0; SKN=0
for s in "${SDD_SKILLS:-.claude/skills}"/*/SKILL.md; do
  [ -f "$s" ] || continue
  grep -q '^disable-model-invocation: true' "$s" && continue
  d=$(grep -m1 '^description:' "$s" | wc -w)
  SK=$((SK + d * 4 / 3 + 10)); SKN=$((SKN + 1))
done
[ "$SKN" -gt 0 ] && { printf "%-34s %5s skills  ~%6s tokens %s\n" ".claude/skills/*" "$SKN" "$SK" "$(m "(descriptions)" "(descrições)")"; TOTAL=$((TOTAL + SK)); }

echo "----------------------------------------------------------------"
printf "TOTAL: ~%s %s\n" "$TOTAL" "$(m "tokens per session" "tokens por sessão")"
echo
if   [ "$TOTAL" -lt  5000 ]; then echo "$(m "Verdict: healthy (< 5k)" "Veredito: saudável (< 5k)")"
elif [ "$TOTAL" -lt 15000 ]; then echo "$(m "Verdict: attention, something grew (5k to 15k)" "Veredito: atenção — algo cresceu (5k a 15k)")"
else echo "$(m "Verdict: high (> 15k). Prune the state and move history to .spec/archive/" "Veredito: alto (> 15k). Pode o estado e mova histórico para .spec/archive/")"; fi

echo
echo "$(m "=== Files that grow without a limit ===" "=== Arquivos que crescem sem teto ===")"
echo "$(m "If any of these is imported automatically, the cost keeps growing:" "Se algum destes é auto-importado, o custo sobe para sempre:")"
for f in docs/decisions.md SESSION.md .spec/04-tasks.md .spec/02-spec.md .spec/state.md .spec/board.md; do
  [ -f "$f" ] && printf "  %-28s %5s %s\n" "$f" "$(wc -l < "$f")" "$(m lines linhas)"
done

echo
echo "$(m "=== Largest spec files ===" "=== Maiores arquivos de spec ===")"
find .spec -name '*.md' -not -path '*/archive/*' -exec wc -l {} + 2>/dev/null | sort -n | tail -8

echo
echo "$(m "=== Limits ===" "=== Tetos (formato v3) ===")"
echo "$(m "product.md and domain.md are loaded only in /spec and /plan: here the limit is a warning, not an error." "product.md e domain.md carregam só no /spec e /plan — teto aqui é aviso, não erro.")"
check() { [ -f "$1" ] || return; local l; l=$(wc -l < "$1")
  if [ "$l" -gt "$2" ]; then echo "$(m "OVER      $1: $l lines (limit $2)" "ESTOUROU  $1: $l linhas (teto $2)")"; else echo "ok        $1: $l/$2"; fi; }
check AGENTS.md 100
check CLAUDE.md 30
check .spec/state.md 40
check .spec/constitution.md 30
check .spec/product.md 200
check .spec/domain.md 150

echo
echo "$(m "=== MCP servers ===" "=== MCPs (schema entra em toda sessão, usado ou não) ===")"
FOUND=0
for f in .mcp.json "$HOME/.claude.json" "$HOME/.claude/settings.json"; do
  [ -f "$f" ] || continue
  N=$(grep -oE '"(mcpServers)"' "$f" | wc -l)
  [ "$N" -gt 0 ] && { echo "  $(m "configuration found in" "configuração encontrada em") $f"; FOUND=1; }
done
if [ "$FOUND" -eq 0 ]; then
  echo "$(m "  no local MCP configuration found." "  nenhuma configuração MCP local encontrada.")"
fi
echo "$(m "  Confirm with: claude mcp list" "  Confirme com: claude mcp list")"
echo "$(m "  Each server can cost thousands of tokens per session. Disconnect what you did not use this week." "  Cada servidor custa ~5k a 25k tokens por sessão. Desligue o que não usou na semana.")"
