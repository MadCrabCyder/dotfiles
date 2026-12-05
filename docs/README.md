# Linux dotfiles

My Bash, tmux, and Atuin configuration for Linux.

## Install

Requires Bash, Git, curl, and SSH access to `MadCrabCyder/dotfiles` through the `gh_mcc` host alias in `~/.ssh/config`.

```bash
curl -fsSL https://raw.githubusercontent.com/MadCrabCyder/dotfiles/master/tools/dots-install.sh | bash
```

The installer clones the repository into `~/.dots` and checks out the tracked root files and `.config/` into your home directory. This includes `LICENSE` and leaves out `tools/` and `docs/`. It moves conflicting files to `~/dotfiles-backup`, configures `master` to track `origin/master`, and installs Atuin.

Open a new Bash terminal to load the configuration.

For an existing install, enable sparse checkout before pulling the new layout.

```bash
dots sparse-checkout set --cone .config
dots pull
```

Run `./tools/dots-test.sh` from the normal clone to test the installer in a disposable Fedora container.

## Manage dotfiles

The `dots` function runs Git against `~/.dots` with your home directory as the working tree.

```bash
dots status
dots pull
dots_check
```

### Prompt indicators

- `[⋯:✓]` Clean and up to date
- `[⋯:↓]` Behind upstream
- `[⋯:↑]` Ahead of upstream
- `[⋯:!]` Local changes
- `[⋯:↕]` Diverged from upstream
- `[⋯:?]` No upstream configured

The prompt compares against the last fetched upstream. Run `dots_check` to fetch and compare with the latest remote state, or `dots_check --local` to use the last fetch.

## Repair upstream tracking on an existing install

If `dots_check` reports “No upstream configured for the current dotfiles branch,” run these commands once on each affected machine.

```bash
dots config --local remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
dots fetch origin
dots branch --set-upstream-to=origin/master master
dots_check --local
```

This repair preserves local commits and uncommitted edits. If `dots` is unavailable, run `exec bash -il` to load the installed Bash configuration first.
