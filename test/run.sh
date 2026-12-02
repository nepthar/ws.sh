#!/usr/bin/env bash
# Smoke test for ws.sh. Run: ./test/run.sh

root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(realpath "$(mktemp -d)")
trap 'rm -rf "$tmp"' EXIT
failed=0

check() { # <label> <actual> <expected substring>
  if [[ "$2" == *"$3"* ]]; then echo "ok   $1"; else echo "FAIL $1: wanted [$3] in [$2]"; failed=1; fi
}

export HOME=$tmp                 # keep the real profile out of workspace shells
touch "$tmp/.bashrc"
source "$root/init.bash"
ws_spaces=$tmp/known
mkdir "$ws_spaces" "$tmp/demo" && cd "$tmp/demo"

ws.new > /dev/null
(mkdir "$tmp/other" && cd "$tmp/other" && ws.new > /dev/null)
file=$tmp/demo/workspace.sh
{ echo 'demo.fail() { return 7; }'; cat "$file"; } > tmp && cat tmp > "$file" && rm tmp

# The dispatch block
check "runs from the workspace root" "$(cd / && "$file" say-hello)" "Hello from demo in $tmp/demo"
check "no command lists commands"    "$("$file" 2>&1)"              "say-hello        Say hello"
check "no command fails"             "$("$file" 2>&1; echo "rc=$?")" "rc=1"
check "unknown command fails"        "$("$file" nope 2>&1; echo "rc=$?")" "rc=1"
check "exit code is passed on"       "$("$file" fail; echo "rc=$?")" "rc=7"
check "sourcing defines commands"    "$(source "$file"; declare -F demo.say-hello)" "demo.say-hello"

# Resolution
ln -s "$file" "$ws_spaces/demo.ws"
check "resolve current dir" "$(_ws.resolve)"            "$file"
check "resolve directory"   "$(_ws.resolve "$tmp/demo")" "$file"
check "resolve file"        "$(_ws.resolve "$file")"     "$file"
check "resolve known name"  "$(cd / && _ws.resolve demo)" "$file"
check "resolve nothing"     "$(cd / && _ws.resolve nope; echo "rc=$?")" "rc=1"
check "ws.ls"               "$(ws.ls)"                   "demo"

# The workspace shell
out=$(cd / && ws.enter demo 2>&1 <<'EOF'
echo "in=$workspace pwd=$PWD"
cd / && , say-hello
, && echo "root=$PWD"
ws.enter "$HOME/other"
echo "switched=$workspace"
EOF
)
check "enter sets workspace and cds" "$out" "in=demo pwd=$tmp/demo"
check ", runs a command"             "$out" "Hello from demo in $tmp/demo"
check ", alone cds to the root"      "$out" "root=$tmp/demo"
check "ws.enter inside switches"     "$out" "switched=other"
check "exit is announced"            "$out" "Exited other"

exit $failed
