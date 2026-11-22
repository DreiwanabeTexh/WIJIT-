#!/usr/bin/env bash
# One command for the same checks CI runs (macOS/Linux/Git Bash). From the repository root:
#   tool/check.sh                 analyze + Flutter tests + Kotlin tests
#   tool/check.sh --skip-kotlin   skip the slower Kotlin tests
# Exit code 0 = everything passed. Run it before you open a pull request.
set -u
failed=()

step() {
  local name="$1"; shift
  echo; echo "=== $name ==="
  if "$@"; then echo "ok: $name"; else echo "FAILED: $name"; failed+=("$name"); fi
}

kotlin_tests() { (cd android && ./gradlew :app:testDebugUnitTest); }

step "flutter pub get" flutter pub get
step "dart analyze" dart analyze
step "flutter test" flutter test
if [ "${1:-}" != "--skip-kotlin" ]; then step "Kotlin unit tests" kotlin_tests; fi

echo
if [ ${#failed[@]} -eq 0 ]; then echo "ALL CHECKS PASSED"; exit 0; fi
echo "FAILED: ${failed[*]}"; exit 1
