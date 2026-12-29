# What counts as a test file. Read by req-trace.sh and change-check.sh; not executed on its own.
#
# By name: test_x.py, x_test.go, x.test.ts, x.spec.ts, XTest.java, x.feature... By folder: tests/, __tests__/, spec/, e2e/...
# Tests kept somewhere else: declare the folders, or the files, in .spec/profile.md, between backticks:
#   - **Test folders:** `qa`, `tools/check.py`

DECLARED=$(sed -nE 's/^- \*\*(Test folders|Pastas de teste):\*\*//p' .spec/profile.md 2>/dev/null | grep -oE '`[^`]+`' | tr -d '`' | sed -E 's|^\./||; s|/+$||' | paste -sd'|' -)

# awk functions, used with -v decl="$DECLARED"
TEST_FILES_AWK='
function is_doc(p) { return tolower(p) ~ /\.(md|mdx|markdown|rst|adoc|txt|html?|pdf)$/ }
function is_test(p,   n, c, i, b, l, k, d, data) {
  sub(/^\.\//, "", p)
  k = split(decl, d, "|"); for (i = 1; i <= k; i++) if (d[i] != "" && (p == d[i] || index(p, d[i] "/") == 1)) return 1
  if (is_doc(p)) return 0
  n = split(p, c, "/"); b = c[n]; l = tolower(b)
  if (l ~ /\.(feature|bats|t)$/) return 1
  data = (l ~ /\.(json|ya?ml|toml|xml|csv|ini|sql|graphql|proto|lock)$/)
  if (!data && l ~ /(^|[-_.])(tests?|testes?|specs?|e2e|cy)[-_.]/) return 1
  if (!data && (b ~ /^Tests?[A-Z]/ || b ~ /[a-z0-9](Tests?|TestCase|Spec|IT)\.[A-Za-z]+$/)) return 1
  for (i = 1; i < n; i++) {
    l = tolower(c[i])
    if (l ~ /^(.*[-_.])?(tests?|testes?|e2e)([-_.].*)?$/ || c[i] ~ /[a-z0-9]Tests?$/) return 1
    if (!data && l ~ /^(specs?|acceptance|cypress)$/) return 1
  }
  return 0
}'
