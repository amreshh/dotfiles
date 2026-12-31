function tofu --description "OpenTofu with secrets from gopass via project marker files"
    # Find the nearest parent directory containing a marker file
    set -l dir (pwd)
    while test "$dir" != /
        if test -f "$dir/.state-passphrase"; or test -f "$dir/.age-key"
            break
        end
        set dir (path dirname $dir)
    end

    # State encryption passphrase: first line of the gopass entry
    if test -f "$dir/.state-passphrase"
        set -l entry (string trim < "$dir/.state-passphrase")[1]
        set -fx TF_VAR_state_passphrase (gopass show -o "$entry")[1]
        if test -z "$TF_VAR_state_passphrase"
            echo "tofu wrapper: could not read state passphrase from gopass entry '$entry'" >&2
            return 1
        end
    end

    # Flux age key: only the AGE-SECRET-KEY-* lines, comments dropped
    if test -f "$dir/.age-key"
        set -l entry (string trim < "$dir/.age-key")[1]
        set -l keys (gopass show -o "$entry" | string match 'AGE-SECRET-KEY-*')
        if test (count $keys) -eq 0
            echo "tofu wrapper: no AGE-SECRET-KEY found in gopass entry '$entry'" >&2
            return 1
        end
        set -fx TF_VAR_age_key (string join \n $keys)
    end

    command tofu $argv
end
