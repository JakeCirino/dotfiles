# REAPER setup design

How to build [requirements.md](requirements.md).

## MCP server

**Everything specific to the server is in this section.** The rest of the spec says "the server", "the
bridge" and "the pinned version".

| | |
| --- | --- |
| Status | Code reviewed on 2026-12-29: **usable, with the settings below**. Installed on no machine yet |
| Server | [TwelveTake-Studios/reaper-mcp](https://github.com/TwelveTake-Studios/reaper-mcp), MIT |
| Pinned version | `1.17.1` (2026-12-25). The package on PyPI matches the `v1.17.1` tag |
| Run prefix | `uvx --exclude-newer 2026-12-26T00:00:00Z twelvetake-reaper-mcp@1.17.1` |
| Install the bridge | The run prefix, with `--install-bridge --autostart` |
| Show the limits in force | The run prefix, with `--show-access` and the settings below |
| Message folder | `~/.config/REAPER/Scripts/mcp_bridge_data/`. `~/.config` is open to the user only |

A Lua script inside REAPER (the bridge) and a Python server pass each other messages as files in the
message folder. `--exclude-newer` freezes the server's own dependencies too.

### Only in the repos that need it

The server is registered with `claude mcp add --scope local`, from a game repo's root. Claude has the REAPER
tools in that repo and nowhere else, and nothing goes in the repo's git.

| Repo | REAPER tools |
| --- | --- |
| `woodcutter` | Yes, first |
| `float`, `gamify`, `testgame` | Only when work on their sound starts |
| Everything else, this repo included | No |

`claude mcp remove --scope local reaper` takes it out of a repo again.

REAPER itself, its plugins and the bridge are installed once for the machine, as they can't be per repo. The
bridge gives Claude nothing without the registration.

### Settings

| Variable | Value | Why |
| --- | --- | --- |
| `REAPER_MCP_ALLOWED_PATHS` | The game's audio source folder, as a full path | No limit by default. With it set, REAPER actions are refused too, as they can touch any file |
| `REAPER_MCP_ALLOW_UNSAVED` | `0` | Work in an unsaved project would put files outside that folder |
| `REAPER_MCP_DISABLED_TOOLS` | `run_action,run_action_by_name,add_reverse_reverb,get_track_fx_chunk` | The first three can get around the folder limit. The last returns very large answers |
| `REAPER_FILE_TIMEOUT` | `20` | The default of 5 seconds is short for opening a project with big samples |

Leave `REAPER_BRIDGE_DIR` unset: the bridge ignores it, so the two sides would lose each other.

### What the review found

- **Nothing malicious.** No telemetry, no network access and no hidden code. Its dependencies were not
  reviewed.
- **Whoever can write to the message folder can run commands as the user.** Other users can't get in. But
  Claude's own file tools could, and would skip every limit above. So `home/.claude/settings.json` gets a
  rule against it, see [below](#homeclaudesettingsjson).
- **The folder limit is only checked in the Python server.** It guards against Claude's mistakes, not
  against another program.
- **`render_stems` doesn't check its `name_pattern`**, which may allow writing outside the folder. Never set it.
- **It is mostly one person's work, with 10 releases in December.** Bugs are fixed fast, and new ones can come
  with a release, so only upgrade for a reason.

### Working with it

- **Regions become files.** `render_regions` writes a WAV for each region, named after it. Leave a gap
  between regions, or the end of one sound is heard in the next.
- **New projects are copies.** It can't name a new project, so Claude copies a template project and opens the copy.
  The templates also hold the sample rate, and mono or stereo, which no tool can set.
- **sfizz:** no tool can load an SFZ file. The user loads it once, and it is saved as a track template to reuse.
- **Dialogs block it.** While REAPER asks something, every tool call fails. Save before opening another project.
- **Overwriting an export deletes the old file first**, so a failed export loses it.
- **Time:** clips are placed in seconds, and notes in beats. A beat is always a quarter note, also in 6/8.

### Others that were looked at

| Server | Why not |
| --- | --- |
| `danishaft/reaper-mcp` | The fallback. Safer by design, but it exports whole projects only, can't open one, and has had one release |
| `bonfire-systems/reaper-mcp` | **Unsafe.** It needs `python-reapy`, which opens a port on every network interface and runs what it is sent, with no login |
| `xDarkzx/Reaper-MCP` | Only skimmed. Leans toward automatic composing and mixing |

## Packages

Three lines in `packages/pacman.txt`, in a new `# audio` section. All are in Arch's `extra`, so
`aur.txt` doesn't change. Checked with `pacman -Si` on 2026-12-29.

```
# audio
reaper                # DAW, driven by Claude via MCP (scripts/32-reaper-mcp.sh)
surge-xt-vst3         # synth plugin for REAPER
sfizz-vst3            # SFZ sample player plugin for REAPER
```

The comment on `uv` changes from `(Blender)` to `(Blender, REAPER)`.

- **Not `sfizz`.** That package has the standalone app and no plugin, so REAPER couldn't use it.
- **Not `surge-xt`.** It works, but installs the VST3, the CLAP and the standalone app. Then REAPER
  lists the synth twice, and Claude could pick either one.
- **VST3 for both**, because both have it. REAPER on Linux also loads CLAP and LV2.
- **Vital is left out.** On the AUR its current package needs an installer downloaded by hand, and
  Surge XT covers the same ground.
- `sws` and `reapack` (REAPER extensions) are in `extra` too. Add them when something needs them.

These add three packages and `surge-xt-common`. `./install.sh 00` also upgrades the whole system. That
is how it already works, but it matters while the kernel and NVIDIA packages are pinned.

## `scripts/32-reaper-mcp.sh`

Modeled on `31-blender-mcp.sh`: same header, same `lib.sh` helpers, and exit 0 with a message when
something is missing.

1. No `uvx`: warn and stop.
2. Print the command that registers the server, to run from the root of a game repo that needs it:

   ```sh
   claude mcp add --scope local reaper \
     -e REAPER_MCP_ALLOWED_PATHS="$PWD/audio_src" \
     -e REAPER_MCP_ALLOW_UNSAVED=0 \
     -e REAPER_MCP_DISABLED_TOOLS=run_action,run_action_by_name,add_reverse_reverb,get_track_fx_chunk \
     -e REAPER_FILE_TIMEOUT=20 \
     -- <run prefix>
   ```

   For `float` the folder is `$PWD/assets/audio/src`. The script only prints this. It never runs it, so
   `./install.sh` can't add the server anywhere by itself.
3. No `reaper`: warn and stop.
4. No `~/.config/REAPER`: ask the user to open REAPER once, then run `./install.sh 32`. REAPER makes the
   folder when it first starts, and the installer needs it.
5. Install the bridge with the pinned version, and have it start with REAPER.
6. Say to restart REAPER.

**One difference from Blender:** that script skips the add-on if it is already there. This one runs the
installer every time, or a new pin would leave the old bridge in place. The installer leaves files alone
that are the same, and backs up the scripts it changes.

**To upgrade:** review the changes, change the version and the date in the run prefix together, run
`./install.sh 32`, and register the server again in each repo that has it. The registration holds the
version too.

**Not in this repo:** `~/.config/REAPER`. It holds the license, window positions, caches, the plugin
list, and the bridge. The registrations are in `~/.claude.json`, as with Blender.

## `home/.claude/settings.json`

One rule, so that Claude's file tools can't write to the bridge or its message folder:

```json
"permissions": { "deny": ["Edit(~/.config/REAPER/Scripts/**)"] }
```

This one is for every repo, as the folder can be reached from any of them. It takes access away and adds no
tools. Shell commands aren't covered by it.

## Audio device

The Scarlett Solo already works in PipeWire at 48 kHz. `pipewire-jack` is installed, so REAPER can use
JACK without a separate JACK server.

- **In REAPER:** Options > Preferences > Audio > Device, and set the audio system to JACK.
- **Project rate: 48 kHz**, the rate PipeWire runs at, and the highest Roblox accepts.
- **Input:** the Solo shows up as two mono inputs, Mic1 and Mic2. Which socket is which depends on the
  model, so tap the mic and watch the meter.
- **Output:** the system default is the wireless HyperX headset. That is fine for listening, but it is
  delayed. When recording along to something, plug headphones into the Solo and use its direct
  monitoring.
- **If it crackles:** use a larger buffer. `realtime-privileges` is the next thing to try, and isn't
  installed.
- **Check recording delay once.** Someone reported recordings landing
  [70 to 80 ms late](https://gitlab.freedesktop.org/pipewire/pipewire/-/issues/2790) with this
  combination. Record claps to the metronome. If they are late, set the offset in REAPER, or use ALSA.

## Where files go

| | `woodcutter` (Godot) | `float` (Roblox) |
| --- | --- | --- |
| Projects | `audio_src/<name>/<name>.rpp` | `assets/audio/src/<name>/<name>.rpp` |
| Template projects | `audio_src/_templates/effect.rpp`, `music.rpp` | `assets/audio/src/_templates/` |
| Recordings | `audio_src/<name>/recordings/` | `assets/audio/src/<name>/recordings/` |
| Raw exports | `audio_src/<name>/renders/` | `assets/audio/src/<name>/renders/` |
| Finished effects | `audio/sfx/wood_chop_01.wav` | `assets/audio/sfx/` |
| Finished music | `audio/music/camp_loop.ogg` | `assets/audio/music/` |
| Sample credits | `audio_src/CREDITS.md` | `assets/audio/src/CREDITS.md` |

- **`audio_src/.gdignore`**, an empty file, keeps Godot from importing projects and recordings.
- **In git:** projects, the takes used, exports, and Godot's `.import` files. `.wav` and `.ogg` already
  go through Git LFS in both repos. `.rpp` is text and stays in plain git.
- **Not in git:** `*.rpp-bak`, `*.RPP-bak` and `*.reapeaks` (backups and waveform caches, to add to
  each game's `.gitignore`), `renders/`, unused takes, and sample libraries.

## Export formats

| | Effects | Music |
| --- | --- | --- |
| Godot | WAV, 48 kHz, 16-bit, mono | Ogg Vorbis, 48 kHz, stereo |
| Roblox | The same | The same. Under 20 MB and 7 minutes |

- **Mono effects**, because the game places them in 3D.
- **The server exports WAV**, at REAPER's default bit depth. ffmpeg makes the final file, for effects with
  `-c:a pcm_s16le`, and for music with `-c:a libvorbis -q:a 6`.
- **No MP3 for loops.** It adds a little silence at the ends, which can be heard at the seam.
- **Godot imports WAV with lossy compression** unless `compress/mode` is changed. Leave it, and
  switch to PCM only if the user hears a difference. Music needs looping turned on in its import settings.
- **Loops:** play the loop twice, and put the region around the second pass. Its start has the reverb left
  over from its end, so the seam isn't heard.
- **Levels to start from:** effects peak at -1 dB or lower, music around -16 LUFS. The user sets the real
  balance in the game.
- **Roblox gives each upload an ID, and moderates it.** Its docs disagree on the limit for a verified
  account: [2,000 in 30 days](https://create.roblox.com/docs/audio/assets) or
  [100 a month](https://create.roblox.com/docs/cloud/guides/usage-assets) through the API. Upload only
  what the user has approved.

## Making an effect

1. Claude makes the project from the template. The user records several takes in it, and says which game
   action it is for.
2. Claude splits the takes, trims the silence, and layers, pitches and filters them into variations.
3. Claude puts a region around each one and exports them, measures peak, loudness and length, and lists
   them by number.
4. The user listens and answers by number: "2 is too thin, 4 is good, all of them a bit shorter".
5. Repeat 2 to 4. Then the approved ones go in the game, and the user listens again there.

## Making music

1. The user sets the mood, tempo, length and instruments, and any notes: "bass on 1 and the and of 2".
2. Claude writes 4 to 8 bars with the main instruments, and stops there. Changing a sketch is cheap.
3. The user listens in REAPER, and answers by bar: "bar 5 is too busy". They can also move notes
   themselves, or record a part. Claude reads the project again before changing it.
4. Claude builds the full length, then a rough mix. The user listens after each.
5. Export, and let the loop go round at least three times to judge the seam.

Claude saves the project before a large change. Only one of the two edits at a time.

## Not verified

- The server on REAPER 7.86 and Wayland, and the WAV format it writes. The review only read the code. Its
  author says it was tested on 7.86
- That sfizz loads its samples before an export starts. If not, the file is silent, which the server reports
- That REAPER finds `/usr/lib/vst3` by itself. If the plugins don't show up, add it under
  Preferences > Plug-ins > VST and scan again
- That a track template brings back the SFZ file loaded in sfizz
- REAPER with PipeWire on this machine, the recording delay included
- The upload of audio with the Studio MCP tool that `float` uses for models
