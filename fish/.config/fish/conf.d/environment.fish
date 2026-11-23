set -gx PATH ~/.local/bin ~/.cargo/bin $PATH
set -gx EDITOR nvim
set -gx BAT_THEME tokyonight_storm
set -gx GPG_TTY (tty)
set -gx GOPATH ~/.go
set -gx GOCACHE $GOPATH/build
set -gx GOMODCACHE $GOPATH/mod

# removed this because android emulator defaults to :0
#set -gx DISPLAY :1
