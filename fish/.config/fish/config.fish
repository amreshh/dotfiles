if status is-interactive
    if type -q mise
        mise activate fish | source
    end
else
    fish_add_path -g ~/.local/share/mise/shims
end

set -g fish_greeting
set fzf_diff_highlighter delta --side-by-side --paging=never
set fzf_fd_opts --base-directory=$HOME --absolute-path --hidden
set fzf_preview_dir_cmd eza --all --color=always
