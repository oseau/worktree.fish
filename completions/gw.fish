# Completions for gw (git worktree manager)

complete --command gw --exclusive

# Main subcommands
complete --command gw --exclusive --condition __fish_use_subcommand --arguments add --description "Create a new worktree and branch"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments a --description "Create a new worktree and branch"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments rm --description "Remove current worktree and branch"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments r --description "Remove current worktree and branch"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments ls --description "List all worktrees"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments l --description "List all worktrees"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments cd --description "Change to worktree (no args = main repo)"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments c --description "Change to worktree (no args = main repo)"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments pull --description "Merge branch changes unstaged"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments help --description "Show help message"
complete --command gw --exclusive --condition __fish_use_subcommand --arguments h --description "Show help message"

# gw add: complete branch names
complete --command gw --exclusive --condition "__fish_seen_subcommand_from add a" --arguments "(__fish_git_branches)" --description "Branch name"

# gw pull: complete branch names
complete --command gw --exclusive --condition "__fish_seen_subcommand_from pull" --arguments "(__fish_git_branches)" --description "Branch name"

# gw cd: complete worktree names (optional)
complete --command gw --exclusive --condition "__fish_seen_subcommand_from cd c" --arguments "(
    command git worktree list 2>/dev/null | while read line
        set path (string split ' ' \$line)[1]
        basename \$path
    end
)" --description "Worktree name (or omit for main repo)"
