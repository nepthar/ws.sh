# enter.bash - rcfile for a workspace shell. ws.enter runs:
#   WS_FILE=<workspace file> bash --rcfile enter.bash -i

# Your normal shell config, then ws.sh on top of it.
[[ -r ~/.bash_profile ]] && source ~/.bash_profile || source ~/.bashrc
source "${BASH_SOURCE%/*}/init.bash"

ws_file=$WS_FILE ws_home=${WS_FILE%/*}
unset WS_FILE
cd "$ws_home" && source "$ws_file"
trap 'echo "Exited $workspace"' EXIT
