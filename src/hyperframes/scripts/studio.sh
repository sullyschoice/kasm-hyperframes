#!/usr/bin/env bash
# Starts the HyperFrames preview server (or finds the running one) and opens Studio in Chrome.
. /opt/hyperframes/bin/project.sh
ensure_project
cd "$PROJECT_DIR" || exit 1

hyperframes preview --background --no-open
# Studio links carry a code that expires, so always ask for a fresh one
URL=$(hyperframes preview --status --json | jq -r '.result.studioUrl // empty')
exec google-chrome "${URL:-https://hyperframes.heygen.com/quickstart}"
