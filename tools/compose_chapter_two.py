"""Render the second chapter's original instrumental score.

Run with Python 3, NumPy and imageio-ffmpeg. Pass a folder of the pinned VSCO
samples. --fetch downloads only the recordings listed in the score manifest.
Files are rendered entirely offline by default. No audio output device is used.
"""
import argparse
import hashlib
import json
import subprocess
import urllib.parse
import urllib.request
import wave
from functools import lru_cache
from pathlib import Path

import imageio_ffmpeg
import numpy as np


ROOT = Path(__file__).resolve().parents[1]
SAMPLES = ROOT / "docs/audio/V0.28/samples.json"
RATE = 44100
# Chamber palette. Middle C is 60. Each chord is a bass note
# followed by three upper voices, including suspended notes and extensions.
VOICES = {
    "dm": (38, 53, 57, 64), "ds": (38, 55, 57, 62),
    "bb": (34, 53, 57, 62), "bg": (34, 50, 55, 60),
    "fm": (41, 53, 57, 60), "fa": (33, 53, 60, 65),
    "gm": (31, 53, 58, 62), "g6": (43, 58, 62, 64),
    "es": (40, 55, 58, 62), "em": (40, 55, 59, 66),
    "am": (33, 52, 60, 64), "as": (33, 52, 55, 62),
    "a7": (33, 55, 61, 64), "c9": (36, 52, 55, 62),
    "ce": (40, 55, 60, 64), "db": (37, 53, 56, 63),
    "eb": (39, 55, 58, 65), "fs": (42, 57, 61, 68),
    "bm": (35, 54, 62, 66), "ga": (43, 54, 59, 62),
    "d9": (38, 54, 57, 64), "ea": (40, 54, 59, 62),
    "cs": (37, 52, 56, 63), "bs": (35, 54, 57, 64),
}

