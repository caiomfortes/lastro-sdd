#!/usr/bin/env bash
# Verificação canônica do projeto.
# Um comando único para o agente rodar, uma saída curta para ele ler.
#
# Detecta a stack sozinho pelos arquivos marcadores do projeto e roda apenas o
# que estiver instalado. Para sobrescrever a detecção, preencha a tabela de
# comandos em .spec/profile.md e crie .spec/verify.local.sh (ver o fim deste arquivo).
#
#   ./scripts/verify.sh            verificação completa
#   ./scripts/verify.sh --check    só as pré-condições de ambiente
#   ./scripts/verify.sh --fast     pula testes e build (lint e tipos apenas)
#
# Saída curta de propósito: o agente lê isto. Logs longos, redirecione para .tmp/.
set -uo pipefail

FAILED=0
STEPS=0
FAST=0
[ "${1:-}" = "--fast" ] && FAST=1

have() { command -v "$1" >/dev/null 2>&1; }

step() {
  local name="$1"; shift
  STEPS=$((STEPS + 1))
  echo "----- $name -----"
  if "$@"; then echo "OK    $name"; else echo "FAIL  $name"; FAILED=1; fi
}

# npm script existe no package.json?
npm_has() { [ -f package.json ] && grep -q "\"$1\"[[:space:]]*:" package.json; }

# ─── pré-condições ──────────────────────────────────────────────────────────
# Python: quem roda os comandos? uv e poetry gerenciam o próprio ambiente; sem eles,
# exigimos venv ativo — exceto no CI, onde o job instala direto no Python do runner.
PY=""
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  if [ -f uv.lock ] && have uv; then PY="uv run"
  elif [ -f poetry.lock ] && have poetry; then PY="poetry run"
  elif [ -n "${CI:-}" ]; then PY=""
  elif ! python3 -c "import os,sys; sys.exit(0 if os.environ.get('VIRTUAL_ENV') or os.environ.get('CONDA_PREFIX') or '.venv' in sys.prefix else 1)" 2>/dev/null; then
    echo "BLOQUEADO: ambiente virtual Python inativo."
    echo "  source .venv/bin/activate    (ou use uv/poetry, que o script detecta sozinho)"
    exit 2
  fi
fi

# Node: qual gerenciador? O lockfile diz.
PM="npm"
[ -f pnpm-lock.yaml ] && PM="pnpm"
[ -f yarn.lock ] && PM="yarn"
{ [ -f bun.lockb ] || [ -f bun.lock ]; } && PM="bun"
# Sem dependências declaradas, a instalação não cria node_modules, e não há o que exigir.
if [ -f package.json ] && [ ! -d node_modules ] && tr -d '[:space:]' < package.json | grep -qE '[dD]ependencies":\{"|"workspaces":'; then
  echo "BLOQUEADO: node_modules ausente.  $PM install"
  exit 2
fi

if [ "${1:-}" = "--check" ]; then echo "Ambiente OK"; exit 0; fi

echo "Detectando stack..."

# ─── Python ─────────────────────────────────────────────────────────────────
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  echo "  Python${PY:+ (via $PY)}"
  pyhas() { [ -n "$PY" ] || have "$1"; }   # com uv/poetry, a ferramenta vive no ambiente deles
  if pyhas ruff; then step "ruff" $PY ruff check .
  elif have flake8; then step "flake8" flake8 .; fi
  pyhas mypy && grep -qs mypy pyproject.toml requirements*.txt && step "mypy" $PY mypy . --ignore-missing-imports
  if [ "$FAST" -eq 0 ]; then
    if [ -f manage.py ]; then
      step "django check" $PY python manage.py check
      step "django test"  $PY python manage.py test --verbosity 1
    elif pyhas pytest; then
      step "pytest" $PY pytest -q
    fi
  fi
fi

# ─── Node / TypeScript ──────────────────────────────────────────────────────
if [ -f package.json ]; then
  echo "  Node ($PM)"
  npm_has lint       && step "lint"        $PM run lint
  npm_has typecheck  && step "typecheck"   $PM run typecheck
  [ -f tsconfig.json ] && ! npm_has typecheck && step "tsc" npx --no-install tsc --noEmit
  if [ "$FAST" -eq 0 ]; then
    npm_has test  && step "test"  $PM run test
    npm_has build && step "build" $PM run build
  fi
fi

# ─── Go ─────────────────────────────────────────────────────────────────────
if [ -f go.mod ] && have go; then
  echo "  Go"
  step "go vet" go vet ./...
  [ "$FAST" -eq 0 ] && step "go test" go test ./...
fi

# ─── Rust ───────────────────────────────────────────────────────────────────
if [ -f Cargo.toml ] && have cargo; then
  echo "  Rust"
  step "clippy" cargo clippy --quiet -- -D warnings
  [ "$FAST" -eq 0 ] && step "cargo test" cargo test --quiet
fi

# ─── Ruby ───────────────────────────────────────────────────────────────────
if [ -f Gemfile ]; then
  echo "  Ruby"
  have rubocop && step "rubocop" rubocop --format simple
  [ "$FAST" -eq 0 ] && have rspec && step "rspec" rspec --format progress
fi

# ─── PHP ────────────────────────────────────────────────────────────────────
if [ -f composer.json ]; then
  echo "  PHP"
  [ -x vendor/bin/phpstan ] && step "phpstan" vendor/bin/phpstan analyse --no-progress
  [ "$FAST" -eq 0 ] && [ -x vendor/bin/phpunit ] && step "phpunit" vendor/bin/phpunit
fi

# ─── Java / Kotlin ──────────────────────────────────────────────────────────
if [ "$FAST" -eq 0 ]; then
  [ -f pom.xml ] && have mvn && step "maven verify" mvn -q verify
  { [ -f build.gradle ] || [ -f build.gradle.kts ]; } && [ -x ./gradlew ] && step "gradle check" ./gradlew check --console=plain -q
fi

# ─── Swift ──────────────────────────────────────────────────────────────────
if [ -f Package.swift ] && have swift; then
  echo "  Swift"
  have swiftlint && step "swiftlint" swiftlint --quiet
  [ "$FAST" -eq 0 ] && step "swift test" swift test
fi

# ─── Elixir ─────────────────────────────────────────────────────────────────
if [ -f mix.exs ] && have mix; then
  echo "  Elixir"
  step "format" mix format --check-formatted
  [ "$FAST" -eq 0 ] && step "mix test" mix test
fi

# ─── verificações do projeto ────────────────────────────────────────────────
# Monorepo, layout incomum ou comando próprio: crie .spec/verify.local.sh com linhas como
#   step "api: testes" bash -c 'cd apps/api && npm test'
# Fica separado deste arquivo para não se perder quando o fluxo é atualizado.
if [ -f .spec/verify.local.sh ]; then echo "  .spec/verify.local.sh"; . ./.spec/verify.local.sh; fi

# ─── resultado ──────────────────────────────────────────────────────────────
echo
if [ "$STEPS" -eq 0 ]; then
  echo "RESULTADO: nenhuma verificação executada."
  echo "Stack não detectada ou ferramentas não instaladas."
  echo "Preencha .spec/profile.md e crie .spec/verify.local.sh."
  exit 3
fi
if [ "$FAILED" -eq 0 ]; then echo "RESULTADO: verde ($STEPS verificações)"; else echo "RESULTADO: vermelho"; fi
exit $FAILED
