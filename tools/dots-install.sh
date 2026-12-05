#!/usr/bin/env bash

set -euo pipefail

DOTFILES_REPO="gh_mcc:MadCrabCyder/dotfiles.git"
DOTFILES_DIR="$HOME/.dots"
BACKUP_DIR="$HOME/dotfiles-backup"

function dots {
    /usr/bin/git --git-dir="$DOTFILES_DIR" --work-tree="$HOME" "$@"
}

echo "📦 Cloning dotfiles from $DOTFILES_REPO..."

# Clone as a bare repo
git clone --bare --branch master "$DOTFILES_REPO" "$DOTFILES_DIR"

# Write the cone rules before checkout so the conflict backup runs before Git populates the index.
dots config core.sparseCheckout true
dots config core.sparseCheckoutCone true
mkdir -p "$DOTFILES_DIR/info"
printf '%s\n' '/*' '!/*/' '/.config/' > "$DOTFILES_DIR/info/sparse-checkout"

echo "📁 Backing up conflicting files..."
mkdir -p "$BACKUP_DIR"

dots ls-tree -r -z --name-only HEAD | while IFS= read -r -d '' file; do
    case "$file" in
        .config/*) ;;
        */*) continue ;;
    esac

    if [[ -e "$HOME/$file" || -L "$HOME/$file" ]]; then
        mkdir -p "$BACKUP_DIR/$(dirname -- "$file")"
        mv -- "$HOME/$file" "$BACKUP_DIR/$file"
        echo "Backed up $HOME/$file -> $BACKUP_DIR/$file"
    fi
done

dots read-tree -m -u HEAD

dots config --local status.showUntrackedFiles no

# Save the fetch mapping Git uses to resolve the upstream branch.
echo "🔧 Configuring tracking..."
dots config remote.origin.fetch '+refs/heads/*:refs/remotes/origin/*'
dots fetch origin
dots branch --set-upstream-to=origin/master master

echo "✅ Dotfiles installed and tracking origin/master"

echo "🌀 Installing Atuin..."
curl --proto '=https' --tlsv1.2 -LsSf https://github.com/atuinsh/atuin/releases/latest/download/atuin-installer.sh |
    ATUIN_NO_MODIFY_PATH=1 sh
