#!/usr/bin/env bash
# Claude Code in a terminal, in the project folder. Leaves a shell open when Claude exits.
. /opt/hyperframes/bin/project.sh
ensure_project
exec xfce4-terminal --title="Claude Code" --working-directory="$PROJECT_DIR" \
    -x bash -c 'claude; exec bash'
