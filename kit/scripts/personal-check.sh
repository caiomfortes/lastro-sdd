#!/usr/bin/env bash
# Personal preferences: warns about a value the flow does not know, a personal file in Git or not ignored, and a worktree without them.
# Called by verify.sh --check. It changes nothing and never fails: the exit is always 0.
#   --shared   lists what looks personal in the profile of the project; the update to 4.3 calls it
set -uo pipefail
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }
warn() { echo "$(m WARNING AVISO): $1"; }

# text between single quotes in a command; sed, because the escape of ${x//} changes between versions of bash
quote() { printf '%s' "$1" | sed "s/'/'\\\\''/g"; }

clean() { LC_ALL=C tr -d '\000-\010\013-\037\177'; }

MINE=.spec/profile.local.md

if [ "${1:-}" = --shared ]; then
  P=.spec/profile.md; [ -f "$P" ] || exit 0
  # Choices different from the factory value, except the ones marked as the default of the team. The first word is the value.
  export LC_ALL=C   # a byte that is not valid UTF-8 does not stop sed
  tr -d '\r' < "$P" | grep -viE 'team default|valor da equipe' | sed -nE 's/^\| *(Teaching|Didático|Code writing|Escrita do código) *\| *`?([^|` ]+)[^|]*\|.*/\1 = \2/p' \
    | grep -vE ' = (off|session|sessão|—|-)$' | clean | sed "s#^#  $P: #"
  # Paths of one machine. Only the path is shown: up to the closing backtick or, without one, up to the next space.
  # A container, a route and a common configuration file are not of anybody.
  S='(~/|(file://|/mnt/[a-z])?/(Users|home)/|/Volumes/|\$HOME/|%USERPROFILE%|[A-Za-z]:\\Users\\)'
  FOUND="$(sed -E 's#(GET|POST|PUT|PATCH|DELETE|HEAD|OPTIONS) +/[^ `]*##g' "$P" | grep -noE "\`$S[^\`]*\`|(^|[^[:alnum:]_./~])$S[^][:space:]\`|)\"'<>,;]*" | clean \
    | sed -E 's/^([0-9]+:)[^~\/$%A-Za-z]*/\1 /; s/`$//' | grep -vE ' (~/\.|/home/(node|runner|app|vscode)(/|$))' || true)"
  N="$(printf '%s' "$FOUND" | grep -c .)"
  printf '%s\n' "$FOUND" | grep . | head -5 | sed "s#^#  $P:#"
  [ "$N" -le 5 ] || echo "  +$((N - 5)) $(m "other paths in $P" "outros caminhos em $P")"
  exit 0
fi

# value of a line of the modes table, with the names of the two languages
value() { tr -d '\r' < "$MINE" | sed -nE 's/^\| *('"$1"') *\| *`?([^|` ]+)[^|]*\|.*/\2/p' | tail -1; }
known() {  # names of the line, accepted values
  local v name; v="$(value "$1")"; name="$(sed -nE 's/^\| *('"$1"') *\|.*/\1/p' "$MINE" | tail -1)"
  [ -z "$v" ] || printf '%s\n' "$v" | grep -qixE "$2" || warn "$MINE: $name = \"$v\". $(m "Unknown value: the one of the project applies. Accepted" "Valor desconhecido: vale o do projeto. Aceitos"): ${2//|/, }"
}
if [ -f "$MINE" ]; then
  known 'Push' 'approval|blocked|aprovação|proibido'
  known 'Teaching|Didático' 'on|off'
  known 'Code writing|Escrita do código' 'session|sessão|sonnet|opus'
fi

git rev-parse --git-dir > /dev/null 2>&1 || exit 0
for f in "$MINE" .claude/settings.local.json; do
  if [ -e "$f" ] && ! git ls-files --error-unmatch -- "$f" > /dev/null 2>&1 && { git check-ignore -q -- "$f"; [ $? -eq 1 ]; }; then
    warn "$f $(m "is not ignored by Git, and it belongs to one person: git add would include it." "não é ignorado pelo Git, e é de uma pessoa só: o git add o incluiria.")"
    let_in="$(git check-ignore -v -- "$f" | cut -f1 | clean)"   # the line that lets it in, if there is one
    if [ -n "$let_in" ]; then echo "  $(m "Because of this line:" "Por causa desta linha:") $let_in"
    else echo "  mkdir -p \"\$(git rev-parse --git-path info)\" && printf '\\n/%s\\n' '$(quote "$(git rev-parse --show-prefix | sed 's/[][*?\\]/\\&/g')$f")' >> \"\$(git rev-parse --git-path info/exclude)\""; fi
  fi
  if git ls-files --error-unmatch -- "$f" > /dev/null 2>&1; then
    warn "$f $(m "is in Git, and it belongs to one person. To take it out and keep the file here:" "está no Git, e é de uma pessoa só. Para retirar e manter o arquivo aqui:")"
    echo "  git rm --cached $f"
    echo "  $(m "The Git history still has it." "O histórico do Git continua com ele.")"
  fi
done

# A linked worktree has its own Git folder; the first of the list is the main one.
real() { (cd "$1" 2>/dev/null && pwd -P); }
if [ ! -e "$MINE" ] && [ "$(real "$(git rev-parse --git-dir)")" != "$(real "$(git rev-parse --git-common-dir)")" ]; then
  src="$(git worktree list --porcelain | sed -n '1s/^worktree //p')/$(git rev-parse --show-prefix)$MINE"
  if [ -f "$src" ]; then
    warn "$(m "this worktree does not have your preferences, which are in the main folder. To copy them:" "esta worktree não tem as suas preferências, que estão na pasta principal. Para copiar:")"
    echo "  cp '$(quote "$src")' $MINE"
  fi
fi
exit 0
