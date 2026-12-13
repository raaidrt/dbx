# dbx

Create, list and delete [railway-devbox](https://github.com/raaidrt/railway-devbox)
boxes from a Mac, and open a Rex session on a new box.

## Install (macOS)

```sh
curl -fsSL https://raw.githubusercontent.com/raaidrt/dbx/main/install.sh | bash
dbx setup
```

Run the same command again to update. `~/.local/share/dbx/install.sh --uninstall` removes it.

## Use

```sh
dbx healthcheck              # is everything set up? if not, run dbx setup
dbx list
dbx create foo [--browser]   # box "devbox-foo", opens a Rex session when ready
dbx rex foo                  # open a Rex window on devbox-foo
dbx delete foo
```

For `dbx` to add new boxes to Rex's sidebar by itself, turn on Rex > Settings >
General > Remote Control, and allow your terminal app under System Settings >
Privacy & Security > Accessibility (without that, you press Cmd-V, Return).
