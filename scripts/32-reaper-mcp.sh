#!/usr/bin/env bash
# Set up MCP for REAPER (github.com/TwelveTake-Studios/reaper-mcp) so Claude Code
# can make sound effects and music in a running REAPER.
#
# Two parts, both machine state outside the repo:
#   1. The MCP server: not registered globally. Add it only in the repos that
#      need it, at local scope (stored in ~/.claude.json under that repo's path,
#      nothing in its git); the command is printed below, never run from here.
#   2. The bridge: a Lua script in ~/.config/REAPER/Scripts/ that starts with
#      REAPER. It gives Claude nothing in a repo without the server.
#
# The version is pinned, as its code was reviewed at that version. To upgrade:
# review the changes, change VERSION and CUTOFF together, run ./install.sh 32,
# then register the server again in each repo that has it.
#
# Idempotent: the bridge installer runs every time, so that a new version
# replaces the old bridge, and leaves files alone that are already the same.
# Why each setting is there: .kiro/specs/reaper-mcp/design.md
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

VERSION="1.17.1"
CUTOFF="2026-12-26T00:00:00Z" # also freezes the server's own dependencies

if ! command -v uvx >/dev/null 2>&1; then
  warn "uvx not installed; skipping REAPER MCP (uv is in packages/pacman.txt)"
  exit 0
fi
RUN=("$(command -v uvx)" --exclude-newer "$CUTOFF" "twelvetake-reaper-mcp@$VERSION")

# --- 1. MCP server -------------------------------------------------------------
info "REAPER MCP is per repo. To enable it, run this from the root of a repo that needs it:"
cat <<CMD
  claude mcp add --scope local reaper \\
    -e REAPER_MCP_ALLOWED_PATHS="\$PWD/audio_src" \\
    -e REAPER_MCP_ALLOW_UNSAVED=0 \\
    -e REAPER_MCP_DISABLED_TOOLS=run_action,run_action_by_name,add_reverse_reverb,get_track_fx_chunk \\
    -e REAPER_FILE_TIMEOUT=20 \\
    -- ${RUN[*]}
CMD
info "audio_src is the only folder it can use. Change it if the repo's audio sources are elsewhere"
info "To disable it there again: claude mcp remove --scope local reaper"

# --- 2. REAPER bridge ------------------------------------------------------------
if ! command -v reaper >/dev/null 2>&1; then
  warn "reaper not installed; skipping bridge (reaper is in packages/pacman.txt)"
  exit 0
fi

if [[ ! -d "$HOME/.config/REAPER" ]]; then
  warn "no REAPER config yet: open REAPER once, then run ./install.sh 32"
  exit 0
fi

info "Installing REAPER bridge $VERSION"
"${RUN[@]}" --install-bridge --autostart
ok "bridge installed. Restart REAPER if it is open; the bridge starts with it"
