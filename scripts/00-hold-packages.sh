#!/usr/bin/env bash
# Hold packages listed in packages/pinned.txt by writing them to the IgnorePkg
# line in /etc/pacman.conf. Runs before 00-packages.sh (which does -Syu).
#
# Idempotent: the managed IgnorePkg line is replaced each run, so removing a
# package from pinned.txt and re-running unpins it. Needs sudo.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"

CONF=/etc/pacman.conf
MARK="# Managed by dotfiles (pinned.txt), edit there"

mapfile -t pins < <(read_list "$REPO_ROOT/packages/pinned.txt")
line="IgnorePkg = ${pins[*]}"

if grep -A1 -xF "$MARK" "$CONF" | tail -1 | grep -qxF "$line"; then
  ok "pacman holds already up to date: ${pins[*]:-none}"
  exit 0
fi

info "Setting held packages in $CONF: ${pins[*]:-none}"
sudo cp -n "$CONF" "$CONF.pre-dotfiles"

# Remove our marker and any active (uncommented) IgnorePkg line, then insert
# ours right after [options] so it lands in the correct section. pacman does
# not support inline comments, so the marker goes on its own line.
sudo sed -i \
  -e "/^$MARK\$/d" \
  -e '/^[[:space:]]*IgnorePkg[[:space:]]*=/d' \
  -e "/^\[options\]/a $MARK\\n$line" \
  "$CONF"

grep -A1 -xF "$MARK" "$CONF"
ok "held: ${pins[*]:-none}"
