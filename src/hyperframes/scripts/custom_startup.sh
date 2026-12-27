#!/usr/bin/env bash
# Opens HyperFrames Studio in Chrome next to a terminal running Claude Code.
set -x
. /opt/hyperframes/bin/project.sh

/usr/bin/filter_ready
/usr/bin/desktop_ready

# Kasm's default profile is world-writable. The HyperFrames skills refuse to run npm from a home
# folder that other accounts can write to.
chmod go-w "$HOME"

# Turn on the preinstalled HyperFrames plugin. An existing choice (persistent profiles) is kept.
SETTINGS=$HOME/.claude/settings.json
mkdir -p "$HOME/.claude"
[ -s "$SETTINGS" ] || echo '{}' > "$SETTINGS"
if MERGED=$(jq '.enabledPlugins = ({"hyperframes@hyperframes": true} + (.enabledPlugins // {}))' "$SETTINGS"); then
    printf '%s\n' "$MERGED" > "$SETTINGS"
fi

# Claude Code normally registers the preinstalled plugin catalog during its first run, which leaves
# that first run without the skills. Registering it up front makes them available right away.
KNOWN=$HOME/.claude/plugins/known_marketplaces.json
mkdir -p "$HOME/.claude/plugins"
[ -s "$KNOWN" ] || echo '{}' > "$KNOWN"
if MERGED=$(jq -s '.[0] + .[1]' "$CLAUDE_CODE_PLUGIN_SEED_DIR/known_marketplaces.json" "$KNOWN"); then
    printf '%s\n' "$MERGED" > "$KNOWN"
fi

# Studio on the left, Claude Code on the right
tile() {
    local area x y w h left
    area=$(wmctrl -d | awk '$2 == "*" {print $8, $9}')
    IFS=', x' read -r x y w h <<< "$area"
    [ -n "$h" ] || return
    left=$((w * 3 / 5))
    place "$1" "$x" "$y" "$left" "$h"
    place "$2" $((x + left)) "$y" $((w - left)) "$h"
}
place() {
    local win=$1 frame l r t b
    [ -n "$win" ] || return
    wmctrl -i -r "$win" -b remove,maximized_vert,maximized_horz
    # Window sizes leave out the title bar and borders
    frame=$(xprop -id "$win" _NET_FRAME_EXTENTS | sed -n 's/.*= //p')
    IFS=', ' read -r l r t b <<< "${frame:-0, 0, 0, 0}"
    wmctrl -i -r "$win" -e "0,$2,$3,$(($4 - l - r)),$(($5 - t - b))"
}
find_window() { wmctrl -lx | awk -v class="$1" 'tolower($3) ~ class {print $1; exit}'; }

if [ -z "$DISABLE_CUSTOM_STARTUP" ]; then
    ensure_project
    /opt/hyperframes/bin/claude_terminal.sh &
    /opt/hyperframes/bin/studio.sh &

    # The browser resizes the desktop when the user connects, so keep the layout in step for the
    # first two minutes, then leave the windows alone.
    set +x
    LAST=""
    for _ in $(seq 120); do
        CHROME=$(find_window google-chrome)
        TERMINAL=$(find_window xfce4-terminal)
        NOW="$CHROME $TERMINAL $(xdpyinfo | awk '/dimensions:/ {print $2}')"
        if [ "$NOW" != "$LAST" ]; then
            sleep 1
            tile "$CHROME" "$TERMINAL"
            LAST=$NOW
        fi
        sleep 1
    done
fi

# Kasm starts this script again whenever it exits
exec sleep infinity
