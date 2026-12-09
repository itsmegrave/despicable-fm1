# Plan: five tracks

Spec: [spec.md](spec.md) (approved). Base: branch `claude/minion-preset` (Felucca 1.8.4 + MINION,
TOY VOX, the HOME dancer).

## Approach

Raise `NPART` from 4 to 5, in three stages so that every commit keeps the host tests green:

1. **Make "four" explicit where it is history.** Old saved formats, the song chain and the motion
   block on disk keep a literal 4. Code that means "every track" uses `NTRK`. Nothing changes for
   the player; the recorded references must not move.
2. **Give track 5 somewhere to live** (flash, screens), still with four tracks running.
3. **Switch to five**, then fill in MIDI, the editor, the bass sounds and the budgets.

## Decisions

### Saved projects: the existing object stays, track 5 goes in a second one

A project today is one 3840-byte flash object, and four tracks fill it. Five tracks need about 4600.

- The main object keeps the current format (FUN10), byte for byte, with tracks 1 to 4. A Felucca
  1.8.4 project is therefore already a valid project here, with no conversion, and none of the six
  old-format converters change.
- A new **extension object** per project slot, and one for the autosave, holds what did not fit:
  track 5's parameters, engine, preset, 64 steps and FM6 patch (about 820 bytes), its MIDI channel,
  its slot in each of the 16 song rows, and one bit per motion record saying "this record is track
  5's". About 900 bytes of a 3840-byte sector.
- Flash: ten free sectors at `0xE8000..0xF1FFF` (four projects and the autosave, two copies each).
  This is the board package's "a firmware's own data" region (`FL_XDATA1`), where Felucca uses only
  `0xE7000`.
- **No half-saved project.** The extension stores the checksum of the main object it belongs to.
  A save writes the extension first, into the copy that does *not* match the main object now in
  flash, then the main object. A load takes the extension copy whose stored checksum matches the
  main object it just read. A power cut at any point leaves the previous main object and its own
  extension copy, both intact.
- No matching extension (every existing project): track 5 is empty, on its starting sound.

### In memory

- `motion_event_t` gets separate `track` and `step` bytes (4 bytes instead of 3, +128 bytes of
  RAM) with two accessors, instead of the packed `track << 6 | step` byte that has room for only
  four tracks. The disk block keeps the packed byte.
- `chain_row_t.slot[NTRK]` grows to five; the disk row keeps four.
- Old projects carry `parts == 4`. The check that means "a project from before the drum track
  existed" becomes `parts == 0`-style instead of `parts != NPART`, and still targets track 4.
  Without this, every existing project would have its track 5 overwritten on load.

### Starting sounds

| Track | Engine | Sound |
| --- | --- | --- |
| 1 bass | ANALOG | SQR BASS |
| 2 lead | VOICE | MINION |
| 3 pad | FM6 | PAD |
| 4 free | LOFI | PULSE LD (today's track 3) |
| 5 drums | DRUM | KIT |

A project loaded from four tracks keeps its own layout (drums on track 4) and gets an empty track 5.

### Screens (240 px wide, four knobs)

- MIXER and the key-layer cells: column pitch `236 / NTRK` (59 px at four, 47 px at five).
- HOME TRACKS / LEVELS: row pitch 24 px instead of 31 (five rows in the same 122 px).
- SONG: lane height 16 px instead of 20, so the ruler stays where it is.
- Four knobs, five tracks: on MIXER and LEVELS the knobs hold tracks 1 to 4; with track 5 selected
  they hold tracks 2 to 5. All five columns are always drawn, and the four the knobs hold are marked.
- Key layer: the five black keys F#3 G#3 A#3 C#4 D#4 mute tracks 1 to 5.
- Menu: a new row T5 CHANNEL (editor protocol id 33, appended).

### MIDI

- The channel blocks (CH1-4, CH5-8, ...) keep four channels for tracks 1 to 4.
- Channel 10 plays the first track whose engine is DRUM, unless the chosen block already contains
  channel 10.
- In TRACK mode, track 5 has its own channel (default 5), stored in the extension.

### Bass sounds

- FM6: two new bass patches next to FM BASS (`tools/gen_fm6_patches.py`, `eng_fm6.c`) in this repo.
- ANALOG and LOFI presets live in the `hugelton/Felucca-Engines` submodule. Adding one more to each
  (they have SQR BASS, SUB BASS and WAVE BASS today) needs a fork of that repository and the
  submodule pointed at it. **This is the one thing that waits for you** (see tasks).

## Known limits in this version

- **MIDI learn covers tracks 1 to 4.** A learned CC is a 16-bit record with 2 bits for the track
  and no spare bit. Learning on track 5 answers "T1-4 ONLY".
- **Hold-to-solo has keys for tracks 1 to 4.** The next white key is UNMUTE ALL. Track 5 can be
  muted from the keys and soloed by muting the others.
- A five-track project loaded on stock Felucca shows four tracks (out of scope in the spec).

## Risks and guards

| Risk | Guard |
| --- | --- |
| RAM: 11.4 KB free, 4 KB must stay free; a fifth track costs an estimated 7 to 10 KB (track state, the song's step copies, the four project slots kept in memory). | Task 1 measures it on a real build before anything else. If it does not fit, the song's step copies or the project slots move to the pool (42 KB free). If that fails too, stop and report. |
| CPU: one more part to mix on a chip that is already near its limit with heavy engines. | The 8-note budget does not change. Task 10 adds a five-track worst case to the CPU check and the device budget file; over budget is a failed task, not a raised baseline. |
| Losing a project on a power cut. | The checksum pairing above, with a host test that cuts power after every flash operation of a save and loads the result. |
| Existing projects damaged. | The main object's format does not change. A test loads a project packed by `tests/old_pack.h` and compares tracks 1 to 4 bit for bit. |
| The extension region is not as free as the board package says. | Only written on a five-track save. Checked on hardware by you before trusting it with real projects: I cannot test on an FM-1. |

## Tests per acceptance criterion

1. Selector and starting sounds: `tests/ui_test.c` (ALGORITHM visits 1 to 5 and stops; `TRK_DEF`).
2. Five tracks play, independent mixer channels: `tests/regress.c`, a new `song/5track_mix` render
   plus a mute-each-track check; `tests/ui_render.c` for the five-column screens (0 lint findings).
3. BASS filter: `tests/ui_test.c` counts the BASS category per engine (3 or more on ANALOG, FM6, LOFI).
4. Save, power cycle, load: `tests/project_test.c` and `tests/persistence_test.c`, five tracks
   round trip, and the power-cut sweep.
5. A Felucca 1.8.4 project: `tests/project_test.c` with `old_pack.h`.
6. No dropouts, memory and CPU: `./build.sh` budget asserts, `tests/regress.c` CPU entries,
   `tests/dualcore_test.c`.
7. MIDI channels: `tests/midi_control_test.c` (1 to 4, 10 to the drums on track 5 and on track 4).

Recorded references that will change, each regenerated once and named in its commit:
`song/4track_mix` and `slicer/song_gate_stut` in `golden.txt`, `SONG_PROBE_GOLDEN`, the `cpu/mix/*`
baselines. Any other entry that moves is a bug until explained.
