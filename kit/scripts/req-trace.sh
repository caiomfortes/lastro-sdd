#!/usr/bin/env bash
# Traceability matrix: for each requirement in the spec, is there a test that cites it?
#
# Reads the IDs (REQ-NNN and NFR-NNN) from the tables of each .spec/features/NNN-*/spec.md and looks,
# in the test files, for a citation in the feature's format:
#
#   F007-REQ-014   (comment or docstring)     test_f007_req_014_...   (test name)
#
# The feature is part of the ID because REQ-001 exists in every feature. test-files.sh says what a test file is. In
# Rust, a test inside the code file also counts.
#
#   ./scripts/req-trace.sh                 all features
#   ./scripts/req-trace.sh 007             only feature 007
#   ./scripts/req-trace.sh --strict [NNN]  exits with an error if a REQ has no test (for the CI)
#   ./scripts/req-trace.sh --list          only the tests of each requirement, one per line: ID, tab, file
#   ./scripts/req-trace.sh --declare       writes in .spec/profile.md the folders already used for tests (for the update)
#
# Limit: this proves that there is a test CITING the requirement, not that the test is good.
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

. "$(dirname "$0")/test-files.sh"

STRICT=0; ONLY=""; DECLARE=0; LIST=0
for a in "$@"; do
  case "$a" in
    --strict)  STRICT=1 ;;
    --declare) DECLARE=1 ;;
    --list)    LIST=1 ;;
    [0-9]*)    ONLY=$(printf "%03d" "$((10#$a))") ;;
  esac
done

EXCL=(--exclude-dir=.git --exclude-dir=.spec --exclude-dir=.tmp --exclude-dir=node_modules
      --exclude-dir=.venv --exclude-dir=venv --exclude-dir=.claude --exclude-dir=.agents --exclude-dir=.sdd
      --exclude-dir=_previous-flow --exclude-dir=referencias --exclude-dir=references
      --exclude-dir=__pycache__ --exclude-dir=.next --exclude-dir=coverage --exclude-dir=vendor)
GIT=1; git rev-parse --git-dir >/dev/null 2>&1 || { GIT=0; EXCL+=(--exclude-dir=dist); }

# Every citation of the project: path, line and ID. The flow's own files have example IDs.
CITED=$(grep -rnIoHE --null "${EXCL[@]}" '[Ff][0-9]{3,}[-_. ]?(REQ|req|NFR|nfr)[-_. ]?[0-9]+' . 2>/dev/null | tr '\0' '\t' \
  | grep -vE '^\./((AGENTS|CLAUDE)\.md|docs/lastro/|docs/map/(map\.json|index\.html)|scripts/(req-trace|change-check|test-files)\.sh)|^[^	]*\.sdd-new	')
# build/ and dist/ may hold tests of the project or generated copies. What Git ignores was generated.
if [ "$GIT" -eq 1 ]; then
  GENERATED=$(printf '%s\n' "$CITED" | cut -f1 | grep -E '/(build|dist)/' | sort -u | LC_ALL=C tr '\n' '\0' | git check-ignore -z --stdin 2>/dev/null | LC_ALL=C tr '\0' '\n')
  [ -n "$GENERATED" ] && CITED=$(awk -F'\t' 'NR == FNR { g[$0]; next } !($1 in g)' <(printf '%s\n' "$GENERATED") <(printf '%s\n' "$CITED"))
fi

