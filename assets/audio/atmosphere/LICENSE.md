# V0.8 ambience and erosion cues

These runtime WAV files are edited from CC0 sources. No AI-generated audio is used.

- Rain: Ove Melaa, [Rain (Ambient, Not Loopable)](https://opengameart.org/content/rain-ambient-not-loopable-2-versions-available), CC0. Original retained at `assets/audio/source/ambience/rain_original.ogg`. The source is explicitly NOT loopable; runtime versions have a 1.5-second overlap crossfade.
- Equipment/computer: Kenney, [Sci-fi Sounds](https://kenney.nl/assets/sci-fi-sounds), CC0. Selected originals and the distributed license are retained in `assets/audio/source/ambience/`.
- Stable scan: Kenney, [Interface Sounds](https://kenney.nl/assets/interface-sounds), CC0. Original retained at `assets/audio/source/sfx/select_003.ogg`; existing license at `assets/audio/sfx/KENNEY-LICENSE.txt`.

Source pages checked 2026-09-23. CC0 reference: https://creativecommons.org/publicdomain/zero/1.0/

`manifest.json` records original/runtime SHA-256 hashes, duration, decoded peak/RMS, and modifications. Rebuild with `tools/prepare_audio.py` (Python, numpy, soundfile); runtime requires only Godot. Edits: trims, moving-average filtering, level matching, loop crossfade and decaying delayed repeats. Original files are unchanged.

Listening review remains a player acceptance step. Decode and level checks do not certify artistic quality.
