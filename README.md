# dbx

Create, list and delete [railway-devbox](https://github.com/raaidrt/railway-devbox)
boxes from a Mac, and open a Rex session on a new box. `dbx` uses the Railway
CLI's own login, so it keeps no Railway token.

Boxes come from your Railway templates of the `railway-devbox` images: one
Railway project per box, named `devbox-<name>`, which is also its tailnet name.

## Install (macOS only)

Needs: the Railway CLI and jq (the installer offers to `brew install` them), the
Tailscale app (logged in, MagicDNS on), and the Rex app.

```sh
gh repo clone raaidrt/dbx ~/dbx && ~/dbx/install.sh
dbx setup
```

Or without cloning first (the installer clones into `~/.local/share/dbx` with `gh`,
since the repo is private):

```sh
gh api repos/raaidrt/dbx/contents/install.sh -H 'Accept: application/vnd.github.raw' | bash
```

The installer links `~/.local/bin/dbx` to the script in the clone (set
`DBX_BIN_DIR` to put it elsewhere), says so if that directory isn't on your
`PATH`, and changes nothing else. Run it again to update (it pulls the clone it
manages; for your own clone, `git pull`). `install.sh --uninstall` removes the
command and leaves your settings.

## Commands

```sh
dbx setup          # once: Railway login, find templates, SSH config, Rex, optional Tailscale API token
dbx healthcheck    # anything missing or expired? (exit 1 -> run dbx setup again)
dbx list
dbx create foo [--browser]   # project + box "devbox-foo", waits for SSH, opens a Rex session
dbx delete foo
```

- **Unique names.** `dbx create` refuses a name that is already a box, a Railway
  project, or a tailnet device (online or offline), and asks for another.
  With a Tailscale API token it can remove a stale offline device holding the name.
- **No per-box host setup.** `dbx setup` shows a `Host devbox-*` block, the
  file it goes in and what each line does, and adds it to the **top** of
  `~/.ssh/config` only if you type `y` (after backing the file up to
  `~/.ssh/config.dbx-backup`). At the top, because ssh uses the first value it
  finds, so an existing `Host *` can't override it. If the block is already
  there, setup changes nothing. The block sets `User dev` and turns off
  host-key pinning for `devbox-*` only: Tailscale already authenticates the
  box, and a recreated box reuses its name with a new host key. The Mac's Tailscale app resolves box names with MagicDNS, so no
  `ProxyCommand` is needed. `dbx create` adds the box to Rex's hosts
  (`rex hosts add`) and `dbx delete` removes it.
- **Where settings live.** Template codes etc.: `~/.config/dbx/config`. The
  optional Tailscale API token (create it at admin console -> Settings -> Keys;
  it expires after at most 90 days, and `healthcheck` will notice) lives in the
  login Keychain under service `dbx`. Box secrets stay in your Railway templates;
  `healthcheck` checks they are filled in without reading them out.
- **Deleting** a template box deletes its Railway project. If your Railway account
  uses 2FA, the Railway CLI asks for a code.
- **Image repo.** `dbx` looks for templates that deploy
  `ghcr.io/raaidrt/railway-devbox:{base,browser}`; set `DBX_IMAGE_REPO` to use another.
