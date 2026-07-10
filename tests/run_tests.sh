#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
TMP_DIR="$(mktemp -d)"
trap 'rm -rf "$TMP_DIR"' EXIT
PASS=0
FAIL=0

check() {
  local name="$1"
  local expected="$2"
  local actual="$3"
  if [[ "$actual" == "$expected" ]]; then
    PASS=$((PASS + 1))
    printf 'ok %s\n' "$name"
  else
    FAIL=$((FAIL + 1))
    printf 'not ok %s\n' "$name" >&2
    printf 'expected: %s\n' "$expected" >&2
    printf 'actual:   %s\n' "$actual" >&2
  fi
}

run_ptpl() {
  "$ROOT_DIR/bin/ptpl" "$@"
}

cat > "$TMP_DIR/defaults.yml" <<'YAML'
RUN_ID: 42
MODEL: eval-model
YAML

cat > "$TMP_DIR/prompt.tmpl" <<'TMPL'
Run ${RUN_ID} on $MODEL
Question: ${QUESTION}
TMPL

actual="$(RUN_ID=99 QUESTION='why?' run_ptpl --template "$TMP_DIR/prompt.tmpl" --config "$TMP_DIR/defaults.yml")"
expected=$'Run 99 on eval-model\nQuestion: why?'
check "environment overrides config" "$expected" "$actual"

actual="$(run_ptpl --template "$TMP_DIR/prompt.tmpl" --config "$TMP_DIR/defaults.yml" --allow-missing)"
expected=$'Run 42 on eval-model\nQuestion: '
check "allow missing leaves empty" "$expected" "$actual"

if run_ptpl --template "$TMP_DIR/prompt.tmpl" --config "$TMP_DIR/defaults.yml" >/dev/null 2>&1; then
  FAIL=$((FAIL + 1))
  printf 'not ok missing variable exits nonzero\n' >&2
else
  PASS=$((PASS + 1))
  printf 'ok missing variable exits nonzero\n'
fi

actual="$(run_ptpl --template "$TMP_DIR/prompt.tmpl" --config "$TMP_DIR/defaults.yml" --list-vars)"
expected=$'MODEL\nRUN_ID'
check "list vars sorted" "$expected" "$actual"

printf '\n%s passed, %s failed\n' "$PASS" "$FAIL"
if ((FAIL > 0)); then
  exit 1
fi
