"""Rebuild the eight CC0 environment sounds, or mix previews from existing WAV files."""
import argparse
import hashlib
import json
import wave
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "assets/audio/atmosphere"


def write_wave(path, samples, rate):
    import numpy as np

    with wave.open(str(path), "wb") as output:
        output.setparams((samples.shape[1], 2, rate, 0, "NONE", "NONE"))
        output.writeframes((np.clip(samples, -1, 1) * 32767).astype("<i2").tobytes())


def build(name, source, url, author, *, seconds=None, loop=False, smooth=1, echoes=0):
    import numpy as np
    import soundfile as sf

    x, rate = sf.read(ROOT / source, always_2d=True)
    if seconds:
        x = x[:int(seconds * rate)]
    if smooth > 1:
        x = np.stack([np.convolve(c, np.ones(smooth) / smooth, "same") for c in x.T], axis=1)
    if loop:
        # Overlap the end and beginning; boundary now follows adjacent source samples.
        n = min(int(rate * 1.5), len(x) // 4)
        ramp = np.linspace(0, 1, n)[:, None]
        overlap = x[-n:] * (1 - ramp) + x[:n] * ramp
        x = np.concatenate((x[n:-n], overlap))
    else:
        n = min(int(rate * 0.02), len(x) // 4)
        x[:n] *= np.linspace(0, 1, n)[:, None]
        x[-n:] *= np.linspace(1, 0, n)[:, None]
        if echoes:
            dry = x.copy()
            delay = int(rate * 0.19)
            x = np.pad(x, ((0, delay * echoes), (0, 0)))
            for i in range(1, echoes + 1):
                x[delay * i:delay * i + len(dry)] += dry * (0.35 ** i)
    # Consistent source RMS with peak headroom; runtime bus supplies listening gain.
    rms = np.sqrt(np.mean(x * x))
    x *= min(0.12 / max(rms, 1e-9), 0.7 / max(np.abs(x).max(), 1e-9))
    path = OUT / (name + ".wav")
    write_wave(path, x, rate)
    decoded, _ = sf.read(path, always_2d=True)
    return dict(runtime=path.relative_to(ROOT).as_posix(), source=source,
                source_url=url, author=author, license="CC0-1.0",
                sha256=hashlib.sha256(path.read_bytes()).hexdigest(),
                source_sha256=hashlib.sha256((ROOT / source).read_bytes()).hexdigest(),
                seconds=round(len(x)/rate, 3), peak=float(np.abs(decoded).max()),
                rms=float(np.sqrt(np.mean(decoded**2))), loop=loop,
                edits=dict(trim_seconds=seconds, smoothing_samples=smooth, echoes=echoes,
                           overlap_seconds=1.5 if loop else 0))


def build_runtime():
    OUT.mkdir(parents=True, exist_ok=True)
    rain_url = "https://opengameart.org/content/rain-ambient-not-loopable-2-versions-available"
    kenney_url = "https://kenney.nl/assets/sci-fi-sounds"
    interface_url = "https://kenney.nl/assets/interface-sounds"
    records = [
        build("rain_street", "assets/audio/source/ambience/rain_original.ogg", rain_url, "Ove Melaa", seconds=30, loop=True),
        build("rain_window", "assets/audio/source/ambience/rain_original.ogg", rain_url, "Ove Melaa", seconds=30, loop=True, smooth=31),
        build("equipment_room", "assets/audio/source/ambience/spaceEngineLow_000.ogg", kenney_url, "Kenney", loop=True, smooth=15),
        build("erosion_stable", "assets/audio/source/sfx/select_003.ogg", interface_url, "Kenney", smooth=5),
        build("erosion_gap", "assets/audio/source/ambience/computerNoise_000.ogg", kenney_url, "Kenney", seconds=0.7, smooth=9),
        build("erosion_distance", "assets/audio/source/ambience/computerNoise_000.ogg", kenney_url, "Kenney", seconds=0.45, smooth=17),
        build("erosion_critical", "assets/audio/source/ambience/computerNoise_000.ogg", kenney_url, "Kenney", seconds=0.7, smooth=25, echoes=1),
        build("erosion_echo", "assets/audio/source/ambience/computerNoise_000.ogg", kenney_url, "Kenney", seconds=0.7, smooth=17, echoes=3),
    ]
    manifest = json.dumps(records, indent=2)
    (OUT / "manifest.json").write_text(manifest + "\n", encoding="utf-8")
    print(manifest)


def build_previews():
    import numpy as np
    import soundfile as sf

    preview = ROOT / "docs/audio/local"
    preview.mkdir(parents=True, exist_ok=True)
    rate = 44100
    frames = rate * 12

    def excerpt(path, start=0):
        data, source_rate = sf.read(path, always_2d=True)
        data = data[int(start * source_rate):]
        if data.shape[1] == 1:
            data = np.repeat(data, 2, axis=1)
        times = np.arange(frames) * source_rate / rate
        times %= len(data)
        return np.stack([np.interp(times, np.arange(len(data)), c) for c in data.T], axis=1)

    music = excerpt(ROOT / "assets/audio/bgm/strange_experiments_80bpm.ogg", 25) * 0.18
    for name in ["rain_window", "equipment_room"]:
        mixed = music + excerpt(OUT / (name + ".wav")) * 0.1
        write_wave(preview / (name + "_mix.wav"), mixed, rate)
    sequence = np.zeros((frames, 2))
    for i, name in enumerate(["stable", "gap", "distance", "critical", "echo"]):
        data, source_rate = sf.read(OUT / ("erosion_" + name + ".wav"), always_2d=True)
        sample = excerpt(OUT / ("erosion_" + name + ".wav"))[:int(len(data)*rate/source_rate)]
        offset = i * 2 * rate
        sequence[offset:offset+len(sample)] += sample * 10 ** (-14 / 20)
    write_wave(preview / "erosion_comparison.wav", sequence, rate)
    (preview / "index.html").write_text('''<!doctype html><meta charset="utf-8"><title>NEON MEMORIES V0.8 音訊試聽</title>
<style>body{background:#101720;color:#dee9ef;font:18px system-ui;max-width:760px;margin:48px auto;padding:0 24px}audio{width:100%}section{margin:32px 0}p{line-height:1.7}a{color:#70dbda}</style>
<h1>NEON MEMORIES V0.8</h1><p>音訊試聽。以下使用遊戲預設音量；播放器只在按下播放後發聲。這是離線混音樣本，不是遊玩錄音。</p>
<section><h2>辦公室：窗外雨聲與調查音樂</h2><audio controls preload="none" src="rain_window_mix.wav"></audio></section>
<section><h2>實驗室：設備低鳴與調查音樂</h2><audio controls preload="none" src="equipment_room_mix.wav"></audio></section>
<section><h2>侵蝕提示比較</h2><p>0 秒：穩定；2 秒：記憶缺漏；4 秒：關係疏離；6 秒：臨界未接入；8 秒：臨界且允許迴響接入。遊戲只在侵蝕實際增加時播放一次，不會持續重播。</p><audio controls preload="none" src="erosion_comparison.wav"></audio></section>
<p>結局沿用既有配樂：A 主題曲，B 調查曲，C 淡出留白。音量可在遊戲選單調整。素材來源與修改紀錄見 <a href="../../../assets/audio/atmosphere/LICENSE.md">授權文件</a>。</p>
''', encoding="utf-8")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--preview", action="store_true",
                        help="Only write three mixes and the listening page in docs/audio/local.")
    if parser.parse_args(argv).preview:
        build_previews()
    else:
        build_runtime()


if __name__ == "__main__":
    main()
