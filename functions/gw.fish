# gw: Git Worktree manager
#
# Usage: gw <subcommand> [args]
#
# Subcommands:
#   gw a, add <branch>    Create a new worktree and branch
#   gw r, rm              Remove current worktree and branch
#   gw l, ls              List all worktrees
#   gw c, cd <worktree>   Change to a worktree directory
#   gw pull <branch>      Merge branch changes unstaged (run from main repo)
#   gw h, help            Show help message

function gw --description "Git worktree manager"
    set --local cmd $argv[1]

    switch "$cmd"
        case "" h help
            # Show help message
            echo "Usage: gw <subcommand> [args]"
            echo ""
            echo "Subcommands:"
            echo "  gw a, add <branch>    Create a new worktree and branch"
            echo "  gw r, rm              Remove current worktree and branch"
            echo "  gw l, ls              List all worktrees"
            echo "  gw c, cd [worktree]   Change to worktree (no args = main repo)"
            echo "  gw pull <branch>      Merge branch changes unstaged (run from main repo)"
            echo "  gw h, help            Show this help message"

        case a add
            # Add new worktree
            _gw_add $argv[2..-1]

        case r rm
            # Remove current worktree
            _gw_rm

        case l ls
            # List all worktrees
            _gw_list

        case c cd
            # Change to worktree directory
            _gw_cd $argv[2..-1]

        case pull
            # Pull branch changes unstaged
            _gw_pull $argv[2..-1]

        case '*'
            echo "gw: Unknown command: \"$cmd\" (see gw help for usage)" >&2
            return 1
    end
end

# _gw_add: Create a new git worktree and branch
#
# Usage: gw add <branch-name>
#
# Creates a new worktree in ../<current-repo>--<branch-name>
# and switches to it.

function _gw_add --description "Create a new git worktree and branch"
    if test -z "$argv[1]"
        echo "Usage: gw add <branch-name>" >&2
        return 1
    end

    set branch $argv[1]
    set base (basename "$PWD")
    set path "../$base--$branch"

    # Create the worktree with a new branch
    if not git worktree add -b "$branch" "$path"
        echo "gw: Failed to create worktree" >&2
        return 1
    end

    # Switch to the new worktree directory
    cd "$path"

    echo "Created worktree: $path (branch: $branch)"
end

# _gw_rm: Remove current git worktree and its branch
#
# Usage: gw rm
#
# Removes the current worktree and deletes the associated branch.
# Uses git rev-parse for robust worktree detection.

function _gw_rm --description "Remove current git worktree and branch"
    # Get the git common directory (main repo's .git path)
    set common_dir (git rev-parse --git-common-dir 2>/dev/null)

    # Check if we're in a git repository
    if test -z "$common_dir"
        echo "gw: Not in a git repository" >&2
        return 1
    end

    # Resolve the main repository's physical path
    set main_repo_path (realpath "$common_dir/..")
    set current_dir (realpath "$PWD")

    # Prevent deletion of the main repository
    if test "$current_dir" = "$main_repo_path"
        echo "gw: You're in the main repository. Cannot delete main repo!" >&2
        return 1
    end

    # Get the current branch name
    set branch_name (git rev-parse --abbrev-ref HEAD)

    # Get the worktree directory name
    set worktree_name (basename "$current_dir")

    # Ask for confirmation
    echo "This will delete:"
    echo "  Worktree: $worktree_name"
    echo "  Branch: $branch_name"
    read -l -P 'Confirm? [y/N] ' confirm

    if not string match -qi "$confirm" "y"
        echo "Cancelled"
        return 0
    end

    # Navigate to main repo first (required for worktree removal)
    cd "$main_repo_path" || begin
        echo "gw: Cannot navigate to main repository" >&2
        return 1
    end

    # Remove the worktree
    if not git worktree remove "$worktree_name" --force
        echo "gw: Failed to remove worktree" >&2
        return 1
    end

    # Delete the branch
    if not git branch -D "$branch_name"
        echo "gw: Warning: Failed to delete branch $branch_name" >&2
    end

    echo "Removed worktree and branch"
    echo "Current directory: $main_repo_path"
