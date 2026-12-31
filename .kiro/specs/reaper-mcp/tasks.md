# REAPER setup tasks

Steps to build [design.md](design.md), in order. Steps 2 and 3 change this repo. Step 5 changes
`woodcutter`, and needs its own go-ahead.

## 1. Before building

- [x] Review the code of the server, and update "MCP server" in [design.md](design.md)
- [x] `[review]` User: answer the open questions in [requirements.md](requirements.md)

## 2. Packages

- [x] Add `reaper`, `surge-xt-vst3` and `sfizz-vst3` to `packages/pacman.txt`, and update the comment on
      `uv`
- [ ] User: install them with `./install.sh 00`, which also upgrades the system
- [ ] User: open REAPER once, and choose the audio device
- [ ] User: check that Surge XT and sfizz are in the FX list, and that Surge XT makes a sound

## 3. Script and settings

- [x] Add `scripts/32-reaper-mcp.sh`
- [x] Run `bash -n` on it. `shellcheck` isn't installed
- [x] Check each early exit: without `uvx`, without `reaper`, and without `~/.config/REAPER`. Use a
      changed `PATH` and `HOME`, not the real ones. The install step was only run with a stand-in for `uvx`
- [x] Add the deny rule to `home/.claude/settings.json`, and check that the file is still valid JSON
- [ ] User: run `./install.sh 32` twice. The second run changes nothing
- [ ] User: restart REAPER

## 4. Connection

In a test folder outside the games, `~/Music/reaper-test/`, with an `audio_src/` folder:

- [ ] User: run the printed `claude mcp add` command there, and start Claude there
- [ ] User: save the two template projects in `audio_src/_templates/`, 48 kHz, one mono and one stereo
- [ ] `claude mcp list` shows `reaper` there, and not in this repo
- [ ] Claude can reach REAPER without anything being started by hand
- [ ] An export to a folder outside `audio_src/` is refused, and so is `run_action`
- [ ] Claude can't edit a file in `~/.config/REAPER/Scripts/` with its file tools
- [ ] Claude copies a template, opens the copy, adds a track with Surge XT and four notes, moves one, and reads
      them back. The user hears them
- [ ] Undo in REAPER takes back Claude's last change
- [ ] User: record claps to the metronome, and check the delay
- [ ] Claude splits that recording into two regions and exports both. ffmpeg says they are 48 kHz, mono and
      not silent
- [ ] User: load an SFZ file into sfizz. Claude saves it as a track template and adds it to another project. It
      plays, and exports with sound
- [ ] With REAPER closed, a tool call fails with a clear message and doesn't hang
- [ ] Remove the server from the test folder
- [ ] Add an "As built" section to [design.md](design.md), and clear what "Not verified" can answer

## 5. First sounds, in `woodcutter`

**Later step. Ask the user before starting it**, as it changes another repo. It gets a spec there.

Set up:

- [ ] Add `audio_src/.gdignore`, the folders and the `.gitignore` lines from the design
- [ ] User: run the printed `claude mcp add` command in `~/godot/woodcutter`, and restart Claude there
- [ ] User: download VSCO 2 CE to `~/Music/sfz/`

A wood chop, in four variations:

- [ ] User: record 8 to 10 hits on wood, some hard and some soft
- [ ] `[review]` Make four variations, and get them approved by ear
- [ ] Play one at random when `chop_landed` fires in `characters/player.gd` and a tree was struck, through an
      `AudioStreamRandomizer`
- [ ] User: chop down a tree. The sound lands with the axe, and doesn't get tiring

A folk loop of 16 bars, about 40 seconds at 96 BPM:

- [ ] `[review]` Sketch 4 bars: plucked strings, a soft bass, and wood knocks from the recordings
- [ ] `[review]` Build and mix the 16 bars, with the user listening after each
- [ ] Export it, and play it in the base camp
- [ ] User: listen to it go round three times. The seam can't be heard

Done when the user would keep both in the game. If they wouldn't, write down why before making more
sounds: the samples, the workflow or the tool.

## 6. License

- [ ] User: buy REAPER within 60 days of first opening it, or stop using it
