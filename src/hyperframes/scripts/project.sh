#!/usr/bin/env bash
# Sourced by the launchers: picks the project folder and creates it when it's missing.
PROJECT_DIR=${HYPERFRAMES_PROJECT_DIR:-$HOME/HyperFrames/my-video}

ensure_project() {
    [ -f "$PROJECT_DIR/index.html" ] && return 0
    mkdir -p "$(dirname "$PROJECT_DIR")"
    (cd "$(dirname "$PROJECT_DIR")" && \
        hyperframes init "$(basename "$PROJECT_DIR")" --non-interactive --skip-skills)
}
