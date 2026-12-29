#!/usr/bin/env bash
# Installs Lastro SDD Lite in a project. You choose which existing files are replaced; the originals are kept.
# Instala o Lastro SDD Lite num projeto. Você escolhe quais arquivos são substituídos; os originais ficam guardados.
#
#   ./install.sh /path/to/project                  project files in English
#   ./install.sh /path/to/project --lang pt-BR     arquivos do projeto em português
#
# - a file that does not exist in the project → copied
# - an existing .gitignore                    → receives only the missing lines
# - a file of an older version, not edited   → updated; removed if the flow no longer has it
# - any other existing file                   → you choose: replace it, with the original kept in _previous-flow/,
#                                               or keep it, with the flow's version next to it as <file>.sdd-new
#   Without a terminal, nothing is replaced. To choose without questions: --replace all | none | file,file
# - .agents/skills                            → link to .claude/skills (Codex reads from here)
#
# Without --lang, a project that already uses the flow keeps its language; a new one gets English.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"; DST=""; LANG_OPT=""; REPLACE=""
while [ $# -gt 0 ]; do case "$1" in
  --lang) LANG_OPT="${2:-}"; [ $# -ge 2 ] && shift ;;
  --lang=*) LANG_OPT="${1#*=}" ;;
  --replace) REPLACE="${2:-}"; [ $# -ge 2 ] && shift ;;
  --replace=*) REPLACE="${1#*=}" ;;
  -*) echo "unknown option: $1"; exit 1 ;;
  *) DST="$1" ;;
esac; shift; done
[ -n "$DST" ] || { echo "usage: ./install.sh /path/to/project [--lang en|pt-BR] [--replace all|none|file,file]"; exit 1; }
[ -d "$DST" ] || { echo "folder does not exist: $DST"; exit 1; }
DST="$(cd "$DST" && pwd)"

if [ -z "$LANG_OPT" ]; then
  if [ -f "$DST/.spec/lang" ]; then LANG_OPT="$(tr -d '[:space:]' < "$DST/.spec/lang")"
  elif grep -qs '^- \*\*Projeto:\*\*' "$DST/.spec/profile.md"; then LANG_OPT=pt-BR   # installed before 4.0
  else LANG_OPT=en; fi
