# Music credits and license

The three tracks listed in the first table are by **Alexander Ehlers**,
published by **tricksntraps** in **T & T Free Cyberpunk Pack 2**.

- Source: https://opengameart.org/content/t-t-free-cyberpunk-pack-2
- Declared license: **CC0 1.0 Universal**
- License deed: https://creativecommons.org/publicdomain/zero/1.0/
- Legal text: https://creativecommons.org/publicdomain/zero/1.0/legalcode.en
- Downloaded and license checked: **2026-09-08**

| Original file | Title | Game use |
|---|---|---|
| welcome_mix_110bpm.ogg | Welcome Mix | Main menu, rooftop, office epilogue |
| night_club_chill_100bpm.ogg | Night Club Chill | Abyss bar, memory black market and filtered auction room |
| strange_experiments_80bpm.ogg | Strange Experiments | Default investigation locations, secret lab, ending B |

CC0 permits copying, modification and commercial redistribution without required
attribution. Credit is retained voluntarily. No endorsement by the author is implied.
This license applies only to these tracks, not other game assets or code.

The downloaded audio is unchanged. `manifest.json` records original URLs, sizes and
SHA-256 hashes; these runtime files are also the retained original source files.
The game applies a Music bus gain (default 18%), a one-second crossfade on track
changes and repeat playback. Repetition is not a claim of a seamless musical loop.

## Chapter one original score

Office Inquiry, Birthday Memory and Backroom Pressure use the first arrangements
composed for NEON MEMORIES with Codex. The piano and string recordings are
from VS Chamber Orchestra Community Edition by Sam Gossner and Simon Dalzell.
Sample editing by Elan Hickler. The recordings are distributed under CC0 1.0.
The original stereo WAV mixes are listed in the manifest. Each game track is a
Vorbis encoding of its approved mix.

Sample library: https://github.com/sgossner/VSCO-2-CE

## Location music

The creators released these recordings under [CC0 1.0](https://creativecommons.org/publicdomain/zero/1.0/). Credits are voluntary.

| Track and source | Creator | Game use | Runtime preparation |
|---|---|---|---|
| [EmptyCity](https://opengameart.org/content/emptycity-background-music) | yd | East district street, over rain | Gain +9 dB, encoded to Ogg Vorbis |
| [Unsolved Investigation](https://opengameart.org/content/unsolved-investigation) | isaiah658 | Old city police outpost | Original OGG |
| [First Light Particles](https://opengameart.org/node/182244) | Yoiyami | Kai's memory space | WAV encoded to Ogg Vorbis |
| [Pondering the Cosmos](https://opengameart.org/content/pondering-the-cosmos) | Ruskerdax | Echo Network HQ | MP3 encoded to Ogg Vorbis |

The three converted recordings have their originals in `docs/audio/sources/`. The auction handover room uses the existing Night Club Chill recording through a 420 Hz low-pass filter at −8 dB.

## Chapter two score

These 13 new arrangements are rendered by [compose_chapter_two.py](../../../tools/compose_chapter_two.py). The instruments include piano, cello, viola and violin samples from [Versilian Studios Chamber Orchestra 2 Community Edition](https://github.com/sgossner/VSCO-2-CE) under CC0 1.0. The [pinned sample list](../../../docs/audio/V0.28/samples.json) records the exact input files. The finished pieces are original project music. CC0 for the source samples does not specify the license of the arrangements.

- Rooms — Bitstorm After Hours, Pipe Current, Last Crate, Rear Gate, Waiting Room, Carbon Room.
- The auction room adds Auction Lock on a separate Music player while the club track continues behind the door.
- Dialogue — Line Open, Desk Margin, Private Channel, Under Seal, Asking Price, Down Ten.
