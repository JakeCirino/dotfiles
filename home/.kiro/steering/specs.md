---
inclusion: always
---

# Specs

Global steering shared by Kiro (`~/.kiro/steering/specs.md`) and Claude Code
(imported from `~/.claude/CLAUDE.md`).

## Where specs live

- Store every spec sheet (requirements, design, task plans, implementation
  plans) inside the current workspace, under `.kiro/specs/<feature-name>/` at
  the workspace root (the git root if there is one).
- Use kebab-case for `<feature-name>`. Use the Kiro layout: `requirements.md`,
  `design.md`, `tasks.md`. Only create the files the spec needs.
- Never write specs to the home directory, a temp or scratch directory, or a
  tool-specific plans folder. Create `.kiro/specs/` if it does not exist.
- To change an existing spec, update it in place. Do not start a new one.

## Open command on the clipboard

After you create or update a spec file, copy a command that opens it in
mdfried to the clipboard. Use the file's absolute path:

```sh
cmd="mdfried '/abs/path/to/.kiro/specs/<feature-name>/<file>.md'"
if [ -n "$WAYLAND_DISPLAY" ]; then printf '%s' "$cmd" | wl-copy
else printf '%s' "$cmd" | xclip -selection clipboard; fi
```

- If you wrote several files in one go, copy the command for the most
  important one (usually `requirements.md` for a new spec, otherwise the file
  that changed most).
- Then tell the user what was copied, e.g. "Copied: `mdfried '…/tasks.md'`".
- If copying fails, print the command instead. Do not let that block the task.
