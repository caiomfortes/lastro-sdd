#!/usr/bin/env bash
# Instala o Lastro SDD Lite dentro de um projeto, sem sobrescrever nada.
#
#   ./instalar.sh /caminho/do/projeto
#
# Regras:
#   - arquivo que não existe no projeto  → copiado
#   - .gitignore que já existe           → recebe só as linhas que faltam
#   - qualquer outro arquivo que já existe → NÃO é tocado; a versão do fluxo é salva
#                                            ao lado como <arquivo>.sdd-novo para você comparar
#   - .agents/skills                     → link para .claude/skills (o Codex lê daqui)
#
# Por que não "cp -r": copiar por cima apaga o README, o .gitignore e o CI que o projeto
# já tinha, sem aviso. Num repositório baixado do GitHub, isso é perder trabalho alheio.
set -euo pipefail

SRC="$(cd "$(dirname "$0")/kit" && pwd)"
DST="${1:-}"
[ -n "$DST" ] || { echo "uso: ./instalar.sh /caminho/do/projeto"; exit 1; }
[ -d "$DST" ] || { echo "pasta não existe: $DST"; exit 1; }
DST="$(cd "$DST" && pwd)"

NEW=0; KEPT=0; MERGED=0; CONFLICTS=()

while IFS= read -r -d '' f; do
  rel="${f#"$SRC"/}"
  target="$DST/$rel"
  mkdir -p "$(dirname "$target")"
  if [ ! -e "$target" ]; then
    cp -p "$f" "$target"; NEW=$((NEW + 1))
  elif [ "$rel" = ".gitignore" ]; then
    added=0
    while IFS= read -r line; do
      [ -z "$line" ] && continue
      grep -qxF -- "$line" "$target" || { [ "$added" -eq 0 ] && printf '\n# Lastro SDD\n' >> "$target"; echo "$line" >> "$target"; added=1; }
    done < <(grep -v '^#' "$f")
    MERGED=$((MERGED + added))
  elif cmp -s "$f" "$target"; then
    KEPT=$((KEPT + 1))
  else
    cp -p "$f" "$target.sdd-novo"; CONFLICTS+=("$rel")
  fi
done < <(find "$SRC" -type f -print0)

# Codex lê skills de .agents/skills; o Claude Code, de .claude/skills. Uma pasta, dois nomes.
if [ ! -e "$DST/.agents/skills" ]; then
  mkdir -p "$DST/.agents"
  ln -s ../.claude/skills "$DST/.agents/skills" 2>/dev/null \
    || { cp -R "$DST/.claude/skills" "$DST/.agents/skills"; echo "aviso: link simbólico indisponível; .agents/skills foi COPIADO (atualize os dois juntos)."; }
fi

chmod +x "$DST"/scripts/*.sh 2>/dev/null || true

echo "Lastro SDD instalado em $DST"
echo "  novos: $NEW · idênticos: $KEPT · .gitignore atualizado: $([ "$MERGED" -gt 0 ] && echo sim || echo não)"
if [ ${#CONFLICTS[@]} -gt 0 ]; then
  echo
  echo "Já existiam e NÃO foram alterados (a versão do fluxo ficou ao lado, como .sdd-novo):"
  printf '  %s\n' "${CONFLICTS[@]}"
  echo "Compare e junte à mão, ou peça ao agente: \"junte os arquivos .sdd-novo\"."
fi
echo
echo "Próximo passo:  cd \"$DST\" && claude   →   /start"