# Lines of a Rust file that belong to a test: the comments right above #[test] or #[cfg(test)] and the block that follows.
rust_tests() {
  awk -v f="$1" '
    function braces(s,   o, c) { o = gsub(/\{/, "", s); c = gsub(/\}/, "", s); if (o) opened = 1; return o - c }
    !on && /^[ \t]*#\[([a-z_]+::)*(test|cfg\(test\)|rstest)/ { on = 1; depth = 0; opened = 0; for (i in above) print f "\t" i; split("", above) }
    on { print f "\t" NR; depth += braces($0); if ((opened && depth <= 0) || (!opened && /;[ \t]*$/)) on = 0; next }
    /^[ \t]*(\/\/|#\[)/ { above[NR]; next }
    { split("", above) }' "$1"
}
RUST=$(printf '%s\n' "$CITED" | cut -f1 | grep '\.rs$' | sort -u | while IFS= read -r f; do rust_tests "$f"; done)

# One line per citation: kind (1 test, 2 other code, 3 document), full ID and path.
MAP=$(awk -F'\t' -v decl="$DECLARED" "$TEST_FILES_AWK"'
  NR == FNR { rust[$0]; next }
  NF > 1 {
    i = index($2, ":"); line = substr($2, 1, i - 1); id = toupper(substr($2, i + 1)); gsub(/[-_. ]/, "", id)
    k = match(id, /REQ|NFR/); id = substr(id, 1, k - 1) "-" substr(id, k, 3) "-" substr(id, k + 3)
    print ((is_test($1) || ($1 "\t" line) in rust) ? 1 : is_doc($1) ? 3 : 2) "\t" id "\t" substr($1, 3)
  }' <(printf '%s\n' "$RUST") <(printf '%s\n' "$CITED") | LC_ALL=C sort -u)

[ "$LIST" -eq 1 ] && { awk -F'\t' '$1 == 1 { print $2 "\t" $3 }' <<< "$MAP"; exit 0; }

# What to declare for a file: its folder, or only the file when the folder also has the project's code. The update declares
# without asking, so there one file alone does not speak for its folder.
all_cite() {  # folder: every code file in it cites a requirement
  local all cite
  all=$(find "./$1" -type f ! -path '*/.*/*' ! -path '*/node_modules/*' ! -path '*/__pycache__/*' ! -name '.*' | awk "$TEST_FILES_AWK"'!is_doc($0)' | LC_ALL=C sort)
  cite=$(printf '%s\n' "$CITED" | cut -f1 | LC_ALL=C sort -u)
  [ "$DECLARE" -eq 1 ] && [ "$(printf '%s\n' "$all" | wc -l)" -lt 2 ] && return 1
  [ -z "$(LC_ALL=C comm -23 <(printf '%s\n' "$all") <(printf '%s\n' "$cite"))" ]
}
to_declare() {
  local f d; while IFS= read -r f; do
    d=$(dirname "$f")
    case "/$d/" in /./|*/src/*|*/lib/*|*/app/*|*/apps/*|*/pkg/*|*/packages/*|*/internal/*|*/cmd/*|*/[Ss]ources/*) echo "$f" ;; *) if all_cite "$d"; then echo "$d"; else echo "$f"; fi ;; esac
  done | LC_ALL=C sort -u
}
label() { m "Test folders" "Pastas de teste"; }
quoted() { sed 's/.*/`&`/' | paste -sd, - | sed 's/,/, /g'; }

TOTAL=0; COVERED=0; MISSING_LIST=""; OUTSIDE=""; ONLY_CITED=0

shopt -s nullglob
for spec in .spec/features/[0-9]*/spec.md; do
  dir=$(basename "$(dirname "$spec")")
  num=${dir%%-*}
  [ -n "$ONLY" ] && [ "$num" != "$ONLY" ] && continue

  # IDs in the first column of a table: "| REQ-001 |" or "| NFR-002 |"
  ids=$(grep -oE '^\|[[:space:]]*(REQ|NFR)-[0-9]+' "$spec" | grep -oE '(REQ|NFR)-[0-9]+' | sort -u)
  [ -z "$ids" ] && continue

  [ "$DECLARE" -eq 1 ] || echo "── $dir"
  for id in $ids; do
    # The map is in order of kind: a test comes first, if there is one.
    found=$(awk -F'\t' -v id="F$num-$id" '$2 == id { print $1 "\t" $3; exit }' <<< "$MAP")
    kind=${found%%	*}; file=${found#*	}
    TOTAL=$((TOTAL + 1))
    if [ "$kind" = 1 ]; then
      COVERED=$((COVERED + 1))
      [ "$DECLARE" -eq 1 ] || printf "   ok     %-8s ./%s\n" "$id" "$file"
      continue
    fi
    [ "$kind" = 2 ] && OUTSIDE="$OUTSIDE$(awk -F'\t' -v id="F$num-$id" '$1 == 2 && $2 == id { print $3 }' <<< "$MAP")"$'\n'
    [ "$DECLARE" -eq 1 ] && continue
    printf "   %-6s %-8s %s F%s-%s\n" "$(m MISSING FALTA)" "$id" "$(m "no test citing" "sem teste citando")" "$num" "$id"
    [ -n "$kind" ] && { ONLY_CITED=1; printf "                   %s ./%s\n" "$(m "cited outside a test file:" "citado fora de arquivo de teste:")" "$file"; }
    MISSING_LIST="$MISSING_LIST F$num-$id"
  done
done
OUTSIDE=$(printf '%s' "$OUTSIDE" | grep . | to_declare)

if [ "$DECLARE" -eq 1 ]; then
  { [ -n "$OUTSIDE" ] && [ -f .spec/profile.md ]; } || exit 0
  ALL=$( { printf '%s\n' "$DECLARED" | tr '|' '\n'; echo "$OUTSIDE"; } | grep . | LC_ALL=C sort -u | quoted)
  NEW=$(mktemp)
  awk -v name="$(label)" -v all="$ALL" '
    !done && /^- \*\*(Test folders|Pastas de teste):\*\*/ { print substr($0, 1, index($0, ":**") + 2) " " all; done = 1; next }
    !done && /^## (Environment preconditions|Pré-condições de ambiente)/ { print "- **" name ":** " all "\n"; done = 1 }
    { print }
    END { if (!done) print "\n- **" name ":** " all }' .spec/profile.md > "$NEW" && cat "$NEW" > .spec/profile.md
  rm -f "$NEW"
  echo "$(m "Only test files count as a test of a requirement now. To keep what this project already used, .spec/profile.md declared:" "Agora só arquivo de teste conta como teste de um requisito. Para manter o que este projeto já usava, foi declarado em .spec/profile.md:") $(echo "$OUTSIDE" | quoted)"
  echo "$(m "Remove from the list what is not a test." "Retire da lista o que não for teste.")"
  exit 0
fi

echo
if [ "$ONLY_CITED" -eq 1 ]; then
  echo "$(m "Only test files count. If the tests are in another folder, declare it in .spec/profile.md:" "Só arquivo de teste conta. Se os testes ficam em outra pasta, declare em .spec/profile.md:")"
  echo "  - **$(label):** $(echo "${OUTSIDE:-$(m folder pasta)}" | quoted)"
  echo
fi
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
