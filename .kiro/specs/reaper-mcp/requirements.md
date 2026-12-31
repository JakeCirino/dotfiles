# REAPER setup

REAPER on this machine, with free instruments, and an MCP server so that Claude can work in it. It is
for making sound effects and music for the games. How it works is in [design.md](design.md), and
the steps are in [tasks.md](tasks.md).
Status: the changes to this repo were made on 2026-12-29. Nothing is installed or tried in REAPER yet.

Decided on 2026-12-29:

- **REAPER is the DAW.** It runs natively on Linux, is in the Arch repos and can be scripted.
- **The REAPER MCP is only available in the repos that need it.** It is never registered globally.

## Why

`woodcutter` and `gamify` have no audio. `float` and `testgame` use stock Roblox sounds, trimmed and
re-pitched. The goal is original effects and music, some of it made from the user's own recordings.

## Setup

1. `./install.sh` on a fresh machine installs REAPER, Surge XT (synth) and sfizz (sample player), both
   as plugins REAPER can load.
2. `./install.sh 32` sets up what a script can, and prints the steps left to the user. It is safe to
   run again, and skips with a message if REAPER or `uvx` is missing or REAPER was never opened.
3. Claude only has the REAPER tools in a repo where the user registered the server, which is done when work on
   its sound starts. In every other repo they don't exist. Nothing about it goes in a game's git, and
   `./install.sh` never registers it.
4. The server's version is pinned. A new version is only used after someone changes the pin.
5. The server is only set up once its code has been reviewed and the user has accepted the result.
6. Only the user's own account can reach the channel between Claude and REAPER, and the server can only
   use the folders it was given.
7. No REAPER license, preferences or other machine state goes in this repo.

## Working on audio

1. Claude can add and change notes, place and split recordings, add effects, and export files.
2. The user can open the same project in REAPER, change anything by hand, and hand it back.
3. A game repo has the REAPER project, the recordings used and the exported files, so a sound can be
   changed later.
4. The game only loads exported files. REAPER projects and raw recordings don't end up in a build.
5. Every sample or library used has its source and license written down.
6. **Claude can't hear.** Claude measures loudness, clipping and length, and says so. Only the user
   decides that something sounds right.

## Left to the user

Claude doesn't do these, as they need sudo, a GUI, ears or money:

- Installing the packages
- Choosing the audio device in REAPER
- Registering the server in a repo
- Making the two template projects, and loading each sample library into sfizz once, as the server can't
- Recording, and judging what comes out
- Downloading sample libraries
- **The license.** The evaluation is free for 60 days. After that REAPER has to be bought:
  [$60](https://www.reaper.fm/purchase.php) for personal use, or for commercial use with a gross revenue
  of up to $20,000 a year. Above that it is $225.

## Not included

- Changing any game. The first check, in `woodcutter`, needs its own go-ahead
- Wwise, FMOD, Windows plugins (yabridge) and paid libraries
- Uploading audio to Roblox

## Answered questions

The user accepted all of these on 2026-12-29.

| # | Question | Answer |
| --- | --- | --- |
| 1 | Accept `TwelveTake-Studios/reaper-mcp`? | Yes, version 1.17.1, with the settings in [design.md](design.md#mcp-server). It exports each region to its own file, edits notes and clips, and opens projects. It replaces `danishaft/reaper-mcp`, which this spec named first |
| 2 | Block Claude's file tools from the bridge's folder, in every repo? | Yes. Otherwise they could get around the server's limits |
| 3 | Start the bridge with REAPER? | Yes. Its installer sets that up, and it gives Claude nothing in a repo without the server |
| 4 | Where do sample libraries go? | `~/Music/sfz/`, outside git. They are gigabytes, and projects store the path, so it has to be the same on every machine |
| 5 | Which first library? | [VSCO 2 CE](https://github.com/sgossner/VSCO-2-CE), branch `SFZ`: harp, plucked strings, winds and percussion, in the public domain (CC0). About 3 GB. It has no guitar, so a guitar has to be recorded or found separately |
| 6 | Do raw recordings go in git? | Yes, but only the takes used. They go through Git LFS, which has a storage limit on GitHub |
