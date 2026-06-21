# shellcheck shell=bash

declare -A CONFIG_VALUES=()
declare -A ENV_OVERRIDES=()
declare -A RESOLVED_VARS=()

config_reset() {
  CONFIG_VALUES=()
  ENV_OVERRIDES=()
  RESOLVED_VARS=()
}

config_trim() {
  local value
  read -r value <<< "$1"
  printf '%s' "$value"
}

config_parse_file() {
  local file="$1"
  local line key value
  if [[ ! -f "$file" ]]; then
    printf 'ptpl: config not found: %s\n' "$file" >&2
    return 1
  fi
  while IFS= read -r line || [[ -n "$line" ]]; do
    if [[ "$line" =~ ^[[:space:]]*$ ]]; then
      continue
    fi
    if [[ "$line" =~ ^[[:space:]]*# ]]; then
      continue
    fi
    if [[ "$line" =~ ^[[:space:]]*([A-Za-z_][A-Za-z0-9_]*)[[:space:]]*:[[:space:]]*(.*)$ ]]; then
      key="${BASH_REMATCH[1]}"
      value="$(config_trim "${BASH_REMATCH[2]}")"
      CONFIG_VALUES["$key"]="$value"
    else
      printf 'ptpl: invalid config line: %s\n' "$line" >&2
      return 1
    fi
  done < "$file"
}

config_set_override() {
  local pair="$1"
  local key value
  if [[ "$pair" != *=* ]]; then
    printf 'ptpl: --set expects NAME=VALUE\n' >&2
    return 1
  fi
  key="${pair%%=*}"
  value="${pair#*=}"
  if [[ ! "$key" =~ ^[A-Za-z_][A-Za-z0-9_]*$ ]]; then
    printf 'ptpl: invalid variable name: %s\n' "$key" >&2
    return 1
  fi
  ENV_OVERRIDES["$key"]="$value"
}

config_resolve() {
  local name
  for name in "${!CONFIG_VALUES[@]}"; do
    RESOLVED_VARS["$name"]="${CONFIG_VALUES[$name]}"
  done
  for name in "${!ENV_OVERRIDES[@]}"; do
    RESOLVED_VARS["$name"]="${ENV_OVERRIDES[$name]}"
  done
  for name in "${!RESOLVED_VARS[@]}"; do
    if [[ -n "${!name+x}" ]]; then
      RESOLVED_VARS["$name"]="${!name}"
    fi
  done
}

config_list_vars() {
  local name
  for name in "${!RESOLVED_VARS[@]}"; do
    printf '%s\n' "$name"
  done | LC_ALL=C sort
}
