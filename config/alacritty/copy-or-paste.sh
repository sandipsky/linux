#!/bin/sh
# Right click in Alacritty the way a Windows terminal does it: with text
# highlighted it copies, with nothing highlighted it pastes.
#
# Alacritty cannot make that choice itself: a binding has no way to ask
# whether anything is selected. So alacritty.toml gives the right button three
# bindings that run in this order: Copy, ClearSelection, this script. Copy does
# nothing without a selection, which leaves the script one question: did
# Alacritty put something on the clipboard just now?
#
# It answers that from who owns the clipboard. Alacritty offers its copies as
# exactly the three types below (the list of smithay-clipboard, the library it
# copies with); wl-copy and other programs offer other sets. Every copy
# Alacritty makes is handed over to wl-copy here, so a clipboard that still
# belongs to Alacritty can only come from this very click.
#
# Pasting goes through Hyprland, which sends the Alacritty window its own
# paste shortcut, Ctrl+Shift+V. Nothing is sent when the focused window is not
# Alacritty.
#
# With the argument "copied" the script only hands a copy over and never
# pastes: alacritty.toml runs it that way after Ctrl+Shift+C.
#
# A program in the terminal that sets the clipboard through the terminal
# (OSC 52) leaves it owned by Alacritty as well. The next right click then
# counts as a copy and pastes nothing; the one after it pastes.

alacritty_types='text/plain;charset=utf-8
UTF8_STRING
text/plain'

if [ "$(wl-paste --list-types 2>/dev/null)" = "$alacritty_types" ]; then
    # --type keeps wl-copy from guessing a type from the text: a copied JSON
    # or script snippet would otherwise stop being offered as plain text.
    wl-paste --no-newline | wl-copy --type text/plain
elif [ "$1" != copied ]; then
    hyprctl eval '
        local w = hl.get_active_window()
        if w and w.class == "Alacritty" then
            hl.dispatch(hl.dsp.send_shortcut({
                mods = "CTRL SHIFT", key = "V", window = "address:" .. w.address,
            }))
        end' >/dev/null
fi
