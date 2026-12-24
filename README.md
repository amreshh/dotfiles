```fish
mise -E desktop bootstrap \
        --from 'git@github.com:amreshh/dotfiles.git?ref=mise' \
        --from-dir ~/.dotfiles \
        --config-dir mise/.config/mise \
        --save-env --dry-run
```
