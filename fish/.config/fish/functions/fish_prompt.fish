# Pure-fish port of starship.toml.
# Install as ~/.config/fish/functions/fish_prompt.fish and remove `starship init fish | source`.
# External commands: git and awk, and only inside git repos. Kubeconfig and azureProfile.json are
# parsed in fish and cached until the files change.

# Transient prompt: before a command runs, fish redraws the prompt with --final-rendering,
# which collapses the info line so scrollback only shows "❯ command".
set -g fish_transient_prompt 1

# [cmd_duration]: only show commands that took at least this long (milliseconds)
set -g __prompt_duration_min 2000

# ---------------------------------------------------------------- icons
# Every glyph used by the prompt, in one place. Values are Nerd Font code points
# (\uXXXX or \UXXXXXXXX); swap in any other code point or paste a glyph directly.

# prompt character
set -g __prompt_icon_char '❯'

# [directory]
set -g __prompt_icon_readonly \uea75 # 
# [directory.substitutions]: <path prefix> <icon>, checked in order, first match wins
set -g __prompt_dir_subs
set -a __prompt_dir_subs '~/.config' \uf013 # 
set -a __prompt_dir_subs '~/.dotfiles' \ueb51 # 
set -a __prompt_dir_subs '~/Projects' \uea84 # 
set -a __prompt_dir_subs '~/Downloads' \uf409 # 
set -a __prompt_dir_subs '~/Pictures' \uf03e # 
set -a __prompt_dir_subs '~/Music' \uec1b # 
set -a __prompt_dir_subs '~' \uf46d # 

# [git_branch] + [git_status]
set -g __prompt_icon_branch \uf418 # 
set -g __prompt_icon_conflicted \uf024 # 
set -g __prompt_icon_stashed \uf01c # 
set -g __prompt_icon_deleted \uea81 # 
set -g __prompt_icon_renamed \U000f0455 # 󰑕
set -g __prompt_icon_modified \uf044 # 
set -g __prompt_icon_staged \uf00c # 
set -g __prompt_icon_untracked \uf128 # 
set -g __prompt_icon_diverged \U000f0e79 # 󰹹
set -g __prompt_icon_ahead \ueaa1 # 
set -g __prompt_icon_behind \uea9a # 

# [custom.terraform_*]
set -g __prompt_icon_terraform \ue8bd # 

# [kubernetes]: default symbol, and the one used for dev/prd contexts
set -g __prompt_icon_kube '☸ '
set -g __prompt_icon_kube_env \U000f10fe # 󱃾

# [azure]
set -g __prompt_icon_azure \U000f0805 # 󰠅

# Segments are cached between repaints (window resize, `commandline -f repaint`) and rebuilt
# for every new prompt or directory change. This handler only exists once this file has been
# autoloaded, so the very first prompt builds the segments because the cache is still empty.
function __prompt_invalidate --on-event fish_prompt --on-variable PWD
    set -e __prompt_left
end

function fish_prompt
    set -l last_status $status

    # $character, also used for the collapsed (transient) prompt
    set -l char (set_color -o green)$__prompt_icon_char(set_color normal)' '
    test $last_status -ne 0; and set char (set_color -o red)$__prompt_icon_char(set_color normal)' '

    # Transient rendering: keep the blank separator line this prompt had, drop the info line
    if contains -- --final-rendering $argv
        test -n "$__prompt_nl"; and echo
        printf '%s' $char
        return
    end

    if not set -q __prompt_left
        set -g __prompt_left "$(__prompt_username)$(__prompt_directory)$(__prompt_git)$(__prompt_duration)"
        set -g __prompt_right "$(__prompt_terraform)$(__prompt_kubernetes)$(__prompt_azure)"
    end

    # starship add_newline = true (skipped for the very first prompt)
    set -g __prompt_nl
    if set -q __prompt_drawn
        echo
        set __prompt_nl 1
    end
    set -g __prompt_drawn 1

    # $fill: pad so the right segments sit at the right edge. When they don't fit, drop them:
    # otherwise fish truncates the line from the left and the directory disappears first.
    set -l pad (math $COLUMNS - 1 - (string length --visible -- "$__prompt_left$__prompt_right"))
    if test $pad -ge 1
        printf '%s%s%s\n' "$__prompt_left" "$(string repeat -n $pad ' ')" "$__prompt_right"
    else
        printf '%s\n' "$__prompt_left"
    end

    printf '%s' $char
