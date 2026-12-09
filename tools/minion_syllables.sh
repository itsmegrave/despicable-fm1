#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-only
# Placeholder syllables for a talking sample set: eSpeak NG says each one, played back 1.5x faster (7 semitones up,
# the tape trick behind cartoon voices). Each file's name carries its root key, three keys apart, so a user slot
# gives one syllable per group of three keys. Replace the WAVs with your own recordings for a real voice.
#   tools/minion_syllables.sh [OUT_DIR]      needs espeak-ng and ffmpeg
#   tools/fm1_sample_upload.py load 1 MINION OUT_DIR/*.wav      (or load the WAVs in the web editor)
set -e
out="${1:-assets/minion-syllables}"
mkdir -p "$out"
set -- ba:C3 na:D#3 po:F#3 la:A3 tee:C4 ko:D#4 may:F#4 doo:A4
for s; do
    espeak-ng -v en -s 170 -p 55 -w "$out/raw.wav" "${s%%:*}"
    ffmpeg -loglevel error -y -i "$out/raw.wav" -ac 1 -c:a pcm_s16le \
        -af "asetrate=22050*1.5,aresample=22050,silenceremove=start_periods=1:start_threshold=-45dB,areverse,silenceremove=start_periods=1:start_threshold=-45dB,areverse" \
        "$out/${s%%:*}_${s##*:}.wav"
done
rm "$out/raw.wav"
