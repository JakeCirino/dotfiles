#!/usr/bin/env bash
# Install the Claude Code plugins enabled in home/.claude/settings.json.
#
# settings.json only switches plugins on; the plugin itself is machine state
# under ~/.claude/plugins/. This step installs anything enabled there but not
# yet installed. Idempotent: skips plugins and marketplaces already present.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

if ! command -v claude >/dev/null 2>&1; then
  warn "claude not installed; skipping plugins (it's in packages/aur.txt)"
  exit 0
fi
require_cmd jq

SETTINGS="$REPO_ROOT/home/.claude/settings.json"
PLUGINS_DIR="$HOME/.claude/plugins"
INSTALLED="$PLUGINS_DIR/installed_plugins.json"
MARKETPLACES="$PLUGINS_DIR/known_marketplaces.json"

# Marketplaces the enabled plugins come from, by name -> GitHub source.
declare -A MARKETPLACE_SOURCES=(
  [claude-plugins-official]="anthropics/claude-plugins-official"
)

has_marketplace() {
  [[ -f "$MARKETPLACES" ]] && jq -e --arg m "$1" 'has($m)' "$MARKETPLACES" >/dev/null
}

is_installed() {
  [[ -f "$INSTALLED" ]] && jq -e --arg p "$1" '.plugins | has($p)' "$INSTALLED" >/dev/null
}

mapfile -t plugins < <(jq -r '.enabledPlugins // {} | to_entries[] | select(.value == true) | .key' "$SETTINGS")

if (( ${#plugins[@]} == 0 )); then
  ok "no plugins enabled in settings.json"
  exit 0
fi

failed=0
for plugin in "${plugins[@]}"; do
  marketplace="${plugin#*@}"

  if ! has_marketplace "$marketplace"; then
    source="${MARKETPLACE_SOURCES[$marketplace]:-}"
    if [[ -z "$source" ]]; then
      warn "$plugin: unknown marketplace '$marketplace'; add it to MARKETPLACE_SOURCES"
      failed=1
      continue
    fi
    info "Adding marketplace $marketplace ($source)"
    claude plugin marketplace add "$source" || { warn "could not add $marketplace"; failed=1; continue; }
  fi

  if is_installed "$plugin"; then
    ok "$plugin already installed"
    continue
  fi

  info "Installing $plugin"
  claude plugin install "$plugin" --scope user || { warn "could not install $plugin"; failed=1; }
done

if (( failed )); then
  warn "some plugins were not installed; see above"
else
  ok "claude plugins in place"
fi