# First phrase, counterphrase and return. Each cell is half a beat. A dot
# sustains the preceding note. A dash releases it. Repeated notes rearticulate.
PIECES = {
    "bitstorm_after_hours": ("網咖・零點以後", 84, "keys",
        "bm ga d9 ea bm ga fs em ga fs em bs bm ga ea fs", [
        "66 . 69 73 . - 71 .", "- 69 . . 66 . - -", "64 . . 66 69 . 64 .", "62 . . . - - - -",
        "66 69 . 73 . 71 - -", "74 . - 73 . 69 . -", "68 . 69 . . . - 66", "64 . . . - - 62 .",
        "59 . . 62 66 . . .", "61 . 64 . 68 . - -", "67 . 66 . 62 . - 59", "64 . . . - - - -",
        "- 66 69 . 73 . 71 .", "69 . 66 . 62 . . .", "64 . . . 66 . 62 .", "61 . . . - - - -"]),
    "pipe_current": ("下水道・回水", 68, "pipe",
        "dm ds dm eb bb gm es a7 dm ds gm as", [
        "- - 57 . - . 52 .", "50 . . . . . - -", "- - - - 57 . 64 .", "63 . . . - - - -",
        "62 . - - 60 . 57 .", "55 . . . - - - -", "- - 52 . 55 . - -", "49 . . . - - - -",
        "- 57 62 . . . - -", "60 . 57 . - - - -", "58 . . . 55 . . -", "52 . . . - - - -"]),
    "last_crate": ("廢棄倉庫・末班送修", 72, "low",
        "dm dm bb es gm bg a7 ds dm bb gm a7", [
        "50 . . - 53 . . -", "57 . 56 . 57 . - -", "- - 58 . 62 . . .", "55 . . . - - - -",
        "55 . 58 . . . 53 .", "50 . . . - - - -", "- 52 . 55 61 . . .", "62 . . . . . - -",
        "57 . . - 53 . . -", "50 . 53 . 57 . . .", "55 . . . 50 . 46 .", "49 . . . - - - -"]),
    "rear_gate": ("正和後門・刷卡聲", 92, "clock",
        "fs cs bm ga fs em bm cs ga bm em fs bm ga ea cs", [
        "61 . - 64 . - 66 .", "- 64 - 61 . - - -", "62 . . 61 . - 59 .", "54 . . . - - - -",
        "- 61 . 64 . 68 - -", "67 . 66 . 64 . . .", "62 . 66 . 71 . . .", "68 . 64 . - - - -",
        "59 . . 62 . 66 . -", "66 . - - 62 . - -", "64 . 67 . 71 . - -", "68 . 66 . - - - -",
        "- 62 . 61 . - 59 .", "54 . . . 59 . 62 .", "64 . - 62 . 59 . .", "56 . . . - - - -"]),
    "waiting_room": ("轉介站・空椅上的雨衣", 63, "wait",
        "fm ce dm fa bb gm c9 as fm ce gm dm bb gm c9 as", [
        "69 . . 67 65 .", "64 . . . - -", "- 65 69 . 72 .", "69 . . . - -",
        "65 . 62 . 60 .", "58 . . . . .", "60 . 64 . - 67", "64 . . . - -",
        "72 . . 70 69 .", "67 . . . 64 .", "65 . 67 . 70 .", "69 . . . - -",
        "65 . 62 . 60 .", "58 . . 62 . -", "64 . . . 67 .", "62 . . . - -"]),
    "carbon_room": ("市政檔案室・複寫聯", 82, "paper",
        "em bm ga d9 em fs bm ea ga d9 em bs em ga fs bs", [
        "71 - 67 - - 66 64 .", "62 . . . - - 59 -", "66 - 62 - - 59 62 .", "64 . . . - - - -",
        "- 71 67 . 66 - 64 .", "61 . - - 64 . . -", "62 . 66 . 69 . 66 -", "64 . . . - - - -",
        "71 . 67 . 66 . - -", "69 . 66 . - 64 62 .", "59 - 62 - 67 . 66 .", "64 . . . - - - -",
        "- - 71 . 67 . . .", "66 . - 62 . 59 - -", "61 - 64 - 66 . . .", "59 . . . - - - -"]),
    "auction_lock": ("交割後室・封櫃", 100, "lock",
        "dm bb dm es dm bb gm as dm eb bb a7", [
        "- - - - 57 - 57 -", "- - 58 . - - - -", "57 . - - 53 . - -", "- - - - - - - -",
        "62 . - - - - 57 -", "58 . - - - - - -", "- - 55 - 58 . - -", "- - - - - - - -",
        "- 57 - 53 - - - -", "55 . - - - - 58 .", "53 . . . - - - -", "52 . . . - - - -"]),
    "line_open": ("美玲・聽筒的另一邊", 58, "home",
        "fm ce dm bb gm c9 fm fa bb gm c9 as", [
        "69 . 67 . 65 .", "64 . . . - -", "65 . 69 . 62 .", "60 . . . - -",
        "58 . 62 . 65 .", "64 . 60 . - -", "65 . . 67 69 .", "72 . . . . .",
        "70 . . 69 65 .", "67 . 65 . 62 .", "64 . . 67 60 .", "62 . . . - -"]),
    "desk_margin": ("浩然・明天我不做了", 56, "diary",
        "dm bb fm ce gm dm bb as dm fm gm as", [
        "- - - - 69 .", "65 . . . - -", "60 . 65 . 67 .", "64 . . . - -",
        "62 . 65 . 67 .", "69 . . . - -", "70 . 69 . 65 .", "64 . . . - -",
        "62 . . . 57 .", "60 . . . 57 .", "58 . 62 . . .", "57 . . . - -"]),
    "private_channel": ("幽靈・管壁兩聲", 74, "ghost",
        "dm es dm eb bb gm es a7 dm gm bb as", [
        "- - - - - - 50 .", "52 . - - 55 . . -", "53 . 50 . . . - -", "- - 51 . 55 . . .",
        "53 . . 57 . 58 . -", "55 . . . - - - -", "- 52 - 55 - 58 - -", "61 . . . - - - -",
        "62 . . . 57 . . .", "55 . 53 . 50 . . .", "- - 46 . . . 50 .", "52 . . . - - - -"]),
    "under_seal": ("趙明・簽章交還以前", 76, "pen",
        "bm ga em fs bm ga d9 cs bm em ga fs", [
        "- - 62 . 66 . . -", "67 . . . - - 66 .", "64 . 59 . 55 . . .", "56 . . . - - - -",
        "- - 66 . 69 . 71 .", "67 . 66 . - - - -", "62 . . . 64 . 69 .", "68 . . . - - - -",
        "66 . . . 62 . - -", "59 . 62 . 64 . 67 .", "66 . . 62 . - 59 .", "61 . . . - - - -"]),
    "asking_price": ("面具商人・標價", 96, "price",
        "dm es dm a7 bb db gm a7 dm es gm as", [
        "- - - - - - - -", "58 - 55 - - 52 . -", "57 . 53 . 52 - 50 -", "49 . . . - - - -",
        "- - 62 - - 60 57 .", "56 . 53 . - - - -", "55 . 58 . - - 62 -", "61 . - - 55 . - -",
        "62 . . - 57 . 53 .", "55 . . - 58 . 64 .", "- 62 . 58 . 55 - -", "52 . . . - - - -"]),
    "down_ten": ("章末・地下十層", 70, "lower",
        "bm ga ea fs d9 ce gm as dm bb gm as", [
        "66 . 69 . 73 . 71 .", "69 . 67 . 66 . 62 .", "64 . . . 59 . . .", "61 . . . - - - -",
        "62 . . . 66 . 69 .", "67 . . . 64 . 60 .", "62 . 65 . 67 . 70 .", "69 . . . - - - -",
        "65 . . 64 . - 62 .", "60 . 57 . 53 . . .", "50 . . . 53 . 55 .", "52 . . . - - - -"]),
}


