function tofu --description "OpenTofu with state passphrase from project marker"
    set -l dir (pwd)
    set -l entry
    while test "$dir" != /
        if test -f "$dir/.state-passphrase"
            set entry (string trim < "$dir/.state-passphrase")[1]
            break
        end
        set dir (path dirname $dir)
    end

    if test -z "$entry"
        command tofu $argv
        return
    end

    set -l pp (pass show "$entry")[1]
    or begin
        echo "tofu wrapper: could not read pass entry '$entry' (from $dir/.state-passphrase)" >&2
        return 1
    end

    if test -z "$pp"
        echo "tofu wrapper: pass entry '$entry' is empty" >&2
        return 1
    end

    TF_VAR_state_passphrase=$pp command tofu $argv
end
