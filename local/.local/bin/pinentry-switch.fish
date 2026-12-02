#!/usr/bin/fish --no-config
if test "$PINENTRY_USER_DATA" = gui
    set -gx QT_QPA_PLATFORMTHEME qt6ct
    for p in pinentry-qt pinentry-gtk
        if command -q $p; and $p --version >/dev/null 2>&1
            exec $p $argv
        end
    end
end
exec /usr/bin/pinentry-curses $argv