end

# _gw_list: List all git worktrees
#
# Usage: gw list
#
# Lists all worktrees associated with the current repository.

function _gw_list --description "List all git worktrees"
    set common_dir (git rev-parse --git-common-dir 2>/dev/null)

    if test -z "$common_dir"
        echo "gw: Not in a git repository" >&2
        return 1
    end

    # Get main repo path
    set main_repo_path (realpath "$common_dir/..")
    set current_dir (realpath "$PWD")

    # List worktrees
    git worktree list | while read --local line
        # Extract path from the worktree line
        set worktree_path (string split ' ' $line)[1]
        set worktree_dirname (basename "$worktree_path")

        # Check if this is the main repo
        if test "$worktree_path" = "$main_repo_path"
            set marker " (main)"
        else
            set marker ""
        end

        # Check if this is the current directory
        if test "$worktree_path" = "$current_dir"
            set marker "$marker *"
        end

        # Get branch name for this worktree
        set branch_name (cd "$worktree_path" && git rev-parse --abbrev-ref HEAD 2>/dev/null)

        echo "$worktree_dirname $marker  (branch: $branch_name)"
    end
end

# _gw_cd: Change to a worktree directory
#
# Usage: gw cd [worktree-name]
#
# Changes directory to a worktree.
# - Without arguments: goes to main repository
# - With worktree-name: goes to that worktree
# Tab completion is available for worktree names.

function _gw_cd --description "Change to a worktree directory"
    set common_dir (git rev-parse --git-common-dir 2>/dev/null)

    if test -z "$common_dir"
        echo "gw: Not in a git repository" >&2
        return 1
    end

    # Get main repo path
    set main_repo_path (realpath "$common_dir/..")

    # No argument: go to main repo
    if test -z "$argv[1]"
        cd "$main_repo_path"
        echo "Changed to main repo: $main_repo_path"
        return 0
    end

    # With argument: find the specific worktree
    set target_name $argv[1]

    # Try to find the worktree
    git worktree list | while read --local line
        set worktree_path (string split ' ' $line)[1]
        set worktree_dirname (basename "$worktree_path")

        if test "$worktree_dirname" = "$target_name"
            cd "$worktree_path"
            echo "Changed to: $worktree_path"
            return 0
        end
    end

    echo "gw: Worktree not found: $target_name" >&2
    return 1
end

# _gw_pull: Merge branch changes unstaged (run from main repo)
#
# Usage: gw pull <branch-name>
#
# Merges changes from the specified branch into the current working directory
# without staging or committing. This allows you to review and adjust changes
# before committing. Must be run from the main repository.

function _gw_pull --description "Merge branch changes unstaged"
    if test -z "$argv[1]"
        echo "Usage: gw pull <branch-name>" >&2
        return 1
    end

    set branch $argv[1]

    # Check if we're in a git repository
    set common_dir (git rev-parse --git-common-dir 2>/dev/null)
    if test -z "$common_dir"
        echo "gw: Not in a git repository" >&2
        return 1
    end

    # Check if we're in the main repo
    set main_repo_path (realpath "$common_dir/..")
    set current_dir (realpath "$PWD")

    if test "$current_dir" != "$main_repo_path"
        echo "gw: Must be run from main repository (use 'gw cd' to go to main)" >&2
        return 1
    end

    # Check if the branch exists
    if not git rev-parse --verify "$branch" >/dev/null 2>&1
        echo "gw: Branch '$branch' not found" >&2
        return 1
    end

    # Merge the branch without committing
    if not git merge "$branch" --no-commit --no-ff
        echo "gw: Merge failed" >&2
        return 1
    end

    # Unstage all changes, leaving them in working directory
    git restore --staged .

    # Abort the merge state to return to normal status
    git merge --abort

    echo "Merged changes from '$branch' (unstaged)"
    echo "Review and commit when ready"
end