def verify_recordings(folder, fetch):
    manifest = json.loads(SAMPLES.read_text(encoding="utf-8"))
    folder.mkdir(exist_ok=True, parents=True)
    sources = {}
    for key, record in manifest["samples"].items():
        path = folder / (key + ".wav")
        if not path.exists() and fetch:
            remote = manifest["source"] + urllib.parse.quote(record["path"])
            with urllib.request.urlopen(remote, timeout=45) as response:
                path.write_bytes(response.read())
        content = path.read_bytes()
        # Compare to the pinned Git tree, including the blob header.
        git_object = ("blob %d\0" % len(content)).encode() + content
        if hashlib.sha1(git_object).hexdigest() != record["sha"]:
            raise ValueError("Mismatched sample " + key)
        if key[0] == "p":
            midi = int(key[1:])
        else:
            # The section files call middle C C3, the soloist calls it C4.
            midi = (int(key[2]) + (1 if key[0] == "v" else 2)) * 12
            midi += "C D EF G A B".index(key[1])
        sources.setdefault(key[0], {})[midi] = path
    return sources


@lru_cache(maxsize=32)
def read_sample(path):
    with wave.open(str(path), "rb") as src:
        if src.getframerate() != RATE:
            raise ValueError("Unexpected sample rate")
        frames = src.readframes(min(RATE * 8, src.getnframes()))
        if src.getsampwidth() == 3:
            b = np.frombuffer(frames, np.uint8).reshape(-1, 3)
            pcm = (b[:, 2].view("i1").astype("f") * 65536 + b[:, 1].astype("f") * 256 + b[:, 0]) / (2**23)
        elif src.getsampwidth() == 2:
            pcm = np.frombuffer(frames, "<i2").astype("f") / 32768
        else:
            raise ValueError("Unknown PCM")
        pcm = pcm.reshape(-1, src.getnchannels())
    # Keep the natural hammer/bow attacks, trim only the lead-in.
    env = np.max(abs(pcm), axis=1)
    onset = max(0, np.argmax(env > env.max() * .037) - 550)
    pcm = pcm[onset:]
    windows = pcm[:len(pcm) // 2205 * 2205].reshape(-1, 2205, pcm.shape[1])
    reference = np.sqrt(np.max(np.mean(windows**2, axis=(1, 2))))
    return (pcm / reference).astype("f")


def synth(voice, hz, sec, rng):
    t = np.arange(round(sec * RATE)) / RATE
    phase = 2 * np.pi * hz * t
    if voice == "bass":
        note = (.72 * np.sin(phase) + .16 * np.sin(phase * 2) +
                .08 * np.sin(phase * 3.006)) * np.exp(-1.8 * t)
    elif voice == "tick":
        note = (np.sin(phase) + .42 * np.sin(2.72 * phase) +
                rng.normal(0, .25, len(t))) * np.exp(-t * 31)
    elif voice == "wheel":
        note = np.sin(phase * (1 + .22 * np.exp(-12 * t))) * np.exp(-t * 9)
        note += rng.normal(0, .24, len(t)) * np.exp(-t * 28)
    elif voice == "chime":
        note = (np.sin(phase) + .31 * np.sin(2.015 * phase) +
                .12 * np.sin(3.84 * phase)) * np.exp(-t * 2.25)
    return np.column_stack((note, note))

class Cue:
    def __init__(self, parts, name, seed):
        self.samples = parts
        self.title, self.bpm, self.style, changes, part = PIECES[name]
        self.changes = changes.split()
        self.part = [bar.split() for bar in part]
        self.meter = len(self.part[0]) / 2
        self.beat = 60 / self.bpm
        count = len(self.part)
        if len(self.changes) != count or any(len(bar) != 2 * self.meter for bar in self.part):
            raise ValueError("Uneven meter: " + name)
        self.track = np.zeros((round(count * self.meter * self.beat * RATE), 2), "f")
        self.rng = np.random.default_rng(seed)
        self.start = 0

    def play(self, voice, offset, pitch, beats, gain, pan=0):
        duration = self.beat * beats
        if voice in self.samples:
            pool = self.samples[voice]
            anchor = min(pool, key=lambda key: abs(pitch - key))
            rate = 2 ** ((pitch - anchor) / 12)
            src = read_sample(pool[anchor])
            position = np.arange(min(int(duration * RATE), int((len(src) - 1) / rate))) * rate
            i = position.astype(np.int32)
            frac = (position - i).astype("f")[:, None]
            samples = src[i] * (1-frac) + src[i+1] * frac
        else:
            samples = synth(voice, 440 * 2**((pitch - 69) / 12), duration, self.rng)
        size = len(samples)
        soft = voice in ("v", "a", "c", "t")
        attack = .11 if soft else (.022 if voice == "bass" else .0025)
        release = .35 if voice == "p" else (.22 if soft else .04)
        rise = min(size // 3, round(RATE * attack))
        fall = min(size // 2, round(RATE * release))
        samples[:rise] *= np.linspace(0, 1, rise)[:, None]**1.3
        samples[-fall:] *= np.linspace(1, 0, fall)[:, None]**1.5
        if soft:
            samples *= (.8 + .2*np.sin(np.linspace(0, np.pi, size)))[:, None]
        samples *= gain * self.rng.uniform(.93, 1.04) * np.sqrt([1-pan, 1+pan])
        # Tails crossing the end belong at the beginning of the next phrase.
        onset = round(((self.start + offset) * self.beat + self.rng.uniform(-.006, .011)) * RATE)
        at = onset % len(self.track)
        block = min(size, len(self.track) - at)
        self.track[at:at+block] += samples[:block]
        if block < size:
            self.track[:size-block] += samples[block:]

    def lead(self, n):
        style = self.style
        bar = self.part[n]
        for i, key in enumerate(bar):
            if key in (".", "-"):
                continue
            span = 1
            while i + span < len(bar) and bar[i + span] == ".":
                span += 1
            voice, pan, gain = "p", -.14, .79
            if style in ("ghost", "low"):
                voice, pan, gain = ("c", .21, .42) if n % 4 in [0, 1] else ("p", -.15, .59)
            if style in ("home", "diary", "wait", "lower") and 4 <= n < 8:
                voice, pan, gain = ("v", .28, .35) if style == "home" else ("a", -.26, .41)
            if style == "lock":
                voice, pan, gain = "s", -.35, .28
            if style in ("price", "clock", "paper") and span == 1:
                voice, gain = ("z", .45) if n % 2 else ("p", .52)
            tail = .86 if voice == "p" else .12
            self.play(voice, i * .5, int(key), span / 2 + tail, gain, pan)

    def accompany(self, n):
        low, third, mid, high = VOICES[self.changes[n]]
        s, m = self.style, self.meter
        b = n % 4
        play = self.play
        if s == "diary" and n == 0:
            return
        if s == "keys":
            play("z", 0, low+12, 1.3, .62, -.25)
            play("bass", 0, low, 1.5, .35)
            play("p", 1.48, third, 1.8, .42, .22)
            play("p", 1.52, mid, 1.3, .27, .26)
            play("z", 2.76, high-12, .85, .29, -.3)
            if b in (1, 2):
                play("a", .68, high, 3.28, .19, .31)
                play("chime", 3.5, high+12, .7, .16, -.35)
        if s in ("wait", "diary", "home", "lower", "pen"):
            if n % 4 != 3 or s != "pen":
                play("p", .04, low+12 if s == "wait" else low, m+.42, .56, -.28)
            if s in ("diary", "pen"):
                play("c", .32 if s == "diary" else .05, low+12, m-.12, .29, .23)
            if s == "home" and b in (1, 2):
                play("c", -.1, low+12, m+.2, .27, .2)
            if s == "wait" and b == 0:
                play("chime", 1.45, high+12, 1.5, .22, .48)
            if s == "lower":
                play("c", .03, low+12, m+.32, .31, .3)
                play("t", .14, mid, m-.18, .15 if n < 8 else .06, -.3)
                if n < 8:
                    play("bass", 2, low, 1.8, .37)
            if b != 3 or n == 3:
                play("p", 1.01 if s != "pen" else 1.52, third, m-1, .34, -.13)
                play("p", 2.04 if s != "pen" else 1.57, mid, m-.94, .31, .23)
            if 4 <= n < 8 or s == "wait" and n >= 8:
                play("a", .26, high, m, .19, .31)
            if s == "pen" and 3 < n < 10:
                play("t", 1, high, 2.3, .16, .29)
        if s in ("pipe", "ghost"):
            if s == "ghost" and b == 0:
                play("wheel", .05, 53, .7, .69, -.45)
                play("wheel", .48, 50, .75, .63, .39)
                play("tick", .48, 79, .4, .25, .38)
            if s == "pipe" or n != 0:
                play("bass", .25, low, 3.2, .51)
                play("a", .4, third, 3.53, .22, -.32)
                if b % 2 == 0:
                    play("chime", 2.66, high+12, 1.52, .21, -.54)
                    play("chime", 3.16, high+12, 1.11, .086, .54)
                else:
                    play("t", 1, mid+7, 2.2, .12, .37)
        if s in ("low", "price", "paper", "clock", "lock"):
            accents = {
                "clock": [0, .75, 1.5, 2, 3.25], "low": [0, 2.5],
                "price": [0, .5, 1.5, 2.25, 3, 3.5],
                "paper": [0, 1.5, 2.5], "lock": [0, .5, 2.5],
            }[s]
            if s == "price" and n == 0:
                for beat, tone, length in ((1, 50, .27), (1.47, 50, .3), (2.4, 45, 1.24)):
                    play("wheel", beat, tone, length, .94)
                    play("tick", beat, 78, .24, .38, -.3)
                    play("bass", beat, tone-12, length, .48)
                return
            for j, offset in enumerate(accents):
                if b == 3 and j > 0:
                    break
                if s == "clock":
                    play("tick", offset, 65 + j % 3, .34, .26, (-1)**j*.32)
                if s == "paper":
                    play("z", offset, (low+12, third, mid)[j], 1.3, .38, -.27)
                    play("tick", offset+.09, 76+j, .33, .12, .47)
                if s == "lock":
                    play("wheel", offset, 51-j*2, .54, .45, -.42 + j*.4)
                    play("tick", offset+.07, 91-j, .46, .32)
                else:
                    play("s", offset, low+12 if j % 2 == 0 else third, .58, .25, .33)
            if s != "lock":
                play("p", 0, low, 2.35, .49, -.2)
            if s == "lock":
                if b == 2:
                    play("bass", 2.82, 33, 1.25, .7)
                return
            if s in ("low", "price", "clock"):
                play("t", .33, mid, 3.46, .24 if b == 2 else .105, -.25)
                play("bass", .03, low, 1.39, .39)
            if s in ("low", "paper") and b in (1, 3):
                play("a", .15, mid, 3.76, .2, .25)

    def render(self):
        for n in range(len(self.part)):
            self.start = n * self.meter
            self.accompany(n)
            self.lead(n)
        wet = self.track.copy()
        for delay, amount in [(37, .18), (67, .116), (101, .08), (149, .058),
                              (201, .046), (307, .031), (359, .02)]:
            wet += np.roll(self.track[:, ::-1], round(RATE * delay / 1000), axis=0) * amount
        wet -= wet.mean(axis=0)
        wet *= .115 / np.sqrt(np.mean(wet**2))
        mix = .77 * np.tanh(wet / .77)
        # Leave room for a lossy decoder at the wrap, even on the first metallic hit.
        edge = round(.012 * RATE)
        taper = np.sin(np.linspace(0, np.pi / 2, edge))[:, None] ** 2
        mix[:edge] *= taper
        mix[-edge:] *= taper[::-1]
        return mix.astype("<f4")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("samples", type=Path)
    parser.add_argument("--fetch", action="store_true")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--only", nargs="*")
    args = parser.parse_args()
    args.out.mkdir(exist_ok=True, parents=True)
    samples = verify_recordings(args.samples, args.fetch)
    for index, name in enumerate(PIECES):
        if args.only and name not in args.only:
            continue
        cue = Cue(samples, name, 2800+index)
        pcm = cue.render()
        args_ffmpeg = [imageio_ffmpeg.get_ffmpeg_exe(), "-v", "error", "-y",
                       "-f", "f32le", "-ar", str(RATE), "-ac", "2", "-i", "-",
                       "-c:a", "libvorbis", "-q:a", "5", "-metadata", f"title={cue.title}",
                       str(args.out / (name + ".ogg"))]
        subprocess.run(args_ffmpeg, input=pcm.tobytes(), check=True)
        print(name, round(len(pcm) / RATE, 2), "s", flush=True)


if __name__ == "__main__":
    main()
