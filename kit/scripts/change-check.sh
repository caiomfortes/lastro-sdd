#!/usr/bin/env bash
# Compares the work with the main branch and warns about two things a review tends to miss:
#
#   1. a test that cites a requirement changed, and the requirement did not: was the test bent to fit the code?
#   2. the change is above 400 lines, too much to be reviewed well at once.
#
#   ./scripts/change-check.sh                 both
#   ./scripts/change-check.sh --tests [base]  only the first (verify.sh calls it)
#   ./scripts/change-check.sh --size  [base]  only the second
#
# It only warns: it always exits with 0. A new test, or one that was only moved or reformatted, gives no warning.
# Limit: it recognizes the tests of the most common languages by how they start. In another one, the whole file is one test.
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
. "$(dirname "$0")/test-files.sh"

LIMIT=400; TESTS=1; SIZE=1; BASE=""
for a in "$@"; do
  case "$a" in --tests) SIZE=0 ;; --size) TESTS=0 ;; -*) ;; *) BASE="$a" ;; esac
done

git rev-parse -q --verify HEAD >/dev/null 2>&1 || exit 0   # no Git, or before the first commit: nothing to compare
g() { git -c core.quotePath=false "$@" 2>/dev/null; }
lines() { LC_ALL=C tr '\0' '\n'; }   # with -z, Git writes the names as they are, without quotes
[ -z "$BASE" ] && [ -n "${GITHUB_BASE_REF:-}" ] && BASE="origin/$GITHUB_BASE_REF"
if [ -z "$BASE" ]; then
  for b in origin/HEAD origin/main main origin/master master origin/develop develop origin/trunk trunk; do git rev-parse -q --verify "$b" >/dev/null 2>&1 && { BASE=$b; break; }; done
fi
if ! MB=$(g merge-base HEAD "${BASE:-HEAD}"); then
  echo "$(m "The change was not compared: $BASE is not here. In the CI, use fetch-depth: 0 in actions/checkout." "A mudança não foi comparada: $BASE não está aqui. No CI, use fetch-depth: 0 no actions/checkout.")"; exit 0
fi
untracked() { g ls-files -z --others --exclude-standard | lines; }

