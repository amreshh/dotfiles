if status is-interactive
    # Commands to run in interactive sessions can go here
end
set -g fish_greeting
set -g fzf_diff_highlighter delta --side-by-side --paging=never
set -gx fzf_fd_opts --base-directory=$HOME --absolute-path

starship init fish | source
