ws.sh - Shell Workspaces
========================

A workspace is a project directory with a `workspace.sh` at its root. That file
holds the handful of commands you always end up needing for the project - run
the tests, tail the logs, rebuild the container - as ordinary bash functions.
`ws.sh` gives you a comma (`,`) to find those projects and run those commands.

```
$ , herd                 # enter the herd workspace (a child shell)
[herd] $ , test          # run herd.test in its own process, from the project root
[herd] $ ,               # cd back to the project root
[herd] $ exit            # back to where you started
```

`workspace.sh` is useful on its own. Someone who has never heard of `ws.sh` can
run `./workspace.sh test` and get exactly what `, test` gives you.


How it works
------------

- **Entering** starts a child `bash` that loads your normal profile and then
  sources `workspace.sh`, so anything at its top level (exports, a greeting)
  runs. `exit` returns you to the shell you came from, untouched.
- **Running a command** is `bash workspace.sh <command>`: a fresh process, from
  the project root, under `set -euo pipefail`. A command cannot change your
  shell, and a new command works the moment you save the file.

The top level of `workspace.sh` runs on entry *and* on every command, so keep it
cheap.


Installation
------------

1. Clone this repo anywhere.
2. Source `init.bash` from your `~/.bash_profile` or `~/.bashrc`:

   ```bash
   source ~/local/ws.sh/init.bash
   ```
3. Optionally put `$workspace` in your `$PS1`.


Usage
-----

| Command | What it does |
|---|---|
| `, <name>` | Enter a workspace by known name, directory, or file |
| `,` | Outside a workspace: enter the one in the current directory |
| `, <cmd> [args]` | Inside: run a workspace command |
| `, help` | Inside: list the commands (any unknown command does this) |
| `,` | Inside: `cd` to the project root |
| `,,` | Inside: reload the workspace in a fresh shell |
| `ws.new [name]` | Create a `workspace.sh` here from the template |
| `ws.add` | Inside: remember this workspace by name (a symlink in `known/`) |
| `ws.ls` | List known workspaces |
| `ws.rm <name>` | Forget one |
| `ws.info` | Show what ws.sh knows about this shell |
| `ws.enter [name]` | What `,` calls. Inside a workspace, switches to another |

`,,` is only needed after changing the top level of the file, such as an export.


The workspace.sh file
---------------------

```bash
#!/usr/bin/env bash
workspace="myname"

export DATABASE_URL="postgres://localhost/dev"

## Run the test suite
myname.test() {
  go test ./...
}

# Run a command when this file is executed rather than sourced. Keep this last.
if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
  ...
fi
```

- Commands are functions named `<workspace>.<command>`.
- The `## ` line above a function is its help text.
- The block at the bottom is what makes `./workspace.sh <cmd>` work. It is the
  same ten lines in every workspace file; copy it from `workspace.template`.


Tests
-----

`./test/run.sh`, or `, test` from inside this repo's own workspace.
