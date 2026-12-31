#!/usr/bin/env bash
# Canonical verification of the project: one command to run, one short output to read.
#
# Detects the stack from the project's marker files and runs only what is installed. To override the
# detection, fill in the commands table in .spec/profile.md and create .spec/verify.local.sh (see the
# end of this file).
#
#   ./scripts/verify.sh            full verification
#   ./scripts/verify.sh --check    only the environment preconditions
#   ./scripts/verify.sh --fast     skips tests and build (lint and types only)
#
# Exit: 0 = green · 1 = red · 2 = environment not ready · 3 = nothing was executed
set -uo pipefail
# Language of the messages: .spec/lang (en or pt-BR), or SDD_LANG.
SDD_L="${SDD_LANG:-$(cat .spec/lang 2>/dev/null)}"
m() { if [ "$SDD_L" = pt-BR ]; then printf '%s' "$2"; else printf '%s' "$1"; fi; }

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

# does the npm script exist in package.json?
npm_has() { [ -f package.json ] && grep -q "\"$1\"[[:space:]]*:" package.json; }

# ─── personal preferences ───────────────────────────────────────────────────
# Only warnings: they do not change the result.
PERSONAL="$(dirname "$0")/personal-check.sh"
[ "${1:-}" = "--check" ] && [ -f "$PERSONAL" ] && bash "$PERSONAL"

# ─── preconditions ──────────────────────────────────────────────────────────
# Python: uv and poetry manage their own environment; without them, an active venv is required,
# except in the CI, where the job installs directly into the runner's Python.
PY=""
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  if [ -f uv.lock ] && have uv; then PY="uv run"
  elif [ -f poetry.lock ] && have poetry; then PY="poetry run"
  elif [ -n "${CI:-}" ]; then PY=""
  elif ! python3 -c "import os,sys; sys.exit(0 if os.environ.get('VIRTUAL_ENV') or os.environ.get('CONDA_PREFIX') or '.venv' in sys.prefix else 1)" 2>/dev/null; then
    echo "$(m "BLOCKED: Python virtual environment inactive." "BLOQUEADO: ambiente virtual Python inativo.")"
    echo "$(m "  source .venv/bin/activate    (or use uv/poetry, which the script detects)" "  source .venv/bin/activate    (ou use uv/poetry, que o script detecta sozinho)")"
    exit 2
  fi
fi

# Node: the lockfile tells which package manager.
PM="npm"
[ -f pnpm-lock.yaml ] && PM="pnpm"
[ -f yarn.lock ] && PM="yarn"
{ [ -f bun.lockb ] || [ -f bun.lock ]; } && PM="bun"
# Without declared dependencies, the installation does not create node_modules: nothing to require.
if [ -f package.json ] && [ ! -d node_modules ] && tr -d '[:space:]' < package.json | grep -qE '[dD]ependencies":\{"|"workspaces":'; then
  echo "$(m "BLOCKED: node_modules missing." "BLOQUEADO: node_modules ausente.")  $PM install"
  exit 2
fi

if [ "${1:-}" = "--check" ]; then echo "$(m "Environment OK" "Ambiente OK")"; exit 0; fi

echo "$(m "Detecting stack..." "Detectando stack...")"

# ─── Python ─────────────────────────────────────────────────────────────────
if [ -f pyproject.toml ] || [ -f requirements.txt ] || [ -f setup.py ]; then
  echo "  Python${PY:+ (via $PY)}"
  pyhas() { [ -n "$PY" ] || have "$1"; }   # with uv/poetry, the tool lives in their environment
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

# ─── project checks ─────────────────────────────────────────────────────────
# Monorepo, unusual layout or own command: create .spec/verify.local.sh with lines such as
#   step "api: tests" bash -c 'cd apps/api && npm test'
# It is separate from this file so it is not lost when the flow is updated.
if [ -f .spec/verify.local.sh ]; then echo "  .spec/verify.local.sh"; . ./.spec/verify.local.sh; fi

# ─── tests that changed without the requirement ─────────────────────────────
# Only a warning: it does not count as a check and does not change the result.
CHANGES="$(dirname "$0")/change-check.sh"
[ -f "$CHANGES" ] && bash "$CHANGES" --tests

# ─── result ─────────────────────────────────────────────────────────────────
echo
if [ "$STEPS" -eq 0 ]; then
  echo "$(m "RESULT: no checks executed." "RESULTADO: nenhuma verificação executada.")"
  echo "$(m "Stack not detected or tools not installed." "Stack não detectada ou ferramentas não instaladas.")"
  echo "$(m "Fill in .spec/profile.md and create .spec/verify.local.sh." "Preencha .spec/profile.md e crie .spec/verify.local.sh.")"
  exit 3
fi
if [ "$FAILED" -eq 0 ]; then echo "$(m "RESULT: green ($STEPS checks)" "RESULTADO: verde ($STEPS verificações)")"; else echo "$(m "RESULT: red" "RESULTADO: vermelho")"; fi
exit $FAILED
