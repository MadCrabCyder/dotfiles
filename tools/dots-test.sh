#!/usr/bin/env bash

set -euo pipefail

tools_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
repo_dir=$(dirname -- "$tools_dir")
test_dir=$(mktemp -d)
trap 'rm -rf -- "$test_dir"' EXIT

# Copy the Git objects so SELinux can relabel the fixture independently.
git clone --bare --no-hardlinks "$repo_dir" "$test_dir/origin.git"
cp -- "$tools_dir/dots-install.sh" "$test_dir/"

podman run --rm -it \
    --volume "$test_dir:/test:ro,Z" \
    registry.fedoraproject.org/fedora:44 bash -euc '
        dnf install -y git curl openssh-clients tmux

        git config --global url."file:///test/origin.git".insteadOf \
            "gh_mcc:MadCrabCyder/dotfiles.git"

        bash /test/dots-install.sh

        if [[ -e "$HOME/tools" || -e "$HOME/docs" ]]; then
            printf "Expected tools/ and docs/ to stay out of the home checkout.\n" >&2
            exit 1
        fi

        upstream=$(git --git-dir="$HOME/.dots" --work-tree="$HOME" \
            rev-parse --abbrev-ref --symbolic-full-name "@{upstream}")
        if [[ "$upstream" != origin/master ]]; then
            printf "Expected upstream origin/master, got %s\n" "$upstream" >&2
            exit 1
        fi

        printf "\nTracking %s. Run dots_check to check sync, or exit to remove the container.\n" "$upstream"
        exec bash -il
    '
