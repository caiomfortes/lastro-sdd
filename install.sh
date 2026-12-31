#!/usr/bin/env bash
# Installs Lastro SDD Lite in a project. You choose which existing files are replaced; the originals are kept.
# Instala o Lastro SDD Lite num projeto. Você escolhe quais arquivos são substituídos; os originais ficam guardados.
#
#   ./install.sh /path/to/project                  project files in English
#   ./install.sh /path/to/project --lang pt-BR     arquivos do projeto em português
#
# - a file that does not exist in the project → copied
# - an existing .gitignore or .worktreeinclude → receives only the missing lines
# - a file of an older version, not edited   → updated; removed if the flow no longer has it
# - a document of the project, in .spec/     → never changed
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

quote() { printf "'%s'" "$(printf '%s' "$1" | sed "s/'/'\\\\''/g")"; }
PUSH_KEPT=0; PROFILE_NEW=0; SETTINGS=""; trap 'rm -f "$SETTINGS"' EXIT
NEW=0; KEPT=0; MERGED=0; UPDATED=0; REMOVED=0; CONFLICTS=(); DOCS=()

# previous.sha256 lists the files of the published versions: a match means the project did not edit the file.
# The documents in .spec/ belong to the project and are never replaced.
sha() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1; }
unedited() {  # file, relative path
  case "$2" in .spec/features/_template/*|.spec/features/_template-quick/*) ;; .spec/*) return 1 ;; esac
  [ -f "$HERE/previous.sha256" ] && [ ! -L "$1" ] || return 1
  grep -qxF "$(sha "$1")  $2" "$HERE/previous.sha256" && return 0
  # The settings of 4.3 on, installed with push blocked: only the place of the push rules is different from the published file.
  [ "$2" = .claude/settings.json ] || return 1
  local t r=1; t="$(mktemp)"
  awk '/^ *"Bash\(git (-\* )?push( \*)?\)",$/ { next }
    /^ *"Bash\(git rebase \*\)",$/ { print "      \"Bash(git push *)\","; print "      \"Bash(git -* push)\","; print "      \"Bash(git -* push *)\"," } { print }' "$1" > "$t"
  if blocks_push "$1" && grep -qxF "$(sha "$t")  $2" "$HERE/previous.sha256"; then r=0; fi
  rm -f "$t"; return $r
}

install_file() {  # source, relative path
  local f="$1" rel="$2" target="$DST/$2" line added=0
  mkdir -p "$(dirname "$target")"
  # A project that blocks push receives the new settings with push still blocked.
  if [ "$rel" = .claude/settings.json ] && [ -f "$target" ] && blocks_push "$target"; then
    PUSH_KEPT=1; SETTINGS="$(mktemp)"; cat "$f" > "$SETTINGS"; carry_rules "$target" "$SETTINGS"
    if cmp -s "$SETTINGS" "$target" || unedited "$target" "$rel"; then f="$SETTINGS"; fi
  fi
  if [ ! -e "$target" ]; then
    cp -p "$f" "$target"; NEW=$((NEW + 1)); [ "$rel" != .spec/profile.md ] || PROFILE_NEW=1
  elif [ "$rel" = ".gitignore" ] || [ "$rel" = ".worktreeinclude" ]; then
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      grep -qxF -- "$line" "$target" || { [ "$added" -eq 0 ] && printf '\n# Lastro SDD\n' >> "$target"; echo "$line" >> "$target"; added=1; }
    done < <(grep -v '^#' "$f")
    [ "$rel" = ".worktreeinclude" ] || MERGED=$((MERGED + added))
  elif cmp -s "$f" "$target"; then
    KEPT=$((KEPT + 1))
  elif unedited "$target" "$rel"; then
    if [ "$f" = "$SETTINGS" ]; then cat "$f" > "$target"; else cp -p "$f" "$target"; fi; UPDATED=$((UPDATED + 1))
  elif project_document "$rel"; then
    DOCS+=("$rel")
  else
    cp -p "$f" "$target.sdd-new"; CONFLICTS+=("$rel")
  fi
}
# What the project writes in .spec/ is never replaced, not even with --replace all. An empty model next to it would only confuse.
project_document() { case "$1" in .spec/features/_template/*|.spec/features/_template-quick/*|.spec/lang) return 1 ;; .spec/*) ;; *) return 1 ;; esac; }

# .claude/settings.json holds the protections. Reads it without other tools. $2 is `keys`, for the names at the top and inside
# "permissions", or the name of one list of rules: they come one per line and with the quotes.
settings() {
  tr -d '\r' < "$1" | LC_ALL=C awk -v want="$2" '
    { s = s $0 " " }
    END { n = length(s); d = 0
      for (i = 1; i <= n; i++) { c = substr(s, i, 1)
        if (c == "\"") {
          for (j = i + 1; j <= n; j++) { x = substr(s, j, 1); if (x == "\\") j++; else if (x == "\"") break }
          t = substr(s, i, j - i + 1); i = j
          if (kind[d] == "{" && isname[d]) {
            name[d] = t; isname[d] = 0
            # A repeated name replaces the one before it, as in any JSON reader.
            if (want != "keys" && ((d == 1 && t == "\"permissions\"") || (d == 2 && name[1] == "\"permissions\"" && t == "\"" want "\""))) out = ""
            if (want == "keys" && d == 1) print t
            if (want == "keys" && d == 2 && name[1] == "\"permissions\"") print "permissions." t
          } else if (d == 3 && kind[3] == "[" && name[1] == "\"permissions\"" && name[2] == "\"" want "\"") out = out t "\n"
        }
        else if (c == "{" || c == "[") { d++; kind[d] = c; isname[d] = (c == "{"); name[d] = "" }
        else if (c == "}" || c == "]") d--
        else if (c == ",") isname[d] = (kind[d] == "{")
      }
      printf "%s", out }'
}
rules() { settings "$1" "$2"; }
# What the project configured besides the three lists of rules, as a hook that blocks a command. Replacing the file would lose it.
other_settings() { settings "$1" keys | grep -vxE '"(\$schema|permissions)"|permissions\."(deny|ask|allow)"' | sed 's/^permissions\.//' | tr -d '"' | paste -sd, - | sed 's/,/, /g' || true; }
PUSH='^"Bash\(git( -\*| -C \*)? push( \*|:\*)?\)"$'
WIDE='^"Bash(\((\*|git( |:)\*)\))?"$'   # a general rule that covers push in every form
PART='^"Bash\(\*?git push\*\)"$'          # covers push, but not with an option before it, as git -C
blocks_push() { rules "$1" deny | grep -E "$PUSH|$WIDE|$PART" > /dev/null; }
PUSH_ALL=$'"Bash(git push *)"\n"Bash(git -* push)"\n"Bash(git -* push *)"'
# The forms of push that a project that blocks it lets through.
push_missing() {
  local deny; deny="$(rules "$1" deny)"; ! printf '%s\n' "$deny" | grep -E "$WIDE" > /dev/null || return 0
  printf '%s\n' "$PUSH_ALL" | while IFS= read -r r; do printf '%s\n' "$deny" | grep -xF -- "$r" > /dev/null || printf '%s\n' "$r"; done
}
# Rules of one list of a file that the other file does not have, in the same list or in a stricter one.
only_in() {  # file, list, other file
  local known; known="$(rules "$3" deny; [ "$2" = deny ] || rules "$3" ask)"
  rules "$1" "$2" | while IFS= read -r r; do printf '%s\n' "$known" | grep -xF -- "$r" > /dev/null || printf '%s\n' "$r"; done
}
# The new file never loosens the project: its rules are added, and if it blocked push, push stays blocked in every form.
carry_rules() {  # replaced file, new file
  local tmp block="" deny; tmp="$(mktemp)"; deny="$(only_in "$1" deny "$2")"
  if blocks_push "$1"; then
    block=1; deny="$(printf '%s\n' "$deny" | grep -vE "$PUSH" || true)"$'\n'"$PUSH_ALL"
  fi
  DENY="$deny" ASK="$(only_in "$1" ask "$2")" BLOCK="$block" awk '
    function put(s,   a, n, i) { n = split(s, a, "\n"); for (i = 1; i <= n; i++) if (a[i] != "" && !(ENVIRON["BLOCK"] != "" && list == "ask" && a[i] ~ /^"Bash\(git( -\*| -C \*)? push( \*|:\*)?\)"$/)) print "      " a[i] "," }
    ENVIRON["BLOCK"] != "" && list == "ask" && /^ *"Bash\(git (-\* )?push( \*)?\)",$/ { next }
    { print }
    /"deny": \[$/ { list = "deny"; put(ENVIRON["DENY"]) }
    /"ask": \[$/ { list = "ask"; put(ENVIRON["ASK"]) }
    /^ *\],?$/ { list = "" }' "$2" > "$tmp" && cat "$tmp" > "$2"; rm -f "$tmp"
}

# Before 4.2, any file that cited a requirement counted as its test. What the project already used is declared below.
# Before 4.3, eight more commands were in the menu.
OLD_MENU=0; S="$DST/.claude/skills/budget/SKILL.md"; [ -f "$S" ] && ! grep -q '^user-invocable: false' "$S" && OLD_MENU=1
# Before 4.3, the choices of each person were in the profile of the project.
OLD_PROFILE=0; [ -f "$DST/.spec/profile.md" ] && [ ! -f "$DST/scripts/personal-check.sh" ] && OLD_PROFILE=1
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
[ ${#DOCS[@]} -eq 0 ] || { D="$(printf '%s, ' "${DOCS[@]}")"; echo "  $(m "Documents of the project, kept as they are" "Documentos do projeto, mantidos como estão"): ${D%, }"; }
# Which of the existing files are replaced. ON[i]=1 means replaced. AGENTS.md and CLAUDE.md are suggested, because the
# flow does not work without its own; the project's rules return through /prefs.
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

  STORE="$DST/_previous-flow"; KEEP=(); CHANGED=0; EXTRA=""; LINK=0
  for i in "${!CONFLICTS[@]}"; do
    c="${CONFLICTS[$i]}"
    if [ "${ON[$i]}" != 1 ]; then KEEP+=("$c"); continue; fi
    if [ "$c" = .claude/settings.json ]; then EXTRA="$(other_settings "$DST/$c")"; [ ! -L "$DST/$c" ] || LINK=1; [ "$LINK" -eq 1 ] && { KEEP+=("$c"); continue; }; [ -z "$EXTRA" ] || { KEEP+=("$c"); continue; }; fi
    # Without the dot, and with another name for AGENTS.md and CLAUDE.md: agents load those even in subfolders.
    t="${c#.}"; case "$c" in AGENTS.md|CLAUDE.md) t="${c%.md}.old.md" ;; esac
    base="$t"; n=2; while [ -e "$STORE/$t" ]; do t="$base.$n"; n=$((n + 1)); done
    mkdir -p "$(dirname "$STORE/$t")"
    if [ ! -f "$STORE/README.md" ]; then
      { m "# Files replaced by the flow" "# Arquivos substituídos pelo fluxo"; echo; echo
        m "The originals of what Lastro SDD replaced in this project. No agent loads this folder. To bring over rules, commands or parts of these files, type \`/prefs previous\` in the agent, or \`/prefs previous CLAUDE.md\` for a single one. To put a whole file back, move it to its original path. When nothing here is needed anymore, delete the folder." "Os originais do que o Lastro SDD substituiu neste projeto. Nenhum agente carrega esta pasta. Para trazer regras, comandos ou trechos destes arquivos, digite \`/prefs previous\` no agente, ou \`/prefs previous CLAUDE.md\` para um só. Para devolver um arquivo inteiro, mova-o para o caminho original. Quando nada daqui for mais necessário, apague a pasta."; echo; echo; } > "$STORE/README.md"
    fi
    mv "$DST/$c" "$STORE/$t"; mv "$DST/$c.sdd-new" "$DST/$c"
    [ "$c" != .claude/settings.json ] || carry_rules "$STORE/$t" "$DST/$c"
    printf -- '- [ ] `_previous-flow/%s` ← `%s`\n' "$t" "$c" >> "$STORE/README.md"; CHANGED=$((CHANGED + 1))
  done
  chmod +x "$DST"/scripts/*.sh 2>/dev/null || true
  if [ "$CHANGED" -gt 0 ]; then
    echo; echo "$(m "Replaced, with the original in _previous-flow/" "Substituídos, com o original em _previous-flow/"): $CHANGED. $(m "To bring your rules over: /prefs previous" "Para trazer as suas regras: /prefs previous")"
  fi
  if [ ${#KEEP[@]} -gt 0 ]; then
    echo; m "Kept as they were (the flow's version is next to them, as .sdd-new; /prefs merges the two):" "Mantidos como estavam (a versão do fluxo ficou ao lado, como .sdd-new; o /prefs junta as duas):"; echo
    printf '  %s\n' "${KEEP[@]}"
    if [ "$LINK" -eq 1 ]; then
      echo; m ".claude/settings.json was not replaced, because it is a link to another file. /prefs merges the two." "O .claude/settings.json não foi substituído, porque é um link para outro arquivo. O /prefs junta os dois."; echo
    elif [ -n "$EXTRA" ]; then
      echo; m ".claude/settings.json was not replaced, because the flow's version does not have what the project configured there: $EXTRA. /prefs merges the two." "O .claude/settings.json não foi substituído, porque a versão do fluxo não tem o que o projeto configurou ali: $EXTRA. O /prefs junta as duas."; echo
    fi
    S="$DST/.claude/settings.json"; MISSING=""; ASKING=""
    case " ${KEEP[*]} " in *" .claude/settings.json "*)
      MISSING="$(only_in "$S.sdd-new" deny "$S")"; ASKING="$(only_in "$S.sdd-new" ask "$S")"
      if blocks_push "$S"; then
        ASKING="$(printf '%s\n' "$ASKING" | grep -vE "$PUSH" || true)"
        MISSING="$(printf '%s\n' "$MISSING" "$(push_missing "$S")" | grep . || true)"
      fi ;;
    esac
    show_rules() { printf '%s\n' "$1" | sed 's/^"/  /; s/"$//'; }
    if [ -n "$MISSING" ]; then
      echo; m "Protections of this version that .claude/settings.json does not have yet. /prefs adds them:" "Proteções desta versão que o .claude/settings.json ainda não tem. O /prefs acrescenta:"; echo
      show_rules "$MISSING"
    fi
    if [ -n "$ASKING" ]; then
      echo; m "Commands that should ask for approval, and .claude/settings.json does not say so yet. /prefs adds them:" "Comandos que deveriam pedir aprovação, e o .claude/settings.json ainda não diz isso. O /prefs acrescenta:"; echo
      show_rules "$ASKING"
    fi
  fi
fi
S="$DST/.claude/settings.json"; P="$DST/.spec/profile.md"
if [ "$PUSH_KEPT" -eq 1 ]; then
  echo
  if [ -z "$(push_missing "$S")" ]; then m "git push by the agent stays blocked for the whole project, as it was. To let each person choose, ask in /prefs." "O git push pelo agente continua proibido para o projeto inteiro, como estava. Para cada pessoa escolher, peça no /prefs."
  else m "git push by the agent stays blocked, but not in every form: the rules that are missing are in the list above. /prefs adds them." "O git push pelo agente continua proibido, mas não em todas as formas: as regras que faltam estão na lista acima. O /prefs acrescenta."; fi
  echo
fi
# The Push line, which the agent reads, and the rules. A profile created now follows the rules; in the project's own, the difference is shown.
SAYS="$(tr -d '\r' < "$P" 2>/dev/null | sed -nE 's/^\| *Push *\| *`?([^|` ]+)[^|]*\|.*/\1/p' | head -1)"
RULE=ask; if blocks_push "$S"; then RULE=block; fi
case "$SAYS" in
  blocked|proibido) [ "$RULE" = block ] || { echo; m ".spec/profile.md says push blocked, but .claude/settings.json does not block it: the agent follows the block. To change it, ask in /prefs." "O .spec/profile.md diz push proibido, mas o .claude/settings.json não o proíbe: o agente segue a proibição. Para mudar, peça no /prefs."; echo; } ;;
  ?*) if [ "$RULE" = block ] && [ "$PROFILE_NEW" -eq 1 ]; then
      V="$(m blocked proibido)"; sed -E 's/^(\| *Push *\|)[^|]*\|/\1 `'"$V"'` |/' "$P" > "$P.tmp" && cat "$P.tmp" > "$P"; rm -f "$P.tmp"
    elif [ "$RULE" = block ]; then
      echo; m ".spec/profile.md says push with approval, but .claude/settings.json blocks it: the block applies. To change it, ask in /prefs." "O .spec/profile.md diz push com aprovação, mas o .claude/settings.json o proíbe: vale a proibição. Para mudar, peça no /prefs."; echo
    fi ;;
