# worktree plugin initialization
#
# This plugin provides gw function for git worktree management.
#
# Functions are autoloaded by Fish when first called (Fish convention).
# No manual sourcing needed - just ensure this plugin is in your fish path.
#
# For omf users: omf install worktree
# For fisher users: fisher install <username>/worktree
#
# Usage:
#   gw add <branch>    Create a new worktree and branch
#   gw rm              Remove current worktree and branch
#   gw ls              List all worktrees
#   gw cd [worktree]   Change to worktree (no args = main repo)
#   gw help            Show help message
