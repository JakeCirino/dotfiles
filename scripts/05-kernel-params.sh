#!/usr/bin/env bash
# Keep the parameters in system/kernel-params.txt on /etc/kernel/cmdline, then
# regenerate the boot entries (systemd-boot + dracut via reinstall-kernels).
#
# Idempotent: the params this step added are recorded in $STATE, so removing
# one from the list and re-running takes it off the command line again. Params
# not managed here are left untouched. Needs sudo; takes effect on next boot.
source "$(dirname "${BASH_SOURCE[0]}")/lib.sh"
require_cmd reinstall-kernels

CMDLINE=/etc/kernel/cmdline
STATE=/etc/kernel/cmdline.dotfiles-managed

mapfile -t want < <(read_list "$REPO_ROOT/system/kernel-params.txt")
mapfile -t prev < <(cat "$STATE" 2>/dev/null || true)
read -ra current < "$CMDLINE" || true  # file may lack a trailing newline

# Drop params we added before but no longer want, keep everything else.
new=()
for p in "${current[@]}"; do
  [[ " ${prev[*]} " == *" $p "* && " ${want[*]} " != *" $p "* ]] && continue
  new+=("$p")
done
for p in "${want[@]}"; do
  [[ " ${new[*]} " == *" $p "* ]] || new+=("$p")
done

if [[ "${new[*]}" == "${current[*]}" ]]; then
  ok "kernel cmdline already up to date"
  exit 0
fi

info "Setting $CMDLINE: ${new[*]}"
sudo cp -n "$CMDLINE" "$CMDLINE.pre-dotfiles"
printf '%s\n' "${new[*]}" | sudo tee "$CMDLINE" >/dev/null
printf '%s\n' "${want[@]}" | sudo tee "$STATE" >/dev/null

info "Regenerating boot entries and initramfs"
sudo reinstall-kernels
ok "kernel cmdline updated; reboot to apply"
