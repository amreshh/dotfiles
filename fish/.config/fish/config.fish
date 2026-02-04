if status is-interactive
    # Commands to run in interactive sessions can go here
end
set -g fish_greeting
set fzf_diff_highlighter delta --side-by-side --paging=never
set fzf_fd_opts --base-directory=$HOME --absolute-path --hidden
set fzf_preview_dir_cmd eza --all --color=always

starship init fish | source
