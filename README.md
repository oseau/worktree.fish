# gw

> A git worktree manager for [Fish shell][fish]

[![MIT License](https://img.shields.io/badge/license-MIT-007EC7.svg?style=flat-square)](/LICENSE)
[![Fish Shell](https://img.shields.io/badge/fish-v3.0+-007EC7.svg?style=flat-square)](https://fishshell.com)

A lightweight Fish shell plugin for managing git worktrees with a simple interface. Works with both [Oh My Fish][omf] and [fisher][fisher].

## Features

- **Add worktrees** - Create new worktrees with branches in a predictable naming scheme
- **Remove worktrees** - Clean up worktrees and their branches safely
- **List worktrees** - See all worktrees with current branch info
- **Quick navigation** - Jump between worktrees and main repo
- **Pull changes** - Merge worktree branch changes to main repo unstaged
- **Tab completion** - Full autocompletion for branches and worktree names
- **Robust detection** - Uses `git rev-parse` for reliable worktree detection

## Installation

### With [Oh My Fish][omf]

```fish
omf install worktree
```

**Note:** This repo uses `master` as the default branch for OMF compatibility.

### With [fisher][fisher]

```fish
fisher install oseau/worktree.fish
```

### Manual

Clone this repository and symlink the function and completion files:

```fish
git clone https://github.com/oseau/worktree.fish ~/.local/share/worktree.fish
ln -s ~/.local/share/worktree.fish/functions/gw.fish ~/.config/fish/functions/gw.fish
ln -s ~/.local/share/worktree.fish/completions/gw.fish ~/.config/fish/completions/gw.fish
```

## Usage

```fish
# Create a new worktree and branch
gw add feature-xyz
gw a feature-xyz

# Remove current worktree and branch
gw rm

# List all worktrees
gw ls
gw l

# Change to a worktree
gw cd <worktree-name>    # Go to specific worktree
gw cd                    # Go to main repository

# Pull branch changes to main repo (unstaged)
gw pull <branch-name>    # Must be run from main repo

# Show help
gw help
gw h
```

## How It Works

When you create a worktree with `gw add <branch>`:

1. Creates a new directory named `<current-repo>--<branch>` alongside your main repo
2. Creates a new branch with the specified name
3. Switches to the new worktree directory

For example, if you're in `~/projects/myapp` and run `gw add feature-login`:

- A worktree is created at `~/projects/myapp--feature-login`
- A new branch `feature-login` is created
- You're automatically switched to that directory

## Examples

```fish
# In your main project directory
~/projects/myapp (main) $ gw add feature-auth

# Output:
# Created worktree: ../myapp--feature-auth (branch: feature-auth)

# Now you're in the new worktree
~/projects/myapp--feature-auth (feature-auth) $

# List all worktrees
~/projects/myapp--feature-auth (feature-auth) $ gw ls

# Output:
# myapp (main)          (branch: main)
# myapp--feature-auth * (branch: feature-auth)

# Go back to main repo
~/projects/myapp--feature-auth (feature-auth) $ gw cd

# Output:
# Changed to main repo: ~/projects/myapp

# Remove the worktree when done
~/projects/myapp--feature-auth (feature-auth) $ gw rm

# Output:
# This will delete:
#   Worktree: myapp--feature-auth
#   Branch: feature-auth
# Confirm? [y/N] y
# Removed worktree and branch
# Current directory: ~/projects/myapp

# Pull worktree changes to main repo (unstaged)
~/projects/myapp (main) $ gw pull feature-auth

# Output:
# Merged changes from 'feature-auth' (unstaged)
# Review and commit when ready
```

## Commands

| Command | Aliases | Description |
|---------|---------|-------------|
| `gw add <branch>` | `gw a` | Create new worktree and branch |
| `gw rm` | `gw r` | Remove current worktree and branch |
| `gw ls` | `gw l` | List all worktrees |
| `gw cd [worktree]` | `gw c` | Change directory (no args = main repo) |
| `gw pull <branch>` | - | Merge branch changes unstaged (run from main repo) |
| `gw help` | `gw h` | Show help message |

## Safety

- `gw rm` won't work if you're in the main repository (prevents accidental deletion)
- `gw pull` must be run from the main repository (prevents accidental pulls in worktrees)
- Confirmation prompt before removing worktrees
- Uses `git rev-parse --git-common-dir` for robust worktree detection

## Optional Abbreviations

For even faster commands, you can add these abbreviations to your Fish config (`~/.config/fish/config.fish`):

```fish
abbr --add gwa gw add
abbr --add gwcd gw cd
abbr --add gwl gw ls
abbr --add gwp gw pull
abbr --add gwr gw rm
```

This allows you to type:
- `gwa` → expands to `gw add`
- `gwcd` → expands to `gw cd`
- `gwl` → expands to `gw ls`
- `gwp` → expands to `gw pull`
- `gwr` → expands to `gw rm`

## License

[MIT](LICENSE) © [oseau][author]

[fish]: https://fishshell.com
[omf]: https://github.com/oh-my-fish/oh-my-fish
[fisher]: https://github.com/jorgebucarezco/fisher
[author]: https://github.com/oseau
