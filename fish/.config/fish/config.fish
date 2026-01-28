if status is-interactive
    # Commands to run in interactive sessions can go here
end
set -g fish_greeting
set -g fzf_diff_highlighter delta --side-by-side --paging=never

starship init fish | source