fi
case "$LANG_OPT" in en) ;; pt|pt-br|pt-BR|pt_BR) LANG_OPT=pt-BR ;; *) echo "unsupported language: $LANG_OPT (use en or pt-BR)"; exit 1 ;; esac
m() { if [ "$LANG_OPT" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

NEW=0; KEPT=0; MERGED=0; UPDATED=0; REMOVED=0; CONFLICTS=()

# previous.sha256 lists the files of the published versions: a match means the project did not edit the file.
# The documents in .spec/ belong to the project and are never replaced.
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
unedited() {  # file, relative path
  case "$2" in .spec/features/_template/*|.spec/features/_template-quick/*) ;; .spec/*) return 1 ;; esac
  [ -f "$HERE/previous.sha256" ] && [ ! -L "$1" ] && grep -qxF "$(sha "$1")  $2" "$HERE/previous.sha256"
}

install_file() {  # source, relative path
  local f="$1" rel="$2" target="$DST/$2" line added=0
  mkdir -p "$(dirname "$target")"
  if [ ! -e "$target" ]; then
    cp -p "$f" "$target"; NEW=$((NEW + 1))
  elif [ "$rel" = ".gitignore" ]; then
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      grep -qxF -- "$line" "$target" || { [ "$added" -eq 0 ] && printf '\n# Lastro SDD\n' >> "$target"; echo "$line" >> "$target"; added=1; }
    done < <(grep -v '^#' "$f")
    MERGED=$((MERGED + added))
  elif cmp -s "$f" "$target"; then
    KEPT=$((KEPT + 1))
  elif unedited "$target" "$rel"; then
    cp -p "$f" "$target"; UPDATED=$((UPDATED + 1))
  else
    cp -p "$f" "$target.sdd-new"; CONFLICTS+=("$rel")
  fi
}

# .claude/settings.json holds the protections. The rules of one of its lists, one per line and with the quotes:
rules() { tr -d '\r\n' < "$1" | sed -nE 's/.*"'"$2"'"[[:space:]]*:[[:space:]]*\[(([^]"]|"([^"\\]|\\.)*")*)\].*/\1/p' | grep -oE '"([^"\\]|\\.)*"' || true; }
PUSH='^"Bash\(git( -\*| -C \*)? push( \*|:\*)?\)"$'
chose_push() { [ -n "$(rules "$1" ask | grep -E "$PUSH")" ] && [ -z "$(rules "$1" deny | grep -E "$PUSH")" ]; }
# Rules of one list of a file that are in neither list of the other one. The ones about push are left out if the project chose approval.
only_in() {  # file, list, other file, file with the choice about push
  local known; known="$(rules "$3" deny; rules "$3" ask)"
  rules "$1" "$2" | while IFS= read -r r; do
    printf '%s\n' "$known" | grep -qxF -- "$r" && continue
    chose_push "$4" && printf '%s\n' "$r" | grep -qE "$PUSH" && continue
    printf '%s\n' "$r"; done
}
# Replacing the file does not remove a protection of the project nor undo its choice about push.
carry_rules() {  # replaced file, new file
  local tmp move=""; tmp="$(mktemp)"; chose_push "$1" && move=1
  DENY="$(only_in "$1" deny "$2" "$1")" ASK="$(only_in "$1" ask "$2" "$1")" MOVE="$move" awk '
    function put(s,   a, n, i) { n = split(s, a, "\n"); for (i = 1; i <= n; i++) if (a[i] != "") print "      " a[i] "," }
    ENVIRON["MOVE"] != "" && /^ *"Bash\(git (-\* )?push( \*)?\)",$/ { held = held $0 "\n"; next }
    { print }
    /"deny": \[$/ { put(ENVIRON["DENY"]) }
    /"ask": \[$/ { put(ENVIRON["ASK"]); printf "%s", held }' "$2" > "$tmp" && cat "$tmp" > "$2"; rm -f "$tmp"
}

# Before 4.2, any file that cited a requirement counted as its test. What the project already used is declared below.
OLD_TRACE=0; [ -f "$DST/scripts/req-trace.sh" ] && [ ! -f "$DST/scripts/test-files.sh" ] && OLD_TRACE=1

# The English kit is complete; the other language replaces the files that have a translation.
while IFS= read -r -d '' f; do
  rel="${f#"$HERE/kit"/}"; src="$f"
  [ "$LANG_OPT" != en ] && [ -f "$HERE/i18n/$LANG_OPT/kit/$rel" ] && src="$HERE/i18n/$LANG_OPT/kit/$rel"
  install_file "$src" "$rel"
done < <(find "$HERE/kit" -type f ! -name .DS_Store -print0)

# Files of older versions that no longer exist in the flow
if [ -f "$HERE/previous.sha256" ]; then
  while IFS= read -r rel; do
    [ -e "$HERE/kit/$rel" ] && continue
    if [ -f "$DST/$rel" ] && unedited "$DST/$rel" "$rel"; then
      rm "$DST/$rel"; REMOVED=$((REMOVED + 1)); rmdir "$(dirname "$DST/$rel")" 2>/dev/null || true
    fi
  done < <(cut -c67- "$HERE/previous.sha256" | sort -u)
fi

# Codex reads skills from .agents/skills; Claude Code, from .claude/skills. One folder, two names.
if [ ! -e "$DST/.agents/skills" ]; then
  mkdir -p "$DST/.agents"
  ln -s ../.claude/skills "$DST/.agents/skills" 2>/dev/null \
    || { cp -R "$DST/.claude/skills" "$DST/.agents/skills"; m "warning: symbolic link not available; .agents/skills was COPIED (update both together)." "aviso: link simbólico indisponível; .agents/skills foi COPIADO (atualize os dois juntos)."; echo; }
fi

chmod +x "$DST"/scripts/*.sh 2>/dev/null || true
[ "$OLD_TRACE" -eq 0 ] || (cd "$DST" && SDD_LANG="$LANG_OPT" bash "$HERE/kit/scripts/req-trace.sh" --declare)

echo "$(m "Lastro SDD installed in" "Lastro SDD instalado em") $DST ($LANG_OPT)"
echo "  $(m "new" "novos"): $NEW · $(m "updated" "atualizados"): $UPDATED · $(m "removed" "removidos"): $REMOVED · $(m "identical" "idênticos"): $KEPT · $(m ".gitignore updated" ".gitignore atualizado"): $([ "$MERGED" -gt 0 ] && m yes sim || m no não)"
# Which of the existing files are replaced. ON[i]=1 means replaced. AGENTS.md and CLAUDE.md are suggested, because the
# flow does not work without its own; the project's rules return through /setup.
if [ ${#CONFLICTS[@]} -gt 0 ]; then
  ON=(); for c in "${CONFLICTS[@]}"; do
    case "$REPLACE" in
      all) ON+=(1) ;;
      none) ON+=(0) ;;
      "") if [ -t 0 ] && [ -t 1 ] && { [ "$c" = AGENTS.md ] || [ "$c" = CLAUDE.md ]; }; then ON+=(1); else ON+=(0); fi ;;
      *) case ",$REPLACE," in *",$c,"*) ON+=(1) ;; *) ON+=(0) ;; esac ;;
    esac
  done
  if [ -z "$REPLACE" ] && [ -t 0 ] && [ -t 1 ]; then
    echo
    m "These files already existed. [x] is replaced: the original is kept in _previous-flow/, and nothing is deleted. [ ] stays as it is." "Estes arquivos já existiam. [x] é substituído: o original fica guardado em _previous-flow/, e nada é apagado. [ ] fica como está."; echo
    while :; do
      echo; for i in "${!CONFLICTS[@]}"; do printf '  %3d [%s] %s\n' $((i + 1)) "$([ "${ON[$i]}" = 1 ] && echo x || echo ' ')" "${CONFLICTS[$i]}"; done
      echo; m "Numbers to switch (e.g. 2 5) · a = all · n = none · Enter = confirm" "Números para ligar ou desligar (ex.: 2 5) · a = todos · n = nenhum · Enter = confirmar"; printf '\n> '
      # End of input without an answer: nothing is replaced.
      if ! IFS= read -r ANSWER; then for i in "${!ON[@]}"; do ON[$i]=0; done; break; fi
      [ -z "$ANSWER" ] && break
      case "$ANSWER" in
        a|A) for i in "${!ON[@]}"; do ON[$i]=1; done ;;
        n|N) for i in "${!ON[@]}"; do ON[$i]=0; done ;;
        *[!0-9\ ,]*) m "Not understood: " "Não entendi: "; echo "$ANSWER" ;;
        *) for n in ${ANSWER//,/ }; do n=$((10#$n)); [ "$n" -ge 1 ] && [ "$n" -le ${#CONFLICTS[@]} ] && ON[$((n - 1))]=$((1 - ON[n - 1])); done ;;
      esac
    done
  fi

  STORE="$DST/_previous-flow"; KEEP=(); CHANGED=0
  for i in "${!CONFLICTS[@]}"; do
    c="${CONFLICTS[$i]}"
    if [ "${ON[$i]}" != 1 ]; then KEEP+=("$c"); continue; fi
    # Without the dot, and with another name for AGENTS.md and CLAUDE.md: agents load those even in subfolders.
    t="${c#.}"; case "$c" in AGENTS.md|CLAUDE.md) t="${c%.md}.old.md" ;; esac
    base="$t"; n=2; while [ -e "$STORE/$t" ]; do t="$base.$n"; n=$((n + 1)); done
    mkdir -p "$(dirname "$STORE/$t")"
    if [ ! -f "$STORE/README.md" ]; then
      { m "# Files replaced by the flow" "# Arquivos substituídos pelo fluxo"; echo; echo
        m "The originals of what Lastro SDD replaced in this project. No agent loads this folder. To bring over rules, commands or parts of these files, type \`/setup previous\` in the agent, or \`/setup previous CLAUDE.md\` for a single one. To put a whole file back, move it to its original path. When nothing here is needed anymore, delete the folder." "Os originais do que o Lastro SDD substituiu neste projeto. Nenhum agente carrega esta pasta. Para trazer regras, comandos ou trechos destes arquivos, digite \`/setup previous\` no agente, ou \`/setup previous CLAUDE.md\` para um só. Para devolver um arquivo inteiro, mova-o para o caminho original. Quando nada daqui for mais necessário, apague a pasta."; echo; echo; } > "$STORE/README.md"
    fi
    mv "$DST/$c" "$STORE/$t"; mv "$DST/$c.sdd-new" "$DST/$c"
    [ "$c" != .claude/settings.json ] || carry_rules "$STORE/$t" "$DST/$c"
    printf -- '- [ ] `_previous-flow/%s` ← `%s`\n' "$t" "$c" >> "$STORE/README.md"; CHANGED=$((CHANGED + 1))
  done
  chmod +x "$DST"/scripts/*.sh 2>/dev/null || true
  if [ "$CHANGED" -gt 0 ]; then
    echo; echo "$(m "Replaced, with the original in _previous-flow/" "Substituídos, com o original em _previous-flow/"): $CHANGED. $(m "To bring your rules over: /setup previous" "Para trazer as suas regras: /setup previous")"
  fi
  if [ ${#KEEP[@]} -gt 0 ]; then
    echo; m "Kept as they were (the flow's version is next to them, as .sdd-new; /setup merges the two):" "Mantidos como estavam (a versão do fluxo ficou ao lado, como .sdd-new; o /setup junta as duas):"; echo
    printf '  %s\n' "${KEEP[@]}"
    S="$DST/.claude/settings.json"; MISSING=""
    case " ${KEEP[*]} " in *" .claude/settings.json "*) MISSING="$(only_in "$S.sdd-new" deny "$S" "$S")" ;; esac
    if [ -n "$MISSING" ]; then
      echo; m "Protections of this version that .claude/settings.json does not have yet. /setup adds them:" "Proteções desta versão que o .claude/settings.json ainda não tem. O /setup acrescenta:"; echo
      printf '%s\n' "$MISSING" | sed 's/^"/  /; s/"$//'
    fi
  fi
fi
# Commands of a version older than 3.5. They have the same names as the skills and would remain active next to them.
if [ -f "$DST/.claude/commands/start.md" ] && grep -qE 'state\.md|SESSION' "$DST/.claude/commands/start.md"; then
  echo
  m "This project has an older version of the flow, in .claude/commands. Its commands remain active. In the agent, type /setup: it sets the old files aside, in _previous-flow/, and brings your rules to the new ones." "Este projeto tem uma versão mais antiga do fluxo, em .claude/commands. Os comandos dela continuam ativos. No agente, digite /setup: ele guarda os arquivos antigos em _previous-flow/ e leva as suas regras para os novos."; echo
fi
echo
echo "$(m "Next step, in this terminal" "Próximo passo, neste terminal"):  cd \"$DST\" && claude   →   /start"
