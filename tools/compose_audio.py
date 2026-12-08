"""Render the original Market Day score and short Foley cues with Python and FFmpeg."""
import math
from array import array
from pathlib import Path
import random
import subprocess
import tempfile
import wave

RATE = 22050
OUTPUT = Path(__file__).resolve().parents[1] / "assets/audio"
BEAT = 60 / 96
SCORE = [(48, 52, 55, 59), (45, 48, 52, 55), (53, 57, 60, 64), (43, 50, 53, 59),
         (48, 52, 55, 62), (50, 53, 57, 60), (43, 50, 55, 59), (48, 52, 55, 60)]
MELODY = [(76, 74, 72), (71, 72, 76), (77, 76, 72), (74, 71, 67),
          (72, 76, 79), (77, 74, 69), (71, 74, 77), (76, 72, 67)]


def note(track, start, pitch, length, level, voice):
    freq = 440 * 2 ** ((pitch - 69) / 12)
    offset = round(start * RATE)
    for i in range(round(length * RATE)):
        t = i / RATE
        phase = math.tau * freq * t
        env = min(1, t / 0.012) * math.exp(-t * (3.8 if voice == "bell" else 5) / length)
        env *= min(1, (length - t) / 0.045)
        sound = math.sin(phase) + 0.22 * math.sin(2 * phase) * math.exp(-7 * t)
        if voice == "bell": sound += 0.21 * math.sin(3.01 * phase) * math.exp(-12 * t)
        track[(offset + i) % len(track)] += sound * level * env


def save(name, track):
    pcm = array("h", (round(28000 * math.tanh(x)) for x in track))
    with tempfile.TemporaryDirectory() as folder:
        wav = Path(folder) / "render.wav"
        with wave.open(str(wav), "wb") as f:
            f.setparams((1, 2, RATE, 0, "NONE", ""))
            f.writeframes(pcm.tobytes())
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", str(wav), "-c:a", "libvorbis",
                        "-q:a", "4", str(OUTPUT / (name + ".ogg"))], check=True)


def compose():
    track = array("f", [0]) * round(32 * BEAT * RATE)
    for bar, chord in enumerate(SCORE):
        start = 4 * bar * BEAT
        for step, pitch in enumerate([chord[0]-12, chord[2]-12]):
            note(track, start + step*2*BEAT, pitch, 0.75, 0.18, "bass")
        for offbeat in [0.5, 1.5, 2.5, 3.5]:
            for i, pitch in enumerate(chord):
                note(track, start + offbeat*BEAT+i*0.012, pitch+12, 0.38, 0.036, "pluck")
        for offset, pitch in zip([0, 1.5, 2.75], MELODY[bar]):
            note(track, start+offset*BEAT, pitch, 0.9, 0.12, "bell")
    save("market_day", track)


CUES = {"pickup":[67,76], "fill":[65,72], "register":[80,87], "coin":[88,91],
        "press":[68], "open":[62,69], "upgrade":[67,71,74], "hire":[65,69,72,77],
        "expansion":[60,67,72,76,79], "mission":[72,76,79], "badge":[67,74,78,83],
        "rare":[79,83,86], "event":[65,72,77], "complete":[76,74,79],
        "reward":[72,79,84], "chicken":[87,79,85], "reputation":[69,73,76],
        "cluck":[81,75], "reaction":[75,72], "offline_reward":[60,67,72,79,84]}


def cues():
    for name, notes in CUES.items():
        spacing = 0.042 if name in ["cluck","chicken","press"] else 0.07
        length = 0.14 if name in ["cluck","press","pickup","fill"] else 0.34
        track = array("f", [0]) * round(RATE*(len(notes)*spacing+length))
        for i, pitch in enumerate(notes): note(track, i*spacing, pitch, length, 0.3, "bell")
        if name in ["fill","cluck","register","chicken"]:
            noise = random.Random(13)
            for i in range(1200): track[i] += noise.uniform(-0.09,0.09)*math.exp(-i/240)
        save(name, track)


if __name__ == "__main__":
    compose()
    cues()
