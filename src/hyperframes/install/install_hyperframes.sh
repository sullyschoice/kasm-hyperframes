#!/usr/bin/env bash
# Installs Claude Code, the HyperFrames plugin (skills) and the matching HyperFrames CLI.
set -ex

SEED=/opt/claude-seed
MARKETPLACE=$SEED/marketplaces/hyperframes
BUILD_HOME=$(mktemp -d)
export HOME=$BUILD_HOME

# Global npm packages live in a folder the session user owns, so "claude update" and
# "npm install -g" work without root. This has to be the global npmrc and not an environment
# variable: the HyperFrames skills drop npm_config_* before they call npx.
mkdir -p /opt/npm-global /usr/etc
echo "prefix=/opt/npm-global" > /usr/etc/npmrc
export PATH=/opt/npm-global/bin:$PATH

npm install -g @anthropic-ai/claude-code@latest
claude --version

# Claude Code loads plugins from a seed folder in place, so nothing is cloned in a session
export CLAUDE_CODE_PLUGIN_CACHE_DIR=$SEED
claude plugin marketplace add heygen-com/hyperframes
claude plugin install hyperframes@hyperframes
unset CLAUDE_CODE_PLUGIN_CACHE_DIR

# The clone is the whole HyperFrames repo (~400 MB); the plugin needs the catalog and skills only
find "$MARKETPLACE" -mindepth 1 -maxdepth 1 ! -name .claude-plugin ! -name skills -exec rm -rf {} +

# The skills run "npx hyperframes@<plugin version>". npx uses the global copy when that exact
# version is installed, so take the version from the plugin.
HF_VERSION=$(jq -er '.plugins["hyperframes@hyperframes"][0].version' $SEED/installed_plugins.json)
npm install -g "hyperframes@$HF_VERSION"

# chrome-headless-shell build pinned by this HyperFrames release, used for rendering
export HYPERFRAMES_NO_TELEMETRY=1
export HYPERFRAMES_CACHE_DIR=/opt/hyperframes/cache
hyperframes browser ensure
SHELL_BIN=$(find /opt/hyperframes/cache -type f -name chrome-headless-shell | head -1)
[ -x "$SHELL_BIN" ]
ln -s "$SHELL_BIN" /opt/hyperframes/chrome-headless-shell

chown -R 1000:1000 /opt/npm-global
chmod -R a+rX /opt/hyperframes $SEED
rm -rf "$BUILD_HOME" /tmp/hyperframes* /tmp/claude*
