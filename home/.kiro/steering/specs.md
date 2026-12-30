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

## Delegating to subagents

This is a standing request from the user to use subagents, in any task, with
or without a spec. Where the tool supports them, decide for yourself when one
makes sense and start it without asking. This overrides default guidance to
spawn agents only when the user asks.

Delegate when the work is noisy but its result is small:

- **Multi-stage work:** a stage ends in a file or other checkable result that
  the next stage builds on, e.g. model, animate, export, implement.
- **Several research paths:** independent questions, or searches across many
  files or sources. Run these in parallel.
- **Live app work (Blender, Roblox Studio):** always delegate building, editing,
  playtesting and screenshots, along with the code changes they test. The main
  thread may make at most 3 quick read-only calls to these apps per request.
  Decide before the first call. This overrides the inline list below, even for
  small follow-ups.

Do it inline when:

- It takes only a few tool calls, or one quick MCP call.
- The steps edit the same code or depend on the same reasoning. Keep these
  together in one agent.
- It needs back-and-forth with the user, or context that is hard to write down.

When you delegate:

- Use a fresh agent, not a fork, unless it needs most of this conversation.
- For a follow-up on the same work, message the agent that did it if you can,
  instead of starting a new one.
- Run agents one at a time if they share a live app (one Blender or Studio
  instance) or edit the same files.
- Put in the prompt: the goal, the relevant paths (including the spec), the
  outputs of earlier stages, the constraints, and how to tell it is done.
- Ask for a report of about 10 lines: what was made, where, the facts the next
  stage needs (names, paths, scale, frame ranges), and any problems.
- Check the actual result before you start the next stage. Do not rely on the
  report alone.

When a spec is involved:

- Run its tasks through to the end without stopping between them. Stop only at
  tasks marked `[review]`, if a check fails twice, or for a decision that is
  the user's to make.
- When you write `tasks.md`, mark `[review]` on tasks where the user's taste
  matters and later work depends on the result, e.g. a finished model.
- Record each task's outputs under it in `tasks.md`, so later agents do not
  have to rediscover them.
