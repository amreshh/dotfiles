if status is-interactive
    if type -q mise
        mise activate fish | source
    end

    set -g fish_greeting
    set -g fzf_diff_highlighter delta --side-by-side --paging=never
    set -g fzf_fd_opts --base-directory=$HOME --absolute-path --hidden
    set -g fzf_preview_dir_cmd eza --all --color=always
else
    fish_add_path -g ~/.local/share/mise/shims
end
