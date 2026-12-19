#!/usr/bin/env bash
# Mede o custo FIXO de contexto de um projeto: o que é carregado em toda sessão,
# antes de você digitar qualquer coisa.
#
# Funciona em projeto v3 e também em projeto no formato antigo (v2), então serve
# para medir ANTES e DEPOIS da migração e comparar.
#
# Estimativa: ~1.33 tokens por palavra. É aproximação, não medida exata — o que
# importa é a ordem de grandeza e a variação entre duas medições.
set -uo pipefail

TOTAL=0
SEEN=""

est() { echo $(( $(wc -w < "$1") * 4 / 3 )); }

conta() {  # arquivo, rótulo
  local f="$1" label="${2:-}"
  [ -f "$f" ] || return
  case " $SEEN " in *" $f "*) return;; esac
  SEEN="$SEEN $f"
  local t; t=$(est "$f"); TOTAL=$((TOTAL + t))
  printf "%-34s %5s linhas  ~%6s tokens %s\n" "$f" "$(wc -l < "$f")" "$t" "$label"
}

# segue os @imports de um arquivo (um nível — o Claude Code segue até cinco)
imports() {
  [ -f "$1" ] || return
  grep -oE '^@[^ ]+' "$1" 2>/dev/null | tr -d '@' | while read -r i; do echo "$i"; done
}

echo "=== Prefixo fixo (carregado em TODA sessão) ==="

for f in AGENTS.md CLAUDE.md; do conta "$f"; done
for f in $(imports CLAUDE.md); do conta "$f" "(@import)"; done
for f in $(imports AGENTS.md); do conta "$f" "(@import)"; done
# formato antigo
for f in SESSION.md SESSION.local.md .spec/preferences.md docs/decisions.md; do conta "$f" "(v2)"; done
conta .spec/state.md

# Skills: a descrição de cada skill que o modelo pode invocar sozinho entra em toda sessão.
# As marcadas com disable-model-invocation: true não entram — só carregam quando chamadas.
SK=0; SKN=0
for s in "${SDD_SKILLS:-.claude/skills}"/*/SKILL.md; do
  [ -f "$s" ] || continue
  grep -q '^disable-model-invocation: true' "$s" && continue
  d=$(grep -m1 '^description:' "$s" | wc -w)
  SK=$((SK + d * 4 / 3 + 10)); SKN=$((SKN + 1))
done
[ "$SKN" -gt 0 ] && { printf "%-34s %5s skills  ~%6s tokens (descrições)\n" ".claude/skills/*" "$SKN" "$SK"; TOTAL=$((TOTAL + SK)); }

echo "----------------------------------------------------------------"
printf "TOTAL: ~%s tokens por sessão\n" "$TOTAL"
echo
if   [ "$TOTAL" -lt  5000 ]; then echo "Veredito: saudável (< 5k)"
elif [ "$TOTAL" -lt 15000 ]; then echo "Veredito: atenção — algo cresceu (5k a 15k)"
else echo "Veredito: alto (> 15k). Pode o estado e mova histórico para .spec/archive/"; fi

echo
echo "=== Arquivos que crescem sem teto ==="
echo "Se algum destes é auto-importado, o custo sobe para sempre:"
for f in docs/decisions.md SESSION.md .spec/04-tasks.md .spec/02-spec.md .spec/state.md .spec/board.md; do
  [ -f "$f" ] && printf "  %-28s %5s linhas\n" "$f" "$(wc -l < "$f")"
done

echo
echo "=== Maiores arquivos de spec ==="
find .spec -name '*.md' -not -path '*/archive/*' -exec wc -l {} + 2>/dev/null | sort -n | tail -8

echo
echo "=== Tetos (formato v3) ==="
echo "product.md e domain.md carregam só no /spec e /plan — teto aqui é aviso, não erro."
check() { [ -f "$1" ] || return; local l; l=$(wc -l < "$1")
  if [ "$l" -gt "$2" ]; then echo "ESTOUROU  $1: $l linhas (teto $2)"; else echo "ok        $1: $l/$2"; fi; }
check AGENTS.md 100
check CLAUDE.md 30
check .spec/state.md 40
check .spec/constitution.md 30
check .spec/product.md 200
check .spec/domain.md 150

echo
echo "=== MCPs (schema entra em toda sessão, usado ou não) ==="
FOUND=0
for f in .mcp.json "$HOME/.claude.json" "$HOME/.claude/settings.json"; do
  [ -f "$f" ] || continue
  N=$(grep -oE '"(mcpServers)"' "$f" | wc -l)
  [ "$N" -gt 0 ] && { echo "  configuração encontrada em $f"; FOUND=1; }
done
if [ "$FOUND" -eq 0 ]; then
  echo "  nenhuma configuração MCP local encontrada."
fi
echo "  Confirme com: claude mcp list"
echo "  Cada servidor custa ~5k a 25k tokens por sessão. Desligue o que não usou na semana."
