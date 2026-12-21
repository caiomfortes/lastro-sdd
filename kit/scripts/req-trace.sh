#!/usr/bin/env bash
# Traceability matrix: for each requirement in the spec, is there a test that cites it?
#
# Reads the IDs (REQ-NNN and NFR-NNN) from the tables of each .spec/features/NNN-*/spec.md and looks,
# outside .spec/, for a citation in the feature's format:
#
#   F007-REQ-014   (comment or docstring)     test_f007_req_014_...   (test name)
#
# The feature is part of the ID because REQ-001 exists in every feature.
#
#   ./scripts/req-trace.sh                 all features
#   ./scripts/req-trace.sh 007             only feature 007
#   ./scripts/req-trace.sh --strict [NNN]  exits with an error if a REQ has no test (for the CI)
#
# Limit: this proves that there is a test CITING the requirement, not that the test is good.
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

STRICT=0; ONLY=""
for a in "$@"; do
  case "$a" in
    --strict) STRICT=1 ;;
    [0-9]*)   ONLY=$(printf "%03d" "$((10#$a))") ;;
  esac
done

EXCL=(--exclude-dir=.git --exclude-dir=.spec --exclude-dir=.tmp --exclude-dir=node_modules
      --exclude-dir=.venv --exclude-dir=venv --exclude-dir=dist --exclude-dir=build
      --exclude-dir=.claude --exclude-dir=.agents --exclude-dir=.sdd --exclude-dir=_previous-flow --exclude-dir=docs --exclude-dir=referencias --exclude-dir=references
      --exclude-dir=__pycache__ --exclude-dir=.next --exclude-dir=coverage --exclude-dir=vendor)

TOTAL=0; COVERED=0; MISSING_LIST=""

shopt -s nullglob
for spec in .spec/features/[0-9]*/spec.md; do
  dir=$(basename "$(dirname "$spec")")
  num=${dir%%-*}
  [ -n "$ONLY" ] && [ "$num" != "$ONLY" ] && continue

  # IDs in the first column of a table: "| REQ-001 |" or "| NFR-002 |"
  ids=$(grep -oE '^\|[[:space:]]*(REQ|NFR)-[0-9]+' "$spec" | grep -oE '(REQ|NFR)-[0-9]+' | sort -u)
  [ -z "$ids" ] && continue

  echo "── $dir"
  for id in $ids; do
    kind=${id%%-*}; n=${id##*-}
    kl=$(echo "$kind" | tr 'A-Z' 'a-z')
    # accepts F007-REQ-014, f007_req_014, F007.REQ.014, f007req014
    pat="[Ff]${num}[-_. ]?(${kind}|${kl})[-_. ]?${n}([^0-9]|$)"
    files=$(grep -rIlE "${EXCL[@]}" "$pat" . 2>/dev/null | head -3)
    TOTAL=$((TOTAL + 1))
    if [ -n "$files" ]; then
      COVERED=$((COVERED + 1))
      printf "   ok     %-8s %s\n" "$id" "$(echo "$files" | head -1)"
    else
      printf "   %-6s %-8s %s F%s-%s\n" "$(m MISSING FALTA)" "$id" "$(m "no test citing" "sem teste citando")" "$num" "$id"
      MISSING_LIST="$MISSING_LIST F$num-$id"
    fi
  done
done

echo
if [ "$TOTAL" -eq 0 ]; then
  echo "$(m "No requirements found in .spec/features/*/spec.md." "Nenhum requisito encontrado em .spec/features/*/spec.md.")"
  exit 0
fi
echo "$(m "RESULT: $COVERED/$TOTAL requirements with a test citing the ID." "RESULTADO: $COVERED/$TOTAL requisitos com teste citando o ID.")"
if [ -n "$MISSING_LIST" ] && [ "$STRICT" -eq 1 ]; then
  echo "$(m "Without a test:" "Sem teste:")$MISSING_LIST"
  exit 1
fi
exit 0
