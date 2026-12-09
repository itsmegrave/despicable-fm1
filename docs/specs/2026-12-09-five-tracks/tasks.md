# Tasks: five tracks

Plan: [plan.md](plan.md). Each task is one commit, test first, and ends with the named check
passing. Tasks 1 to 5 keep four tracks running; task 6 switches. Work happens in a worktree on a
new branch `claude/five-tracks` off `claude/minion-preset`.

Tier: **high** = needs the strongest model (formats, storage, memory); **mid** = well specified.

- [ ] **1. Measure (no commit).** Build with `NPART 5` and the size asserts relaxed, in a scratch
  worktree. Read RAM, pool and `.noinit` from the map. Decide what moves to the pool. *Gate: report
  the numbers; stop if five tracks cannot fit.* — high
- [ ] **2. "Four" as history.** A literal 4 (`NTRK_V10`) in the old project formats, their
  converters and `tests/old_pack.h`; `parts` check on its own value; noise seeds, `mg`, the solo
  mask, `B_NOTE`, the mute signature and `home_trk` written for `NTRK`. Check: `tests/run_tests.sh`,
  0 golden changes. — high
- [ ] **3. Motion and chain: memory type apart from disk type.** `motion_event_t` with `track` and
  `step`, accessors at every reader and writer; frozen disk structs with converters; the editor's
  MOTION and SONG ops unchanged on the wire at four tracks. Check: `motion_test`, `fun10_test`,
  `editor_test`, `backup_test`, 0 golden changes. — high
- [ ] **4. Storage: the extension object.** Object ids and sectors at `0xE8000..0xF1FFF`, the
  allowed-range check, save-to-the-unpaired-copy and load-by-checksum. Test first: the power-cut
  sweep in `tests/persistence_test.c`. Nothing calls it yet. — high
- [ ] **5. Screens from `NTRK`.** Column, row and lane pitches computed; the knob window; five mute
  keys. Check: `ui_render` pixel-identical at four tracks, 0 lint findings. — mid
- [ ] **6. Switch to five.** `NPART 5`, `TRK_DEF`, project pack/unpack with the extension (save,
  load, autosave, the in-memory slots), memory moves from task 1, tests that hard-code track 4 as
  drums. Regenerate only the references the plan names. Check: `tests/run_tests.sh`, `./build.sh`
  budget asserts, acceptance tests 1, 2, 4, 5. — high
- [ ] **7. MIDI.** Channel 10 to the drum track, T5 CHANNEL (menu row, protocol id 33), "T1-4 ONLY"
  on MIDI learn. Check: `midi_control_test`, `web/test_web.mjs`, acceptance test 7. — mid
- [ ] **8. Editor and browser build.** `web/editor.html` simulator and mixer grid, `fm1backup.js`
  (the new objects in a backup), `web/emu/felucca_web.c`, `EDITOR_PROTOCOL.md`. Check:
  `web/test_web.mjs`, `emu: all ok`. — mid
- [ ] **9. FM6 bass sounds.** Two patches, category letters, editor list, golden entries added.
  Check: `regress` (2 new, 0 changed), acceptance test 3 for FM6. — mid
- [ ] **10. Budgets.** Five-track worst case in the CPU check and `target_budget.txt`; help text and
  the panel diagram's "four tracks". Check: `tests/run_tests.sh`, `./build.sh`. — high
- [ ] **11. ANALOG and LOFI bass sounds.** *Blocked until `hugelton/Felucca-Engines` is forked to
  your account.* One more bass on each, submodule pointed at the fork. Check: acceptance test 3. — mid
- [ ] **12. Finish.** Full `tests/run_tests.sh` and `./build.sh`, fresh-context review of the diff
  against the spec and plan, rebuild and push the GitHub Pages copy. — high
