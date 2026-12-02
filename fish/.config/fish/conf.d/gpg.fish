if status is-interactive
    set -gx GPG_TTY (tty)
    gpg-connect-agent updatestartuptty /bye >/dev/null

    if set -q WAYLAND_DISPLAY; or set -q DISPLAY
        set -gx PINENTRY_USER_DATA gui
    end
end