end

# [username] show_always = false: only shown for root, over ssh, or as a switched user
function __prompt_username
    if fish_is_root_user
        set_color -o red
    else if set -q SSH_CONNECTION; or set -q SSH_TTY; or begin
            set -q LOGNAME; and test "$USER" != "$LOGNAME"
        end
        set_color -o white
    else
        return
    end
    printf '%s' $USER
    set_color normal
    printf ' '
end

# [directory]: icon substitution, then keep the last 3 folders with … for the rest
function __prompt_directory
    # home -> ~
    set -l dir (string replace -r -- '^'(string escape --style=regex -- $HOME)'(?=/|$)' '~' $PWD)

    # [directory.substitutions]: the first prefix that matches becomes an icon
    set -l icon
    set -l subs $__prompt_dir_subs
    while set -q subs[2]
        if test "$dir" = "$subs[1]"; or string match -q -- "$subs[1]/*" $dir
            set dir (string sub -s (math (string length -- $subs[1]) + 2) -- $dir)
            set icon $subs[2]
            test -n "$dir"; and set icon "$icon "
            break
        end
        set -e subs[1..2]
    end

    # truncation_length = 3: the icon doesn't count and always stays; … marks cut folders
    set -l parts (string split -n -- / $dir)
    if test (count $parts) -gt 3
        set dir "…/"(string join -- / $parts[-3..-1])
    end

    set_color -o cyan
    printf '%s%s' $icon $dir
    if not test -w $PWD
        set_color red
        printf ' %s' $__prompt_icon_readonly
    end
    set_color normal
    printf ' '
end

