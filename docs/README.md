# Linux dotfiles

## Install

Requires Bash, Git, curl, and SSH access to `MadCrabCyder/dotfiles` through the `gh_mcc` host alias in `~/.ssh/config`.

```bash
curl -fsSL https://raw.githubusercontent.com/MadCrabCyder/dotfiles/master/tools/dots-install.sh | bash
```

The installer clones the repository into `~/.dots` and checks out the tracked root files and `.config/` into your home directory. This includes `LICENSE` and leaves out `tools/` and `docs/`. It moves conflicting files to `~/dotfiles-backup`, configures `master` to track `origin/master`, and installs Atuin.

Open a new Bash terminal to load the configuration.

## Update an existing install

On each machine with an existing `~/.dots` install, run this once before your next pull.

```bash
dots sparse-checkout set --cone .config
dots pull --ff-only
```

This keeps the repository's root files and `.config/` in your home checkout and skips `tools/` and `docs/` on future pulls. If you already pulled the new layout, running the sparse-checkout command also removes clean tracked copies of those files from your home checkout.

If Git reports a missing upstream, follow the [upstream repair steps](#repair-upstream-tracking-on-an-existing-install), then retry the pull.

## Test in Fedora with Podman

With Podman installed, run this from the repository root.

```bash
./tools/dots-test.sh
```

The script launches a disposable Fedora 44 container, installs Git, curl, OpenSSH clients, and tmux, then runs your working copy of the installer. It uses a temporary local Git remote with the committed dotfiles, so the checkout needs no GitHub SSH credentials.

After verifying that the install tracks `origin/master` and omits `tools/` and `docs/` from the container's home directory, the script opens an interactive Bash shell with the dotfiles loaded. Run `dots_check` to check sync or start `tmux` to test its configuration. Type `exit` to remove the container and its temporary Git fixture.

## Manage dotfiles

The `dots` function runs Git against `~/.dots` with your home directory as the working tree.

```bash
dots status
dots pull
dots_check
```

### Prompt indicators

| dots    | git        | Description            |
| ------- | ---------- | ---------------------- |
| `[⋯✓]` | `[main·✓]` | Clean and up to date   |
| `[⋯↓]` | `[main·↓]` | Behind upstream        |
| `[⋯↑]` | `[main·↑]` | Ahead of upstream      |
| `[⋯!]` | `[main·!]` | Local changes          |
| `[⋯↕]` | `[main·↕]` | Diverged from upstream |
| `[⋯?]` | `[main·?]` | No upstream configured |

Markers can combine. For example, `[main·!↓]` means the working tree has local changes and the branch is behind upstream.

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
