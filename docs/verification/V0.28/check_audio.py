"""Decode the delivered audio to memory. No player, device or network is used."""
import json
from pathlib import Path
import subprocess
import sys

import numpy as np
import imageio_ffmpeg

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
sys.path.insert(0, str(ROOT / "tools"))
from compose_chapter_two import PIECES, RATE


def decode(file, channels):
    data = subprocess.check_output([imageio_ffmpeg.get_ffmpeg_exe(), "-v", "error", "-i", str(file),
                                    "-ar", str(RATE), "-ac", str(channels), "-f", "f32le", "-"])
    return np.frombuffer(data, "<f4").reshape(-1, channels)


def dbfs(value):
    return round(float(20 * np.log10(value)), 2)


def check_score():
    metrics = []
    for name, (_, bpm, _, _, lead) in PIECES.items():
        path = ROOT / "assets/audio/bgm" / (name + ".ogg")
        data = decode(path, 2)
        seconds = len(data) / RATE
        target = len(lead[0].split()) * 0.5 * len(lead) * 60 / bpm
        assert abs(seconds - target) < 0.05, name
        peak = float(abs(data).max())
        rms = float(np.sqrt((data ** 2).mean()))
        edge = float(np.max(abs(data[0] - data[-1])))
        assert np.isfinite(data).all() and 0.025 < rms < 0.2 and peak < 0.985 and edge < 0.09, name
        metrics.append(dict(file=path.name, seconds=round(seconds, 3), rms_dbfs=dbfs(rms),
                            peak_dbfs=dbfs(peak), seam_delta=round(edge, 5)))
    assert len(metrics) == 13
    return metrics


def check_pump():
    path = ROOT / "assets/audio/sfx/market_sample_preview.ogg"
    samples = decode(path, 1).ravel()
    block = RATE // 100
    levels = np.sqrt((samples[:len(samples) // block * block].reshape(-1, block) ** 2).mean(axis=1))
    # Measure above 20 percent of the loudest 10 ms block, allowing for the decay of each hit.
    transitions = np.diff(np.pad((levels > 0.2 * levels.max()).astype(int), (1, 1)))
    starts, ends = np.flatnonzero(transitions == 1), np.flatnonzero(transitions == -1)
    durations = ends - starts
    assert len(starts) == 3 and max(abs(starts - [9, 45, 84])) < 3
    assert abs(durations[0] - durations[1]) <= 3 and durations[2] > 3 * max(durations[:2])
    assert np.isfinite(samples).all() and max(abs(samples)) < 0.985
    return dict(file=path.name, seconds=round(len(samples) / RATE, 3), peak_dbfs=dbfs(np.max(abs(samples))),
                starts_ms=(starts * 10).tolist(), durations_ms=(durations * 10).tolist())


if __name__ == "__main__":
    for filename, data in [("score-checks.json", check_score()), ("pump-checks.json", check_pump())]:
        (HERE / filename).write_text(json.dumps(data, indent=2) + "\n", encoding="utf-8", newline="\n")
        print("PASS", filename)
