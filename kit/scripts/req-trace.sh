#!/usr/bin/env bash
# Matriz de rastreabilidade: para cada requisito do spec, existe teste que o cite?
#
# Lê os IDs (REQ-NNN e NFR-NNN) da tabela de cada .spec/features/NNN-*/spec.md e procura,
# fora de .spec/, uma citação no formato da feature:
#
#   F007-REQ-014   (comentário ou docstring)     test_f007_req_014_...   (nome do teste)
#
# A feature entra no ID porque REQ-001 existe em toda feature: sem ela, o teste da
# feature 003 "cobriria" o REQ-001 da feature 007 e a matriz mentiria.
#
#   ./scripts/req-trace.sh                 todas as features
#   ./scripts/req-trace.sh 007             só a feature 007
#   ./scripts/req-trace.sh --strict [NNN]  sai com erro se algum REQ não tiver teste (para CI)
#
# Limite honesto: isto prova que existe teste CITANDO o requisito, não que o teste é bom.
# Se o teste falha quando o requisito quebra é pergunta do /review, não deste script.
set -uo pipefail

STRICT=0; ONLY=""
for a in "$@"; do
  case "$a" in
    --strict) STRICT=1 ;;
    [0-9]*)   ONLY=$(printf "%03d" "$((10#$a))") ;;
  esac
done

EXCL=(--exclude-dir=.git --exclude-dir=.spec --exclude-dir=.tmp --exclude-dir=node_modules
      --exclude-dir=.venv --exclude-dir=venv --exclude-dir=dist --exclude-dir=build
      --exclude-dir=.claude --exclude-dir=.agents --exclude-dir=.sdd --exclude-dir=docs --exclude-dir=referencias
      --exclude-dir=__pycache__ --exclude-dir=.next --exclude-dir=coverage --exclude-dir=vendor)

TOTAL=0; COVERED=0; MISSING_LIST=""

shopt -s nullglob
for spec in .spec/features/[0-9]*/spec.md; do
  dir=$(basename "$(dirname "$spec")")
  num=${dir%%-*}
  [ -n "$ONLY" ] && [ "$num" != "$ONLY" ] && continue

  # IDs na primeira coluna de tabela: "| REQ-001 |" ou "| NFR-002 |"
  ids=$(grep -oE '^\|[[:space:]]*(REQ|NFR)-[0-9]+' "$spec" | grep -oE '(REQ|NFR)-[0-9]+' | sort -u)
  [ -z "$ids" ] && continue

  echo "── $dir"
  for id in $ids; do
    kind=${id%%-*}; n=${id##*-}
    kl=$(echo "$kind" | tr 'A-Z' 'a-z')
    # aceita F007-REQ-014, f007_req_014, F007.REQ.014, f007req014
    pat="[Ff]${num}[-_. ]?(${kind}|${kl})[-_. ]?${n}([^0-9]|$)"
    files=$(grep -rIlE "${EXCL[@]}" "$pat" . 2>/dev/null | head -3)
    TOTAL=$((TOTAL + 1))
    if [ -n "$files" ]; then
      COVERED=$((COVERED + 1))
      printf "   ok     %-8s %s\n" "$id" "$(echo "$files" | head -1)"
    else
      printf "   FALTA  %-8s sem teste citando F%s-%s\n" "$id" "$num" "$id"
      MISSING_LIST="$MISSING_LIST F$num-$id"
    fi
  done
done

echo
if [ "$TOTAL" -eq 0 ]; then
  echo "Nenhum requisito encontrado em .spec/features/*/spec.md."
  exit 0
fi
echo "RESULTADO: $COVERED/$TOTAL requisitos com teste citando o ID."
if [ -n "$MISSING_LIST" ] && [ "$STRICT" -eq 1 ]; then
  echo "Sem teste:$MISSING_LIST"
  exit 1
fi
exit 0