esac
if [ "$OLD_PROFILE" -eq 1 ]; then
  FOUND="$(cd "$DST" && bash "$HERE/kit/scripts/personal-check.sh" --shared)"
  if [ -n "$FOUND" ]; then
    echo; m "There are personal preferences in the profile of the project. They still apply to everyone, and nothing was moved:" "Há preferências pessoais no perfil do projeto. Continuam valendo para todos, e nada foi movido:"; echo
    printf '%s\n' "$FOUND"
    m "/prefs separates, with you, what is only yours: it goes to .spec/profile.local.md, outside Git. It also looks for accounts and clients, which this list does not show." "O /prefs separa, com você, o que é só seu: vai para .spec/profile.local.md, fora do Git. Ele também procura contas e clientes, que não aparecem nesta lista."; echo
  fi
fi
if [ "$OLD_MENU" -eq 1 ]; then
  echo; m "Left the menu, and no longer run when typed: /setup and /budget (use /prefs), /clarify (offered by /spec), /analyze and /adr (part of /plan). For /verify, /docs and /handoff, ask in your own words." "Saíram do menu, e não funcionam mais digitados: /setup e /budget (use /prefs), /clarify (o /spec oferece), /analyze e /adr (parte do /plan). Para /verify, /docs e /handoff, peça com as suas palavras."; echo
fi
# Commands of a version older than 3.5. They have the same names as the skills and would remain active next to them.
if [ -f "$DST/.claude/commands/start.md" ] && grep -qE 'state\.md|SESSION' "$DST/.claude/commands/start.md"; then
  echo
  m "This project has an older version of the flow, in .claude/commands. Its commands remain active. In the agent, type /prefs: it sets the old files aside, in _previous-flow/, and brings your rules to the new ones." "Este projeto tem uma versão mais antiga do fluxo, em .claude/commands. Os comandos dela continuam ativos. No agente, digite /prefs: ele guarda os arquivos antigos em _previous-flow/ e leva as suas regras para os novos."; echo
fi
echo
echo "$(m "Next step, in this terminal" "Próximo passo, neste terminal"):  cd $(quote "$DST") && claude   →   /start"
