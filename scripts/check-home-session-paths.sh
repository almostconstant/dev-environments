#!/usr/bin/env bash
set -euo pipefail

# Source a generated hm-session-vars.sh without inherited XDG or agent variables.
env -i HOME="$HOME" PATH="$PATH" bash --noprofile --norc -e -c '
  . "$1"
  test "$PI_CODING_AGENT_DIR" = "$XDG_STATE_HOME/pi/agent"
  test "$CODEX_HOME" = "$XDG_STATE_HOME/codex"
  test "$CLAUDE_CONFIG_DIR" = "$XDG_STATE_HOME/claude"
  test "$GH_CONFIG_DIR" = "$XDG_STATE_HOME/gh"
  if [ -n "${COPILOT_HOME:-}" ]; then
    test "$COPILOT_HOME" = "$XDG_STATE_HOME/copilot"
    test "$COPILOT_CACHE_HOME" = "$XDG_CACHE_HOME/copilot"
  fi
' bash "${1:?Usage: check-home-session-paths.sh /path/to/hm-session-vars.sh}"
