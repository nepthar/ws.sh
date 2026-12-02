#!/usr/bin/env bash
workspace="wssh"

# Workspace for ws.sh itself. Named "wssh" because ws.sh's own functions
# already use the `ws.` prefix.

## Run the tests
wssh.test() {
  ./test/run.sh
}

## Print the dispatch block, for pasting into an existing workspace.sh
wssh.stanza() {
  sed -n '/^# Run a command when/,$p' workspace.template
}


# Run a command when this file is executed rather than sourced. Keep this last.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  set -euo pipefail
  cd "$(dirname "$0")"
  if declare -F "$workspace.${1:-}" >/dev/null; then
    "$workspace.$1" "${@:2}"
  else
    echo "$workspace commands:" >&2
    awk -F'[.(]' -v ws="$workspace" '/^## /{help=substr($0,4)} $1==ws{printf "  %-16s %s\n",$2,help; help=""}' "$0" >&2
    exit 1
  fi
fi
