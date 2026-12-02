# init.bash - ws.sh setup. Source this from your bash profile.

ws_root=$(cd "${BASH_SOURCE%/*}" && pwd)
ws_spaces=$ws_root/known

# Set by enter.bash inside a workspace shell. Deliberately not exported.
workspace= ws_home= ws_file=

_ws.is_active() { [[ $workspace ]]; }

# Print the workspace file for: nothing (current dir), a known name, a directory or a file.
_ws.resolve() {
  local f=${1:-.}
  [[ -e $ws_spaces/$f.ws ]] && f=$ws_spaces/$f.ws
  [[ -d $f ]] && f=$f/workspace.sh
  [[ -f $f ]] && realpath "$f"
}

_ws.complete() {
  local words
  if [[ $workspace ]]; then
    words=$(grep -o "^$workspace\.[^ (]*" "$ws_file" | cut -d. -f2-)
  else
    words=$(ws.ls)
  fi
  COMPREPLY=($(compgen -W "$words" -- "$2"))
}

## Enter a workspace in a child shell. From inside a workspace, replace the shell instead.
ws.enter() {
  local file
  file=$(_ws.resolve "$1") || { echo "No workspace found for \"${1:-$PWD}\"" >&2; return 1; }
  WS_FILE=$file ${workspace:+exec} bash --rcfile "$ws_root/enter.bash" -i
}

## Create workspace.sh in the current directory, named after it unless given a name
ws.new() {
  [[ -e workspace.sh ]] && { echo "workspace.sh already exists" >&2; return 1; }
  sed "s/{NAME}/${1:-${PWD##*/}}/g" "$ws_root/workspace.template" > workspace.sh
  chmod +x workspace.sh
  echo "Created workspace.sh. Enter it with \`,\` and remember it with \`ws.add\`."
}

## Remember the current workspace so it can be entered by name
ws.add() { ln -sfv "${ws_file:?not in a workspace}" "$ws_spaces/$workspace.ws"; }

## List known workspaces
ws.ls() { ls "$ws_spaces" | sed 's/\.ws$//'; }

## Show what ws.sh knows about this shell
ws.info() {
  cat <<EOF
workspace: $workspace
ws_home:   $ws_home
ws_file:   $ws_file
ws_root:   $ws_root
ws_spaces: $ws_spaces
EOF
}

## Forget a known workspace
ws.rm() { rm "$ws_spaces/${1:?Usage: ws.rm <name>}.ws"; }

# Outside a workspace: enter one. Inside: run a command, or cd to the root.
,() {
  if [[ ! $workspace ]]; then
    ws.enter "$@"
  elif (( $# )); then
    bash "$ws_file" "$@"
  else
    cd "$ws_home"
  fi
}

# Reload the workspace in a fresh shell
,,() { ws.enter "$ws_file"; }

complete -F _ws.complete ,
