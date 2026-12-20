#!/usr/bin/env bash
# Installs Lastro SDD Lite in a project, without overwriting anything.
# Instala o Lastro SDD Lite num projeto, sem sobrescrever nada.
#
#   ./install.sh /path/to/project                  project files in English
#   ./install.sh /path/to/project --lang pt-BR     arquivos do projeto em português
#
# - a file that does not exist in the project → copied
# - an existing .gitignore                    → receives only the missing lines
# - a file of an older version, not edited   → updated; removed if the flow no longer has it
# - any other existing file                   → NOT touched; the flow's version is saved next to it as
#                                               <file>.sdd-new for you to compare
# - .agents/skills                            → link to .claude/skills (Codex reads from here)
#
# Without --lang, a project that already uses the flow keeps its language; a new one gets English.
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"; DST=""; LANG_OPT=""
while [ $# -gt 0 ]; do case "$1" in
  --lang) LANG_OPT="${2:-}"; [ $# -ge 2 ] && shift ;;
  --lang=*) LANG_OPT="${1#*=}" ;;
  -*) echo "unknown option: $1"; exit 1 ;;
  *) DST="$1" ;;
esac; shift; done
[ -n "$DST" ] || { echo "usage: ./install.sh /path/to/project [--lang en|pt-BR]"; exit 1; }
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
  case "$2" in .spec/features/_template/*) ;; .spec/*) return 1 ;; esac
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

echo "$(m "Lastro SDD installed in" "Lastro SDD instalado em") $DST ($LANG_OPT)"
echo "  $(m "new" "novos"): $NEW · $(m "updated" "atualizados"): $UPDATED · $(m "removed" "removidos"): $REMOVED · $(m "identical" "idênticos"): $KEPT · $(m ".gitignore updated" ".gitignore atualizado"): $([ "$MERGED" -gt 0 ] && m yes sim || m no não)"
if [ ${#CONFLICTS[@]} -gt 0 ]; then
  echo
  m "Already existed and were NOT changed (the flow's version is next to them, as .sdd-new):" "Já existiam e NÃO foram alterados (a versão do fluxo ficou ao lado, como .sdd-new):"; echo
  printf '  %s\n' "${CONFLICTS[@]}"
  m 'Compare and merge by hand, or ask the agent: "merge the .sdd-new files".' 'Compare e junte à mão, ou peça ao agente: "junte os arquivos .sdd-new".'; echo
fi
echo
echo "$(m "Next step" "Próximo passo"):  cd \"$DST\" && claude   →   /start"
