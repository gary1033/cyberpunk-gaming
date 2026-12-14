"""Render the warehouse pump heard at the market and in the archive. No sample input."""
from array import array
from math import exp, pi, sin
from pathlib import Path
from random import Random
import subprocess
import sys
import wave

import imageio_ffmpeg


ROOT = Path(__file__).resolve().parents[1]
RATE = 44100
SOURCE = ROOT / "docs/audio/V0.28/market_sample_preview.wav"
TARGET = ROOT / "assets/audio/sfx/market_sample_preview.ogg"


def render() -> bytes:
    noise = Random(2806)
    mono = [0.0] * round(1.96 * RATE)
    for onset, duration, level in ((0.09, 0.16, 0.89), (0.45, 0.16, 0.82), (0.84, 0.73, 1.0)):
        start = round(onset * RATE)
        air = 0.0
        for i in range(round((duration + 0.28) * RATE)):
            t = i / RATE
            # Metal contact followed by the motor losing a little speed under load.
            air += 0.22 * (noise.uniform(-1, 1) - air)
            contact = exp(-34 * t) * (0.43 * air + 0.21 * sin(2 * pi * 1536 * t))
            phase = 2 * pi * (121 * t + 0.37 * (1 - exp(-18 * t)) - 3.6 * t * t)
            motor = 0.37 * sin(phase) + 0.29 * sin(2 * phase) + 0.14 * sin(4.06 * phase)
            ring = 0.16 * sin(2 * pi * 867 * t) * exp(-14 * t)
            release = exp(-26 * max(0.0, t - duration))
            mono[start + i] += level * min(1.0, t / 0.003) * (contact + ring + release * (motor + 0.19 * air))
    peak = max(map(abs, mono))
    pcm = array("h", (round(20675 * value / peak) for value in mono))
    if sys.byteorder != "little":
        pcm.byteswap()
    return pcm.tobytes()


if __name__ == "__main__":
    SOURCE.parent.mkdir(parents=True, exist_ok=True)
    with wave.open(str(SOURCE), "wb") as output:
        output.setparams((1, 2, RATE, 0, "NONE", "NONE"))
        output.writeframes(render())
    subprocess.run([imageio_ffmpeg.get_ffmpeg_exe(), "-loglevel", "error", "-y", "-i", str(SOURCE),
                    "-map_metadata", "-1", "-fflags", "+bitexact", "-c:a", "libvorbis",
                    "-q:a", "5", str(TARGET)], check=True)
