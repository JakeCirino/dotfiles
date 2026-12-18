# Dotfiles workspace

Workspace steering for this repo, shared by Kiro (`.kiro/steering/dotfiles.md`)
and Claude Code (imported from `CLAUDE.md` at the repo root).

This repo is the source of truth for this machine's setup. GNU Stow symlinks
it into place (`scripts/10-symlinks.sh`):

- `home/` maps to `~`. For example, `home/.gitconfig` becomes `~/.gitconfig`.
- `config/` maps to `~/.config`. For example, `config/nushell/` becomes
  `~/.config/nushell/`.
- `packages/*.txt` lists the packages to install (pacman, AUR, flatpak).

## Reading the live system is fine

To answer a question or plan a change, you can inspect the machine as it is:
files under `~` and `~/.config`, `readlink` to see what a path points to,
installed packages (`pacman -Q`, `flatpak list`), tool versions, and the
running environment. Use this to check what is actually in effect, to compare
it with the repo, or to find config that the repo doesn't track yet.

## Propose first, implement only on a go-ahead

Before changing anything in this repo, describe the change or plan to the user
and wait for an explicit go-ahead. This covers config, keybindings, scripts,
package lists and steering files. Name the files and the exact values you
would set, such as which keys you would bind to what. If there is more than
one reasonable option, offer the options and let the user pick. Do not choose
one yourself and build it. Reading and inspecting are fine without asking. A
go-ahead covers only the change it was given for, not the next one.

## Make every change in this repo

When you're asked to change or add something, edit the files in this repo.
Do not change the global setup directly:

- Do not edit files under `~` or `~/.config`, even where they are symlinks into
  this repo. Open the file by its repo path instead (`home/...` or
  `config/...`).
- Do not run commands that write global config, such as `git config --global`,
  a tool's own `config set` command, or settings UIs. Edit the tracked file
  that holds that setting instead.
- New config goes at its mirrored path under `home/` or `config/`. Then tell
  the user to run `./install.sh 10` to restow it. If the live file already
  exists and is not a symlink, stow will refuse to overwrite it. Bring its
  contents into the repo first and point out the conflict to the user.
- New packages go in the right `packages/*.txt` list. Installing them on the
  machine is up to the user.
- This includes the global steering for Kiro and Claude Code.
  `~/.claude/CLAUDE.md` and `~/.kiro/steering/` link to
  `home/.claude/CLAUDE.md` and `home/.kiro/steering/`, so edit those copies.
- Keep secrets and machine-local values out of the repo. Follow `.gitignore`
  (for example `*.local`, `*.secret`, `.env`, and the generated Nushell
  identity file). If a change needs one, say so and leave it to the user.

If something can't be done from the repo, such as a one-off system command or
a file that stow can't manage, explain why and ask before touching the live
system.