# [git_branch] + [git_status]: one `git status` call, counted by awk in a single pass
function __prompt_git
    # Outside a repo, skip git (and awk) entirely: look for .git (a folder, or a file in worktrees
    # and submodules) along the real path, like git does. GIT_DIR/GIT_WORK_TREE bypass the check.
    if not set -q GIT_DIR; and not set -q GIT_WORK_TREE
        set -l d (path resolve -- $PWD)
        while not test -e $d/.git
            test "$d" = /; and return
            set d (path dirname -- $d)
        end
    end

    # status.renames=true: like starship, detect renames but never copies, whatever the git config says.
    # awk prints one value per line: branch, remote branch, ahead, behind, stashed,
    # conflicted, deleted, renamed, modified, staged, untracked.
    set -l info (command git -c status.renames=true --no-optional-locks status --porcelain=v2 --branch --show-stash 2>/dev/null | command awk '
        /^# branch\.oid / { oid = substr($3, 1, 7) }
        /^# branch\.head / { head = substr($0, 15) }
        /^# branch\.upstream / { up = substr($0, 19); sub(/^[^\/]+\//, "", up) }
        /^# branch\.ab / { ahead = substr($3, 2); behind = substr($4, 2) }
        /^# stash / { stashed = $3 }
        /^u / { conflicted++ }
        /^\? / { untracked++ }
        /^[12] / {
            # starship rules: staged = index M/A/T, modified = worktree M/A, renamed = every "2" entry
            x = substr($2, 1, 1); y = substr($2, 2, 1)
            if ($1 == "2") renamed++
            if (x == "D" || y == "D") deleted++
            if (y == "M" || y == "A") modified++
            if (x == "M" || x == "A" || x == "T") staged++
        }
        END {
            if (head == "") exit 1
            if (head == "(detached)") head = "(" oid ")"
            printf "%s\n%s\n%d\n%d\n%d\n%d\n%d\n%d\n%d\n%d\n%d\n", head, up, ahead, behind, stashed, conflicted, deleted, renamed, modified, staged, untracked
        }')
    or return

    set -l branch $info[1]
    set -l remote_branch $info[2]
    set -l ahead $info[3]
    set -l behind $info[4]
    set -l stashed $info[5]
    set -l conflicted $info[6]
    set -l deleted $info[7]
    set -l renamed $info[8]
    set -l modified $info[9]
    set -l staged $info[10]
    set -l untracked $info[11]

    # git_branch default format: "on [$symbol$branch(:$remote_branch)]($style) "
    printf 'on '
    set_color 6da3ff
    printf '%s %s' $__prompt_icon_branch $branch
    if test -n "$remote_branch"; and test "$remote_branch" != "$branch"
        printf ':%s' $remote_branch
    end
    set_color normal
    printf ' '

    # git_status default format: "([\[$all_status$ahead_behind\]]($style) )"
    set -l st
    test $conflicted -gt 0; and set -a st $__prompt_icon_conflicted"  $conflicted "
    test $stashed -gt 0; and set -a st $__prompt_icon_stashed" $stashed "
    test $deleted -gt 0; and set -a st $__prompt_icon_deleted" $deleted "
    test $renamed -gt 0; and set -a st $__prompt_icon_renamed" $renamed "
    test $modified -gt 0; and set -a st $__prompt_icon_modified" $modified "
    test $staged -gt 0; and set -a st $__prompt_icon_staged" $staged "
    test $untracked -gt 0; and set -a st $__prompt_icon_untracked" $untracked "
    if test $ahead -gt 0; and test $behind -gt 0
        set -a st $__prompt_icon_diverged" $ahead $behind "
    else if test $ahead -gt 0
        set -a st $__prompt_icon_ahead" $ahead "
    else if test $behind -gt 0
        set -a st $__prompt_icon_behind" $behind "
    end

    if set -q st[1]
        set_color 929c9f
        printf '[%s]' (string join '' -- $st)
        set_color normal
        printf ' '
    end
end

# [cmd_duration]: "took 1m3s" when the last command ran longer than the threshold
function __prompt_duration
    test -n "$CMD_DURATION"; and test $CMD_DURATION -ge $__prompt_duration_min; or return

    set -l s (math -s0 $CMD_DURATION / 1000)
    set -l text
    if test $s -ge 3600
        set text (math -s0 $s / 3600)h(math -s0 $s % 3600 / 60)m(math $s % 60)s
    else if test $s -ge 60
        set text (math -s0 $s / 60)m(math $s % 60)s
    else
        set text (math -s1 $CMD_DURATION / 1000)s
    end

    printf 'took '
    set_color -o yellow
    printf '%s' $text
    set_color normal
    printf ' '
end

# [custom.terraform_default], [custom.terraform_dev], [custom.terraform_prd]
function __prompt_terraform
    test -d .terraform; or return

    set -l ws $TF_WORKSPACE
    if test -z "$ws"; and test -r .terraform/environment
        read ws <.terraform/environment
    end
    test -n "$ws"; or set ws default
    # .terraform/environment can come from an untrusted checkout: never print escape sequences
    string match -rq -- '^[\w.-]+$' $ws; or set ws '?'

    switch $ws
        case dev
            set_color green
        case prd
            set_color red
        case '*'
            set_color 8787ff
    end
    printf '%s %s ' $__prompt_icon_terraform $ws
    set_color normal
end

# [kubernetes]: cached until $KUBECONFIG or the modification time of a kubeconfig file changes
function __prompt_kubernetes
    set -l files ~/.kube/config
    test -n "$KUBECONFIG"; and set files (string split -n : -- $KUBECONFIG)

    set -l key "$files $(path mtime -- $files)"
    if test "$key" != "$__prompt_kube_key"
        set -g __prompt_kube_key $key
        set -g __prompt_kube_seg "$(__prompt_kube_render $files)"
    end
    printf '%s' $__prompt_kube_seg
end

function __prompt_kube_render
    # current-context: first kubeconfig file that sets it wins
    set -l ctx
    for f in $argv
        test -r $f; or continue
        set ctx (string match -rg -- '^current-context:\s*["\']?([^"\'\s]+)' <$f)[1]
        test -n "$ctx"; and break
    end
    test -n "$ctx"; or return

    # namespace: from the first file that defines the context, like kubectl merges them
    set -l ns
    for f in $argv
        test -r $f; or continue
        set ns (__prompt_kube_namespace $ctx <$f); and break
    end

    # contexts = [...] (unmatched contexts get starship's defaults)
    set -l sym $__prompt_icon_kube
    set -l style -o cyan
    set -l name $ctx
    switch $ctx
        case '*dev*'
            set sym $__prompt_icon_kube_env
            set style green
            set name dev
        case '*prd*'
            set sym $__prompt_icon_kube_env
            set style red
            set name prd
    end

    # format = "[$symbol $namespace:$context ]($style)"
    set_color $style
    printf '%s %s:%s ' $sym "$ns" $name
    set_color normal
end

# Reads a kubeconfig on stdin. If it defines context $argv[1], prints that context's
# namespace (empty if it has none) and returns 0; otherwise returns 1.
function __prompt_kube_namespace --argument-names ctx
    set -l in_list 0
    set -l item_col -1
    set -l name
    set -l ns
    while read -l line
        # cheap skip of everything before the top-level `contexts:` key
        if test $in_list = 0
            string match -rq -- '^contexts:\s*$' $line; and set in_list 1
            continue
        end

        set -l body (string trim -l -- $line)
        test -z "$body"; and continue
        string match -q -- '#*' $body; and continue
        set -l col (math (string length -- $line) - (string length -- $body))
        # a new top-level key ends the contexts list
        test $col -eq 0; and not string match -q -- '-*' $body; and break

        if string match -q -- '- *' $body
            test $item_col -lt 0; and set item_col $col
            if test $col -eq $item_col
                test "$name" = "$ctx"; and break
                set name
                set ns
            end
            set body (string trim -l -- (string sub -s 2 -- $body))
            set col (math $col + 2)
        end

        set -l kv (string match -rg -- '^([\w-]+):\s*["\']?([^"\'\s]*)' $body)
        switch "$kv[1]"
            case name
                # only the list item's own name, not names nested deeper (e.g. extensions)
                test $col -eq (math $item_col + 2); and set name "$kv[2]"
            case namespace
                set ns "$kv[2]"
        end
    end
    test "$name" = "$ctx"; or return 1
    echo $ns
end

# [azure] + [azure.subscription_aliases]: cached until azureProfile.json changes
function __prompt_azure
    set -l file ~/.azure/azureProfile.json
    test -n "$AZURE_CONFIG_DIR"; and set file $AZURE_CONFIG_DIR/azureProfile.json

    set -l key "$file $(path mtime -- $file)"
    if test "$key" != "$__prompt_azure_key"
        set -g __prompt_azure_key $key
        set -g __prompt_azure_seg "$(__prompt_azure_render $file)"
    end
    printf '%s' $__prompt_azure_seg
end

function __prompt_azure_render --argument-names file
    test -r $file; or return

    # drop nested objects so each subscription is a flat {...}, then take the default one
    set -l json (string join '' <$file \
        | string replace -ra -- '"user":\s*\{[^{}]*\}|"managedByTenants":\s*\[[^\]]*\]' '')
    set -l sub (string match -r -- '\{[^{}]*"isDefault":\s*true[^{}]*\}' $json)[1]
    set -l name (string match -rg -- '"name":\s*"([^"]*)"' $sub)[1]
    test -n "$name"; or return

    switch $name
        case root
            set_color red
            printf '%s root' $__prompt_icon_azure
        case github
            set_color blue
            printf '%s github' $__prompt_icon_azure
        case '*'
            set_color -o blue
            printf '%s' $name
    end
    set_color normal
end
