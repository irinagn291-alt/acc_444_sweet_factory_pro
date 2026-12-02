"""Render Sweet Factory's original, offline PCM cues with a fixed score."""

from math import exp, pi, sin
from pathlib import Path
import struct
import wave

RATE = 22050
ROOT = Path(__file__).resolve().parents[1] / "Resources" / "WorkshopAudio"


def render(name, duration, score, seamless=False):
    samples = [0.0] * round(duration * RATE)
    for start, pitch, seconds, gain, brightness in score:
        frequency = 440 * 2 ** ((pitch - 69) / 12)
        for index in range(round(seconds * RATE)):
            time = index / RATE
            phase = 2 * pi * frequency * time
            attack = min(1, time / 0.012)
            release = min(1, (seconds - time) / min(0.08, seconds / 2))
            note = sin(phase) + brightness * sin(phase * 2.01) + 0.08 * sin(phase * 3.19)
            offset = round(start * RATE) + index
            if seamless or offset < len(samples):
                samples[offset % len(samples)] += gain * note * attack * release * exp(-4 * time / seconds)
    if seamless:
        edge_samples = round(0.012 * RATE)
        for index in range(edge_samples):
            # Ease to digital zero on both sides of the player loop boundary.
            gain = sin(pi * index / (2 * edge_samples)) ** 2
            samples[index] *= gain
            samples[-1 - index] *= gain
    peak = max(map(abs, samples))
    assert 0.01 < peak < 0.8, (name, peak)
    with wave.open(str(ROOT / f"{name}.wav"), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(b"".join(struct.pack("<h", round(value * 32767)) for value in samples))


ROOT.mkdir(parents=True, exist_ok=True)
render("belt", 0.14, [(0, 51, 0.14, 0.21, 0.54), (0.023, 69, 0.06, 0.12, 0.16)])
render("pack", 0.24, [(0, 67, 0.19, 0.16, 0.38), (0.058, 76, 0.18, 0.11, 0.28)])
render("reject", 0.31, [(0, 57, 0.18, 0.17, 0.59), (0.09, 52, 0.21, 0.18, 0.42)])
render("jam", 0.34, [(0, 49, 0.15, 0.17, 0.58), (0.145, 49, 0.18, 0.15, 0.58)])
render("ship", 0.78, [(index * 0.09, pitch, 0.48, 0.16, 0.24)
                     for index, pitch in enumerate((65, 69, 72, 77))])
score = []
for bar, (bass, chord) in enumerate(((53, (65, 69, 72)), (50, (65, 69, 74)),
                                      (55, (67, 70, 74)), (48, (64, 67, 72)))):
    offset = bar * 3
    for beat in (0, 1.5):
        score.append((offset + beat, bass, 1.12, 0.041, 0.14))
    for beat, voice in ((0.375, 0), (0.75, 1), (1.125, 2), (1.875, 1), (2.25, 2), (2.625, 0)):
        score.append((offset + beat, chord[voice], 0.68, 0.046, 0.24))
render("workshop", 12, score, seamless=True)
