# shellcheck shell=bash

render_text() {
  local text="$1"
  local allow_missing="$2"
  local out=""
  local rest="$text"
  local match name prefix
  while [[ "$rest" =~ \$(\{([A-Za-z_][A-Za-z0-9_]*)\}|([A-Za-z_][A-Za-z0-9_]*)) ]]; do
    match="${BASH_REMATCH[0]}"
    name="${BASH_REMATCH[2]:-${BASH_REMATCH[3]}}"
    prefix="${rest%%"$match"*}"
    out+="$prefix"
    if [[ -n "${!name+x}" ]]; then
      out+="${!name}"
    elif [[ -n "${RESOLVED_VARS[$name]+x}" ]]; then
      out+="${RESOLVED_VARS[$name]}"
    elif [[ "$allow_missing" == "1" ]]; then
      out+=""
    else
      printf 'ptpl: missing variable: %s\n' "$name" >&2
      return 1
    fi
    rest="${rest#*"$match"}"
  done
  out+="$rest"
  printf '%s' "$out"
}

render_template_file() {
  local template="$1"
  local allow_missing="$2"
  local content
  if [[ ! -f "$template" ]]; then
    printf 'ptpl: template not found: %s\n' "$template" >&2
    return 1
  fi
  content="$(cat -- "$template"; printf x)"
  content="${content%x}"
  render_text "$content" "$allow_missing"
}
