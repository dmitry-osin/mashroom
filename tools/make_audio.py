"""Synthesizes the game's sound effects and looping forest ambience (WAV)."""
from pathlib import Path
import math
import random
import struct
import wave

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets" / "audio"
OUT.mkdir(parents=True, exist_ok=True)
RATE = 22050


def write_wav(name: str, samples: list[float], peak: float = 0.85) -> None:
    max_val = max(1e-9, max(abs(s) for s in samples))
    scale = peak / max_val
    data = bytearray()
    for s in samples:
        v = int(max(-1.0, min(1.0, s * scale)) * 32767)
        data += struct.pack("<h", v)
    path = OUT / name
    with wave.open(str(path), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(bytes(data))
    print("wrote", path.name, f"{len(samples) / RATE:.2f}s")


def env_ar(t: float, dur: float, a: float = 0.01, r: float = 0.05) -> float:
    if t < a:
        return t / a
    if t > dur - r:
        return max(0.0, (dur - t) / r)
    return 1.0


def tone(freq: float, dur: float, shape: str = "sine", attack: float = 0.01, release: float = 0.05, vibrato: float = 0.0) -> list[float]:
    n = int(dur * RATE)
    out = []
    for i in range(n):
        t = i / RATE
        f = freq * (1.0 + vibrato * math.sin(math.tau * 5.0 * t))
        p = math.tau * f * t
        if shape == "triangle":
            v = (2.0 / math.pi) * math.asin(math.sin(p))
        elif shape == "square":
            v = 1.0 if math.sin(p) >= 0 else -1.0
        elif shape == "soft":
            v = math.sin(p) + 0.25 * math.sin(2.0 * p)
        else:
            v = math.sin(p)
        out.append(v * env_ar(t, dur, attack, release))
    return out


def mix_at(base: list[float], add: list[float], start: float, gain: float = 1.0) -> None:
    idx = int(start * RATE)
    need = idx + len(add)
    if need > len(base):
        base.extend([0.0] * (need - len(base)))
    for i, s in enumerate(add):
        base[idx + i] += s * gain


def fade_edges(samples: list[float], fade: float = 0.03) -> list[float]:
    n = int(fade * RATE)
    for i in range(min(n, len(samples))):
        k = i / n
        samples[i] *= k
        samples[-1 - i] *= k
    return samples


def make_sfx() -> None:
    # UI click
    s = tone(880, 0.055, "triangle", 0.004, 0.035)
    write_wav("click.wav", fade_edges(s, 0.005), 0.55)

    # Hidden in bush / leaf pop
    s = tone(520, 0.09, "sine", 0.005, 0.08, 0.02)
    write_wav("hide.wav", fade_edges(s, 0.01), 0.45)

    # Rustle in bush: filtered noise burst
    random.seed(11)
    dur = 0.22
    n = int(dur * RATE)
    raw = [random.uniform(-1.0, 1.0) for _ in range(n)]
    smooth = []
    prev = 0.0
    for v in raw:
        prev = prev * 0.72 + v * 0.28
        smooth.append(prev)
    for i in range(n):
        t = i / RATE
        smooth[i] *= math.sin(math.pi * t / dur) ** 1.4
    write_wav("rustle.wav", smooth, 0.35)

    # Suspicious "hmm?" two-note rising question
    s: list[float] = []
    mix_at(s, tone(440, 0.14, "triangle", 0.01, 0.06), 0.0, 0.8)
    mix_at(s, tone(660, 0.2, "triangle", 0.01, 0.12, 0.01), 0.11, 0.85)
    write_wav("suspect.wav", fade_edges(s, 0.02), 0.55)

    # Alert: short urgent two-tone "эй!"
    s = []
    mix_at(s, tone(740, 0.13, "square", 0.005, 0.05), 0.0, 0.45)
    mix_at(s, tone(990, 0.2, "square", 0.005, 0.12), 0.12, 0.5)
    mix_at(s, tone(990, 0.2, "sine", 0.005, 0.12), 0.12, 0.5)
    write_wav("alert.wav", fade_edges(s, 0.015), 0.7)

    # Caught: descending sad slide
    n = int(0.75 * RATE)
    s = []
    phase = 0.0
    for i in range(n):
        t = i / RATE
        f = 520.0 * (1.0 - 0.62 * (t / 0.75))
        phase += math.tau * f / RATE
        v = math.sin(phase) * 0.65 + 0.25 * (2.0 / math.pi) * math.asin(math.sin(phase * 2.0))
        s.append(v * env_ar(t, 0.75, 0.01, 0.25))
    write_wav("caught.wav", fade_edges(s, 0.02), 0.65)

    # Win: bright rising arpeggio
    s = []
    for i, f in enumerate([523.25, 659.25, 783.99, 1046.5, 1318.5]):
        mix_at(s, tone(f, 0.45 if i == 4 else 0.22, "soft", 0.01, 0.2 if i == 4 else 0.08), i * 0.11, 0.75)
        mix_at(s, tone(f * 0.5, 0.3, "sine", 0.01, 0.15), i * 0.11, 0.3)
    write_wav("win.wav", fade_edges(s, 0.03), 0.7)

    # Start game: soft chime
    s = []
    mix_at(s, tone(392.0, 0.25, "soft", 0.01, 0.15), 0.0, 0.7)
    mix_at(s, tone(587.33, 0.4, "soft", 0.01, 0.25), 0.09, 0.7)
    write_wav("start.wav", fade_edges(s, 0.03), 0.55)

    # Friend rescued: cheerful rising sparkle
    s = []
    for i, f in enumerate([659.25, 783.99, 1046.5]):
        mix_at(s, tone(f, 0.3 if i == 2 else 0.16, "soft", 0.008, 0.16 if i == 2 else 0.06), i * 0.085, 0.75)
    mix_at(s, tone(1318.5, 0.35, "sine", 0.01, 0.22), 0.17, 0.35)
    write_wav("rescue.wav", fade_edges(s, 0.025), 0.62)

    # Wild mushroom picked by a picker: short pop
    s = []
    mix_at(s, tone(660.0, 0.07, "sine", 0.003, 0.04), 0.0, 0.8)
    mix_at(s, tone(990.0, 0.11, "triangle", 0.003, 0.07), 0.045, 0.8)
    write_wav("pickup.wav", fade_edges(s, 0.008), 0.5)

    # Spore smoke puff: airy whoosh
    random.seed(23)
    dur = 0.5
    n = int(dur * RATE)
    raw = [random.uniform(-1.0, 1.0) for _ in range(n)]
    puff = []
    prev = 0.0
    for i in range(n):
        t = i / RATE
        prev = prev * 0.82 + raw[i] * 0.18
        env = (t / 0.05) if t < 0.05 else max(0.0, 1.0 - (t - 0.05) / (dur - 0.05)) ** 1.6
        puff.append(prev * env)
    for i in range(n):
        t = i / RATE
        f = 170.0 * (1.0 - 0.5 * t / dur)
        puff[i] += 0.45 * math.sin(math.tau * f * t) * math.exp(-t * 9.0)
    write_wav("spore.wav", fade_edges(puff, 0.02), 0.55)

    # Sunset timeout: gentle descending three-note sigh
    s = []
    for i, f in enumerate([440.0, 349.23, 293.66]):
        mix_at(s, tone(f, 0.35 if i == 2 else 0.24, "triangle", 0.02, 0.18 if i == 2 else 0.08), i * 0.18, 0.7)
    write_wav("fail.wav", fade_edges(s, 0.03), 0.55)


def make_ambience() -> None:
    """16-second seamless-feeling forest ambience: soft pad, wind and birds."""
    dur = 16.0
    n = int(dur * RATE)
    random.seed(4)

    # Low wind: smoothed noise with slow modulation, crossfaded loop ends.
    raw = [random.uniform(-1.0, 1.0) for _ in range(n)]
    wind = []
    prev1 = 0.0
    prev2 = 0.0
    for i, v in enumerate(raw):
        prev1 = prev1 * 0.985 + v * 0.015
        prev2 = prev2 * 0.96 + prev1 * 0.04
        wind.append(prev2)
    # Circular crossfade at the loop seam.
    xf = int(0.8 * RATE)
    for i in range(xf):
        a = i / xf
        wind[i] = wind[i] * a + wind[-xf + i] * (1.0 - a)
    wind = wind[:-xf]
    n_loop = len(wind)
    wind_gain = max(1e-9, max(abs(x) for x in wind))
    wind = [w / wind_gain for w in wind]
    for i in range(n_loop):
        t = i / RATE
        mod = 0.55 + 0.45 * math.sin(math.tau * 0.0625 * t) * math.sin(math.tau * 0.03125 * t + 1.1)
        wind[i] *= 0.16 * mod

    # Gentle pad chords that fade in and out; all frequencies end near zero at loop boundary.
    pad = [0.0] * n_loop
    chord_notes = [
        (110.0, 164.81, 220.0, 261.63),
        (98.0, 146.83, 196.0, 246.94),
        (130.81, 196.0, 261.63, 329.63),
        (87.31, 130.81, 174.61, 220.0),
    ]
    seg = dur / len(chord_notes)
    for ci, chord in enumerate(chord_notes):
        start = ci * seg
        for fi, freq in enumerate(chord):
            for i in range(int(seg * RATE)):
                # slight overlap between chords
                idx = int(start * RATE) + i
                if idx >= n_loop:
                    continue
                t = i / RATE
                local = t / seg
                fade = math.sin(math.pi * local) ** 1.5
                wob = 1.0 + 0.15 * math.sin(math.tau * 0.25 * t + fi)
                v = math.sin(math.tau * freq * t) + 0.3 * math.sin(math.tau * freq * 2 * t)
                pad[idx] += v * fade * wob * (0.055 / (fi + 1.0) ** 0.2)

    # Soft bird chirps at sparse timestamps, kept away from seam.
    birds = [0.0] * n_loop
    bird_times = [1.6, 3.4, 5.8, 7.9, 10.4, 12.2, 14.3]
    for bt in bird_times:
        base_f = random.choice([1250.0, 1480.0, 1720.0, 1980.0])
        for k in range(3):
            d = 0.11
            m = int(d * RATE)
            chirp = []
            for i in range(m):
                t = i / RATE
                u = t / d
                f = base_f * (1.0 + 0.22 * math.sin(math.pi * u) + 0.06 * k)
                chirp.append(math.sin(math.tau * f * t) * math.sin(math.pi * u) ** 2)
            mix_at(birds, chirp, bt + k * 0.13, 0.10)

    mixed = [wind[i] + pad[i] + birds[i] for i in range(n_loop)]
    # tiny fade at seam for safety
    seam = int(0.02 * RATE)
    for i in range(seam):
        k = i / seam
        mixed[i] *= k
        mixed[-1 - i] *= k
    write_wav("ambience.wav", mixed, 0.62)


if __name__ == "__main__":
    make_sfx()
    make_ambience()
