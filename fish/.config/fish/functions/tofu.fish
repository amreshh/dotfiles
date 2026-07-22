function tofu --description "OpenTofu with state passphrase from project marker"
    set -l dir (pwd)
    set -l entry
    while test "$dir" != /
        if test -f "$dir/.state-passphrase"
            set entry (string trim < "$dir/.state-passphrase")
            break
        end
        set dir (path dirname $dir)
    end
    if test -n "$entry"
        set -l pp (pass show "$entry" 2>/dev/null)
        if test -z "$pp"
            echo "tofu wrapper: pass entry '$entry' not found (from $dir/.state-passphrase)" >&2
            return 1
        end
        TF_VAR_state_passphrase=$pp command tofu $argv
    else
        command tofu $argv
    end
end
