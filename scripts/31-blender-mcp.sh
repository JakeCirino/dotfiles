#!/usr/bin/env bash
# Set up MCP for Blender (github.com/ahujasid/mcp-for-blender) so Claude Code
# can model in a running Blender.
#
# Two parts, both machine state outside the repo:
#   1. The MCP server: not registered globally. Add it per repo at local scope
#      (stored in ~/.claude.json under that repo's path, nothing in its git);
#      the command is printed below. uvx fetches it on demand. Telemetry is off.
#   2. The Blender add-on: copied into ~/.config/blender/<ver>/scripts/addons/.
#      Enabling it is a one-time click in Blender (printed below).
#
# Idempotent: skips whichever part is already in place. To update both later:
#   uvx mcp-for-blender@latest update
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if ! command -v uvx >/dev/null 2>&1; then
  warn "uvx not installed; skipping Blender MCP (uv is in packages/pacman.txt)"
  exit 0
fi
UVX="$(command -v uvx)"

# --- 1. MCP server -------------------------------------------------------------
info "Blender MCP is per repo. To enable it, run this from the repo root:"
info "  claude mcp add --scope local blender -e DISABLE_TELEMETRY=true -- $UVX mcp-for-blender"

# --- 2. Blender add-on -----------------------------------------------------------
if ! command -v blender >/dev/null 2>&1; then
  warn "blender not installed; skipping add-on (blender is in packages/pacman.txt)"
  exit 0
fi

config="$HOME/.config/blender"
# Newest version folder, e.g. 5.3. The add-on installer targets the same one.
latest="$(find "$config" -mindepth 1 -maxdepth 1 -type d -regex '.*/[0-9]+\.[0-9]+' \
  -printf '%f\n' 2>/dev/null | sort -V | tail -n1)"

if [[ -z "$latest" ]]; then
  warn "no Blender config yet: open Blender once, then run ./install.sh 31"
  exit 0
fi

if [[ -f "$config/$latest/scripts/addons/blender_mcp.py" ]]; then
  ok "MCP for Blender add-on already installed (Blender $latest)"
  exit 0
fi

info "Installing MCP for Blender add-on into Blender $latest"
DISABLE_TELEMETRY=true "$UVX" mcp-for-blender install-addon
ok "add-on installed. In Blender: Edit > Preferences > Add-ons, enable"
ok "'MCP for Blender', then in the 3D viewport press N > MCP for Blender > Start MCP Server"
