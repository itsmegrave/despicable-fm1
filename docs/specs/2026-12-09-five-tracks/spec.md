# Five tracks, with a bass track and a lead track

Status: approved

## Problem

The FM-1 running this firmware has four tracks: three synths and one drum kit. A song with a bass
line, a lead, chords and drums uses all of them, so there is no room for both a lead and a second
melodic part. The player also wants the bass track to offer a choice of bass sounds from three
different engines, as the Baud Girl FM-1+VA firmware does with its FM, Virtual Analog and 8-Bit
engines.

## Behavior

- The instrument has five tracks. Each one has its own sound, sequence, level, pan and mute, as the
  four have today.
- At power-on, and in a new project, the tracks are:
  1. Bass
  2. Lead, starting on MINION
  3. Pad
  4. Free: a second synth, starting on a plucked or keys sound
  5. Drums
- The track selector steps through 1 to 5, and the track number and colour on screen show which
  one is selected. Every screen that lists the tracks (the mixer, HOME's TRACKS and LEVELS views,
  the song view) shows five.
- The bass track starts on one bass sound, and the preset list holds several bass sounds on each of
  three engines: ANALOG (virtual analog), FM6 (six-operator FM) and LOFI (8-bit). Filtering the
  preset list by the BASS category shows all of them together.
- Any track can still be switched to any engine and sound; the names above are only the starting
  sounds.
- The total number of notes that can sound at once does not change. Five tracks share the same
  budget four tracks share today.
- A project saved with four tracks opens with those four tracks where they were, and an empty
  track 5.
- MIDI: channels 1 to 4 play tracks 1 to 4 and channel 10 plays the drums, wherever the drum kit
  is.
- The browser version and the web editor show and edit five tracks.

## Acceptance criteria

- Given a fresh start, when the player steps the track selector, then it visits tracks 1 to 5 and
  wraps round, and the starting sounds are bass, MINION, pad, the free synth and the drum kit in
  that order.
- Given five tracks each with a sequence, when PLAY is pressed, then all five play in time and the
  mixer shows five channels whose level, pan and mute each act on their own track.
- Given the preset list filtered to BASS, when the player scrolls it, then it shows at least three
  bass sounds on each of ANALOG, FM6 and LOFI.
- Given a project saved by this firmware with five tracks, when it is saved, the FM-1 is switched
  off and on, and the project is loaded, then all five tracks come back with their sounds and
  sequences.
- Given a project saved with four tracks by Felucca 1.8.4, when it is loaded, then its four tracks
  sound as they did and track 5 is empty.
- Given the heaviest five-track song the note budget allows, when it plays on the FM-1, then the
  audio does not drop out and the firmware's memory and processor checks pass.
- Given MIDI notes on channels 1 to 4 and 10, when they arrive, then each plays its own track and
  channel 10 plays the drum kit.

## Out of scope

- More than five tracks.
- More notes at once than today.
- Baud Girl's other features: one preset split into bass, lead, effects and drum parts, "Lead
  Follows Bass", its arpeggio shapes. Its code is not public and none of it is used.
- New sound engines.
- Projects saved with five tracks opening on stock Felucca or SLOOP.
- Sending this change to Felucca, and updating the BEAT LAB manual.

## Open questions

- None.