# ─── 1. tests that changed ──────────────────────────────────────────────────
# Splits a file into tests and prints, for each ID a test cites: side, ID, file and the content without spaces, comments
# and the punctuation that a formatter changes. The ID may be in the test, in the comment above it or in what surrounds it.
split_tests() {  # side, file
  awk -v side="$1" -v file="$2" -v decl="$DECLARED" "$TEST_FILES_AWK"'
    function ids(s,   r, id, k) {
      r = ""
      while (match(s, /[Ff][0-9][0-9][0-9]+[-_. ]?(REQ|req|NFR|nfr)[-_. ]?[0-9]+/)) {
        id = toupper(substr(s, RSTART, RLENGTH)); s = substr(s, RSTART + RLENGTH); gsub(/[-_. ]/, "", id)
        k = match(id, /REQ|NFR/); r = r " " substr(id, 1, k - 1) "-" substr(id, k, 3) "-" substr(id, k + 3)
      }
      return r
    }
    function starts(t) {
      return t ~ /^(async )?def test/ || t ~ /^func (\([^)]*\) )?[Tt]est/ || t ~ /^(it|test|specify|scenario|fit|xit|xtest)(\.[A-Za-z.]+)* ?[("`\047]/ ||
        t ~ /^t\.Run\(/ || t ~ /^@(Test|ParameterizedTest|RepeatedTest|Property|test)([ (]|$)/ || t ~ /^\[(Fact|Theory|Test|TestMethod|TestCase|DataTestMethod)/ ||
        t ~ /^#\[([a-z_]+::)*(test|rstest|Test)/ || t ~ /^((public|protected|private|static|final) )*function test/ || t ~ /^(public )?(final )?void test/ ||
        t ~ /^TEST(_F|_P)?\(/ || t ~ /^(Scenario|Cen[^ ]*rio|Esquema)/
    }
    function group(t) {
      return t ~ /^(export )?(describe|context|suite|RSpec\.describe)(\.[a-z]+)* ?[("`\047]/ || t ~ /^((public|abstract|final|internal|export|static) )*class / ||
        t ~ /^(pub )?mod / || t ~ /^(Feature|Funcionalidade|Rule|Regra):/
    }
    function comment(t) { return t ~ /^(#($|[^[!])|\/\/|\/\*|\*([ \/]|$))/ }
    function mark(t) { return t ~ /^(@|#\[|\[[A-Z])/ }
    # Brackets that the line leaves open: a table of values or a decorator may take several lines.
    function left(s,   o) {
      gsub(/\\./, "", s); gsub(/"[^"]*"/, "", s); gsub(/\047[^\047]*\047/, "", s); sub(/(\/\/|# ).*/, "", s)
      o = gsub(/[(\[{]/, "", s); return o - gsub(/[])}]/, "", s)
    }
    function save(   s, a, n, i, all) {
      if (kind != "test" && !(kind == "file" && !any && whole)) return
      s = text; gsub(/[ \t\r;]/, "", s); gsub(/\047/, "\"", s); gsub(/,\)/, ")", s); gsub(/,\]/, "]", s); gsub(/,\}/, "}", s)
      sub(/[])}]+$/, "", s); sub(/(end)+$/, "", s)
      all = own; for (i = 1; i < level; i++) all = all around[i]
      n = split(all, a, " "); for (i = 1; i <= n; i++) if (!((NRsave, a[i]) in seen)) { seen[NRsave, a[i]]; print side "\t" a[i] "\t" file "\t" s }
      NRsave++
    }
    # In a code file with tests inside (Rust), what is cited outside the tests is not about them.
    function add(line, t, header) {
      if (whole || level > 1) own = own ids(line)
      around[level] = own; if (!comment(t)) text = text line; if (t != "" && !comment(t) && !mark(t) && !header) body = 1
    }
    function flush_above(   i) { for (i = 1; i <= na; i++) add(above[i], abovet[i], 1); na = 0 }
    function hold(t) { na++; above[na] = $0; abovet[na] = t }
    function open(k, ind) {
      save(); while (level > 1 && indent[level] >= ind) level--
      level++; indent[level] = ind; kind = k; own = ""; around[level] = ""; text = ""; body = 0
    }
    BEGIN { whole = is_test(file); level = 1; indent[1] = -1; kind = "file"; own = ""; text = "" }
    {
      t = $0; sub(/^[ \t]+/, "", t); ind = length($0) - length(t); sub(/[ \t\r]+$/, "", t)
      if (starts(t)) {
        if (!(kind == "test" && !body && indent[level] == ind && !na)) open("test", ind)
        any = 1; flush_above(); add($0, t); depth = mark(t) ? left(t) : 0; held = 0; next
      }
      if (group(t)) { open("group", ind); flush_above(); add($0, t); depth = 0; next }
      if (depth > 0) { depth += left(t); if (held) hold(t); else add($0, t, 1); next }
      if (t != "" && (comment(t) || (mark(t) && body))) { hold(t); if (!comment(t)) { depth = left(t); held = 1 }; next }
      if (mark(t)) { depth = left(t); held = 0 }
      # Code at the level of the test, after its body, is no longer part of it.
      if (kind == "test" && body && t != "" && ind <= indent[level] && t !~ /^([])}{]|end|else)/) { save(); kind = "none"; own = ""; text = "" }
      flush_above(); if (kind != "none") add($0, t)
    }
    END { flush_above(); save() }'
}

requirement() { grep -E "^\|[[:space:]]*$1[[:space:]]*\|"; }

if [ "$TESTS" -eq 1 ]; then
  only_tests() { awk -v decl="$DECLARED" "$TEST_FILES_AWK"' is_test($0) || /\.rs$/'; }
  FOUND=$( {
      { g diff --relative --no-renames --name-only --diff-filter=AMT -z "$MB" | lines; untracked; } | sort -u | only_tests | while IFS= read -r f; do
        [ -f "$f" ] && split_tests new "$f" < "$f"; done
      g diff --relative --no-renames --name-only --diff-filter=DMT -z "$MB" | lines | only_tests | while IFS= read -r f; do
        g show "$MB:./$f" | split_tests old "$f"; done
    } | awk -F'\t' '$1 == "new" { now[$2 FS $4]; next } !(($2 FS $4) in now) { print $2 "\t" $3 }' | sort -u)
  SHOWN=0
  while IFS=$'\t' read -r id file; do
    [ -z "$id" ] && continue
    num=${id%%-*}; num=${num#F}; req=${id#*-}
    before=$(g ls-tree --name-only "$MB" ./.spec/features/ | grep -E "/$num-" | while IFS= read -r d; do g show "$MB:./$d/spec.md"; done | requirement "$req")
    now=$(cat .spec/features/"$num"-*/spec.md 2>/dev/null | requirement "$req")
    { [ -n "$before" ] && [ "$before" = "$now" ]; } || continue
    msg=$(m "the test of $id changed and the requirement did not." "o teste de $id mudou, e o requisito não.")
    if [ -n "${GITHUB_ACTIONS:-}" ]; then
      echo "::warning file=$(printf '%s' "$file" | sed 's/%/%25/g; s/:/%3A/g; s/,/%2C/g')::$msg"
    else echo "$(m "WARNING  " "AVISO  ")$file: $msg"; fi
    SHOWN=1
  done <<< "$FOUND"
  [ "$SHOWN" -eq 1 ] && echo "$(m "  Check whether the test still proves what the requirement asks. If the requirement changed, update spec.md." "  Confira se o teste ainda prova o que o requisito pede. Se o requisito mudou, atualize o spec.md.")"
fi

# ─── 2. size of the change ──────────────────────────────────────────────────
if [ "$SIZE" -eq 1 ]; then
  SKIP='(^|/)(node_modules|vendor|third_party|Pods|dist|coverage|__generated__|generated|\.next|__pycache__)/|^\.spec/|^docs/map/(map\.json|index\.html)$'
  SKIP="$SKIP"'|(^|/)(package-lock\.json|npm-shrinkwrap\.json|pnpm-lock\.yaml|bun\.lockb?|go\.sum|[^/]*\.lock|packages\.lock\.json|gradle\.lockfile|Package\.resolved)$'
  SKIP="$SKIP"'|\.min\.(js|css)$|\.(map|snap)$|_pb2(_grpc)?\.pyi?$|\.pb\.go$|\.(g|freezed)\.dart$|\.(generated|designer|g)\.[A-Za-z]+$'
  # With -z, a moved file has an empty name, and the old and the new names come in the next two lines.
  LINES=$( { g diff --relative -M --numstat -z "$MB" | lines | awk -F'\t' '{ n = $1 + $2; binary = ($1 == "-"); p = $3
        if (p == "") { getline; getline; p = $0 }
        if (!binary) print n "\t" p }'
      untracked | while IFS= read -r f; do grep -Iq . "$f" 2>/dev/null && printf '%s\t%s\n' "$(grep -c '' "$f")" "$f"; done
    } | SKIP="$SKIP" awk -F'\t' '$1 > 0 && $2 !~ ENVIRON["SKIP"]')   # with -v, awk would drop the "\" of "\."
  MARKED=$(printf '%s\n' "$LINES" | cut -f2 | grep . | LC_ALL=C tr '\n' '\0' | g check-attr -z --stdin linguist-generated | lines \
    | awk 'NR % 3 == 1 { f = $0 } NR % 3 == 0 && /^(set|true)$/ { print f }')
  LINES=$(printf '%s\n' "$LINES" | while IFS=$'\t' read -r n f; do
    [ -z "$f" ] && continue
    printf '%s\n' "$MARKED" | grep -qxF -- "$f" && continue
    [ -f "$f" ] && head -5 "$f" | grep -qE 'DO NOT EDIT|@generated|[Cc]ode generated' && continue
    printf '%s\t%s\n' "$n" "$f"; done)
  N=$(printf '%s\n' "$LINES" | awk '{ n += $1 } END { print n + 0 }')
  if [ "$N" -le "$LIMIT" ]; then
    echo "$(m "Size of the change: $N lines. The limit for a good review is $LIMIT." "Tamanho da mudança: $N linhas. O limite para uma boa revisão é $LIMIT.")"
  else
    echo "$(m "WARNING  the change has $N lines, above $LIMIT: a review of this size misses more defects." "AVISO  a mudança tem $N linhas, acima de $LIMIT: uma revisão desse tamanho deixa passar mais defeitos.")"
    printf '%s\n' "$LINES" | awk -F'\t' '{ d = $2; if (!sub(/\/.*/, "/", d)) d = "./"; s[d] += $1 } END { for (d in s) print s[d] "\t" d }' | sort -rn | head -5 | awk -F'\t' '{ printf "  %-24s %s\n", $2, $1 }'
    echo "$(m "  Divide it by requirement or task, each part with its own tests, and review one at a time." "  Divida por requisito ou tarefa, cada parte com os próprios testes, e revise uma por vez.")"
  fi
  echo "$(m "  Counted: lines added and removed. Not counted: .spec/, generated files and dependencies." "  Contam as linhas acrescentadas e removidas. Não contam .spec/, arquivos gerados e dependências.")"
  [ -z "$BASE" ] && echo "$(m "  The main branch was not found: only what is not committed was compared. To choose the base: scripts/change-check.sh <branch>" "  A branch principal não foi encontrada: só o que falta commitar foi comparado. Para escolher a base: scripts/change-check.sh <branch>")"
fi
exit 0
