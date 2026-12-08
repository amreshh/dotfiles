set -gx PATH ~/.local/bin ~/.cargo/bin $PATH
set -gx EDITOR nvim
set -gx BAT_THEME tokyonight_storm
set -gx GPG_TTY (tty)
set -gx GOPATH ~/.go
set -gx GOCACHE $GOPATH/build
set -gx GOMODCACHE $GOPATH/mod

set -gx SSH_AUTH_SOCK $XDG_RUNTIME_DIR/ssh-agent.socket

set -gx GOPASS_CONFIG_COUNT 3
set -gx GOPASS_CONFIG_KEY_0 age.agent-enabled
set -gx GOPASS_CONFIG_VALUE_0 true
set -gx GOPASS_CONFIG_KEY_1 age.agent-timeout
set -gx GOPASS_CONFIG_VALUE_1 1800
set -gx GOPASS_CONFIG_KEY_2 show.password
set -gx GOPASS_CONFIG_VALUE_2 false

# removed this because android emulator defaults to :0
#set -gx DISPLAY :1
