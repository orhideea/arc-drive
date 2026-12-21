"""Makes ARC//DRIVE's music and sound effects from scratch, so every sound is our own.

Run from the project folder:  python3 tools/make_audio.py
Needs numpy, scipy and ffmpeg (for the MP3 music files).
Music goes to audio/music/*.mp3 and sound effects to audio/sfx/*.wav.
"""
import os
import subprocess
import wave

import numpy as np
from scipy import signal

RATE = 44100
MUSIC = "audio/music"
SFX = "audio/sfx"
rng = np.random.default_rng(7)


# ---------- Building blocks ----------

def note(name):
    """Frequency of a note such as "A2" or "C#4"."""
    names = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
    pitch, octave = name[:-1], int(name[-1])
    semitones = names.index(pitch) + 12 * (octave + 1) - 69
    return 440.0 * 2 ** (semitones / 12)


def seconds(length):
    return np.arange(int(length * RATE)) / RATE


def saw(freq, length, detune=0.0):
    t = seconds(length)
    wave_a = 2 * ((t * freq) % 1) - 1
    if not detune:
        return wave_a
    wave_b = 2 * ((t * freq * (1 + detune)) % 1) - 1
    return (wave_a + wave_b) / 2


def square(freq, length):
    return np.sign(np.sin(2 * np.pi * freq * seconds(length)))


def sine(freq, length):
    return np.sin(2 * np.pi * freq * seconds(length))


def noise(length):
    return rng.uniform(-1, 1, int(length * RATE))


def lowpass(sound, cutoff):
    b, a = signal.butter(2, cutoff / (RATE / 2), "low")
    return signal.lfilter(b, a, sound)


def highpass(sound, cutoff):
    b, a = signal.butter(2, cutoff / (RATE / 2), "high")
    return signal.lfilter(b, a, sound)


def bandpass(sound, low, high):
    b, a = signal.butter(2, [low / (RATE / 2), high / (RATE / 2)], "band")
    return signal.lfilter(b, a, sound)


def envelope(length, attack=0.01, decay=0.1, sustain=0.7, release=0.1):
    """A plain attack-decay-sustain-release shape."""
    count = int(length * RATE)
    env = np.full(count, sustain)
    a, d, r = int(attack * RATE), int(decay * RATE), int(release * RATE)
    a, d = min(a, count), min(d, max(count - a, 0))
    env[:a] = np.linspace(0, 1, a)
    env[a:a + d] = np.linspace(1, sustain, d)
    if r:
        env[-r:] *= np.linspace(1, 0, min(r, count))[-r:]
    return env


def fade(length, start=1.0, end=0.0, curve=2.0):
    return np.linspace(start, end, int(length * RATE)) ** curve


def reverb(sound, size=1.5, mix=0.25):
    """A simple room: the sound convolved with a short burst of decaying noise."""
    tail = noise(size) * np.exp(-seconds(size) * 5 / size)
    tail = lowpass(tail, 5000)
    wet = signal.fftconvolve(sound, tail)[:len(sound)]
    wet /= np.max(np.abs(wet)) + 1e-9
    return sound * (1 - mix) + wet * mix * np.max(np.abs(sound))


def add(track, sound, at):
    """Mixes a sound into a track at a time in seconds, wrapping round the end so loops are seamless."""
    start = int(at * RATE) % len(track)
    end = start + len(sound)
    if end <= len(track):
        track[start:end] += sound
    else:
        first = len(track) - start
        track[start:] += sound[:first]
        track[:end - len(track)] += sound[first:]


def normalize(sound, peak=0.9):
    return sound / (np.max(np.abs(sound)) + 1e-9) * peak


def write_wav(path, sound):
    data = (np.clip(sound, -1, 1) * 32767).astype(np.int16)
    channels = 2 if data.ndim == 2 else 1
    with wave.open(path, "wb") as file:
        file.setnchannels(channels)
        file.setsampwidth(2)
        file.setframerate(RATE)
        file.writeframes(data.tobytes())


def write_mp3(path, left, right):
    temp = path.replace(".mp3", ".tmp.wav")
    write_wav(temp, np.stack([left, right], axis=1))
    subprocess.run(["ffmpeg", "-y", "-loglevel", "error", "-i", temp, "-b:a", "160k", path], check=True)
    os.remove(temp)


# ---------- Drums ----------

def kick(punch=1.0):
    t = seconds(0.45)
    pitch = 45 + 110 * np.exp(-t * 30)
    body = np.sin(2 * np.pi * np.cumsum(pitch) / RATE) * np.exp(-t * 7)
    click = highpass(noise(0.45), 2000) * np.exp(-t * 200) * 0.3
    return (body + click) * punch


def snare():
    t = seconds(0.35)
    tone = sine(190, 0.35) * np.exp(-t * 25) * 0.5
    hiss = bandpass(noise(0.35), 1500, 9000) * np.exp(-t * 12)
    return reverb(tone + hiss, 0.8, 0.3)


def hat(open_hat=False):
    length = 0.3 if open_hat else 0.06
    t = seconds(length)
    return highpass(noise(length), 7000) * np.exp(-t * (12 if open_hat else 70)) * 0.35


def clap():
    t = seconds(0.3)
    burst = bandpass(noise(0.3), 1000, 5000)
    shape = np.exp(-t * 18) + 0.6 * np.exp(-np.maximum(t - 0.012, 0) * 60) * (t > 0.012)
    return reverb(burst * shape, 0.6, 0.35)


# ---------- Instruments ----------

def bass(freq, length, bright=900, drive=1.0):
    tone = saw(freq, length, 0.004) + 0.5 * square(freq / 2, length)
    tone = lowpass(np.tanh(tone * drive), bright)
    return tone * envelope(length, 0.005, 0.15, 0.6, 0.04)


def pluck(freq, length, bright=3000):
    t = seconds(length)
    tone = saw(freq, length, 0.006)
    return lowpass(tone, bright) * np.exp(-t * 9)


def pad(freqs, length, bright=1800):
    tone = sum(saw(f, length, 0.007) + saw(f * 2, length, -0.005) * 0.3 for f in freqs)
    tone = lowpass(tone, bright)
    return tone * envelope(length, length * 0.3, 0.1, 1.0, length * 0.3)


def lead(freq, length, bright=4000):
    t = seconds(length)
    vibrato = 1 + 0.004 * np.sin(2 * np.pi * 5.5 * t) * np.minimum(t * 3, 1)
    phase = np.cumsum(freq * vibrato) / RATE
    tone = 2 * (phase % 1) - 1 + 0.5 * np.sign(np.sin(2 * np.pi * phase))
    return lowpass(tone, bright) * envelope(length, 0.02, 0.2, 0.7, 0.08)


def sidechain(track, beat_seconds, depth=0.6):
    """Ducks a part on every beat, the pumping feel of synthwave."""
    t = np.arange(len(track)) / RATE
    position = (t % beat_seconds) / beat_seconds
    return track * (1 - depth * np.exp(-position * 8))


def chord(root, kind="minor"):
    steps = [0, 3, 7] if kind == "minor" else [0, 4, 7]
    base = note(root)
    return [base * 2 ** (s / 12) for s in steps]


# ---------- Music ----------

def song(bpm, bars, progression, parts, bright=1.0):
    """Builds a looping song. `progression` gives one chord root per bar, as (note, kind).
    `parts` says which instruments play. Returns left and right channels."""
    beat = 60 / bpm
    bar = beat * 4
    length = bar * bars
    count = int(length * RATE)
    drums = np.zeros(count)
    low = np.zeros(count)
    keys_left = np.zeros(count)
    keys_right = np.zeros(count)
    top = np.zeros(count)

    for b in range(bars):
        start = b * bar
        root, kind = progression[b % len(progression)]
        freqs = chord(root, kind)
        if "pad" in parts:
            sound = pad(freqs, bar, 1400 * bright) * 0.18
            add(keys_left, sound, start)
            add(keys_right, np.roll(sound, 300), start)
        if "kick" in parts:
            for i in range(4):
                add(drums, kick(), start + i * beat)
        if "halfkick" in parts:
            add(drums, kick(0.9), start)
            add(drums, kick(0.7), start + beat * 2.5)
        if "snare" in parts:
            add(drums, snare() * 0.6, start + beat)
            add(drums, snare() * 0.6, start + beat * 3)
        if "clap" in parts:
            add(drums, clap() * 0.5, start + beat * 2)
        if "hats" in parts:
            for i in range(8):
                add(drums, hat(i % 2 == 1 and i % 4 == 3) * (0.9 if i % 2 else 0.5), start + i * beat / 2)
        if "fasthats" in parts:
            for i in range(16):
                add(drums, hat() * (0.8 if i % 4 == 2 else 0.4), start + i * beat / 4)
        if "bass" in parts:
            bass_note = note(root) / 2
            for i in range(8):
                add(low, bass(bass_note, beat / 2 * 0.9, 700 * bright) * 0.35, start + i * beat / 2)
        if "rollbass" in parts:
            bass_note = note(root) / 2
            for i in range(16):
                octave = 2 if i % 4 == 2 else 1
                add(low, bass(bass_note * octave, beat / 4 * 0.85, 1100 * bright, 2.5) * 0.3, start + i * beat / 4)
        if "slowbass" in parts:
            add(low, bass(note(root) / 2, bar * 0.95, 400) * 0.35, start)
        if "arp" in parts:
            pattern = [0, 1, 2, 1, 0, 2, 1, 2]
            for i in range(16):
                freq = freqs[pattern[i % 8]] * (2 if i % 8 >= 4 else 1)
                sound = pluck(freq * 2, beat / 4 * 1.5, 2600 * bright) * 0.12
                add(keys_left if i % 2 else keys_right, sound, start + i * beat / 4)
        if "slowarp" in parts:
            for i in range(8):
                freq = freqs[i % 3] * 2
                sound = pluck(freq, beat, 1800) * 0.1
                add(keys_left if i % 2 else keys_right, sound, start + i * beat / 2)

    if "lead" in parts:
        # A simple melody that rises over the second half of the loop.
        for b in range(bars // 2, bars):
            root, kind = progression[b % len(progression)]
            freqs = chord(root, kind)
            for i, step in enumerate([2, 1, 0, 1]):
                add(top, lead(freqs[step] * 4, beat * 0.95, 3500) * 0.07, b * bar + i * beat)

    pump = "kick" in parts
    keys_left = sidechain(keys_left, beat) if pump else keys_left
    keys_right = sidechain(keys_right, beat) if pump else keys_right
    low = sidechain(low, beat, 0.4) if pump else low
    keys_left = reverb(keys_left, 2.0, 0.35)
    keys_right = reverb(keys_right, 2.0, 0.35)
    top = reverb(top, 1.5, 0.4)
    left = drums + low + keys_left + top
    right = drums + low + keys_right + top
    peak = max(np.max(np.abs(left)), np.max(np.abs(right)))
    return left / peak * 0.85, right / peak * 0.85


def rain(length):
    """Rain on a street: filtered noise with a few louder drops."""
    hiss = lowpass(highpass(noise(length), 400), 6000) * 0.25
    for _ in range(int(length * 30)):
        at = rng.uniform(0, length - 0.05)
        drop = bandpass(noise(0.03), 2000, 7000) * np.exp(-seconds(0.03) * 120) * rng.uniform(0.1, 0.4)
        start = int(at * RATE)
        hiss[start:start + len(drop)] += drop
    # Fade each end into the other so the loop has no seam.
    overlap = int(RATE * 0.5)
    hiss[:overlap] = hiss[:overlap] * np.linspace(0, 1, overlap) + hiss[-overlap:] * np.linspace(1, 0, overlap)
    return normalize(hiss[:-overlap], 0.6)


def make_music():
    os.makedirs(MUSIC, exist_ok=True)
    minor_walk = [("A2", "minor"), ("F2", "major"), ("C3", "major"), ("G2", "major")]
    dark_walk = [("D2", "minor"), ("A#1", "major"), ("F2", "major"), ("C2", "major")]
    tense_walk = [("E2", "minor"), ("E2", "minor"), ("C2", "major"), ("D2", "major")]

    left, right = song(84, 8, minor_walk, ["pad", "slowbass", "slowarp", "halfkick", "clap", "lead"], 0.8)
    write_mp3(f"{MUSIC}/menu.mp3", left, right)
    left, right = song(72, 8, dark_walk, ["pad", "slowbass", "slowarp"], 0.6)
    street_rain = np.resize(rain(len(left) / RATE + 0.5), len(left))
    write_mp3(f"{MUSIC}/street.mp3", left * 0.7 + street_rain * 0.35, right * 0.7 + np.roll(street_rain, 5000) * 0.35)
    left, right = song(124, 16, minor_walk, ["kick", "snare", "hats", "rollbass", "arp", "pad", "lead"])
    write_mp3(f"{MUSIC}/race.mp3", left, right)
    left, right = song(140, 16, tense_walk, ["kick", "snare", "fasthats", "rollbass", "arp", "clap"], 1.3)
    write_mp3(f"{MUSIC}/fight.mp3", left, right)
    left, right = song(70, 4, dark_walk, ["pad", "slowbass"], 0.5)
    write_mp3(f"{MUSIC}/story.mp3", left, right)


# ---------- Sound effects ----------

def make_sfx():
    os.makedirs(SFX, exist_ok=True)
    effects = {}

    t = seconds(0.06)
    effects["ui_hover"] = sine(1800, 0.06) * np.exp(-t * 60) * 0.3
    t = seconds(0.12)
    effects["ui_click"] = (sine(1200, 0.12) + sine(2400, 0.12) * 0.4) * np.exp(-t * 35) * 0.5

    # Engine: a low loop whose pitch the car raises with speed. Exactly whole cycles long, so it loops cleanly.
    length = 1.0
    t = seconds(length)
    rumble = sum(np.sin(2 * np.pi * 55 * h * t) / h for h in (1, 2, 3, 4, 6))
    rumble *= 1 + 0.3 * np.sin(2 * np.pi * 27.5 * t)
    effects["engine"] = normalize(lowpass(np.tanh(rumble * 1.5), 1800), 0.7)

    t = seconds(1.0)
    whoosh = bandpass(noise(1.0), 300, 4000) * np.sin(np.pi * t) ** 2
    effects["boost"] = normalize(whoosh + saw(110, 1.0) * np.sin(np.pi * t) * 0.2, 0.8)

    chime = sum(pluck(note(n), 0.5, 6000) for n in ("E5", "B5", "E6"))
    effects["pickup"] = normalize(reverb(chime, 0.8, 0.3), 0.7)

    t = seconds(0.4)
    zap = saw(880, 0.4) * np.exp(-t * 8)
    sweep = np.sin(2 * np.pi * np.cumsum(1500 * np.exp(-t * 6) + 200) / RATE) * np.exp(-t * 6)
    effects["item_use"] = normalize(lowpass(zap * 0.3, 3000) + sweep, 0.7)

    beep = sine(880, 0.15) * envelope(0.15, 0.005, 0.02, 0.9, 0.04)
    effects["countdown"] = beep * 0.5
    effects["countdown_go"] = sine(1760, 0.5) * envelope(0.5, 0.005, 0.05, 0.9, 0.2) * 0.5

    t = seconds(0.6)
    crunch = lowpass(noise(0.6), 2500) * np.exp(-t * 9) + sine(60, 0.6) * np.exp(-t * 10)
    effects["crash"] = normalize(crunch, 0.9)

    t = seconds(0.18)
    thud = sine(90, 0.18) * np.exp(-t * 30) + lowpass(noise(0.18), 1800) * np.exp(-t * 40) * 0.6
    effects["punch"] = normalize(thud, 0.8)

    t = seconds(0.35)
    slam = np.sin(2 * np.pi * np.cumsum(60 + 120 * np.exp(-t * 25)) / RATE) * np.exp(-t * 10)
    slam += lowpass(noise(0.35), 3000) * np.exp(-t * 20) * 0.7
    effects["heavy_hit"] = normalize(np.tanh(slam * 2), 0.9)

    t = seconds(0.8)
    ring = sum(np.sin(2 * np.pi * f * t) * np.exp(-t * d) for f, d in ((1250, 5), (1873, 7), (2950, 9), (4100, 12)))
    effects["parry"] = normalize(ring + highpass(noise(0.8), 4000) * np.exp(-t * 60), 0.8)

    t = seconds(0.5)
    charge = saw(220, 0.5) * np.linspace(0.2, 1, len(t))
    effects["shock_charge"] = normalize(lowpass(charge * np.sin(2 * np.pi * 30 * t), 2500), 0.5)
    t = seconds(0.3)
    effects["shock_fire"] = normalize(bandpass(noise(0.3), 800, 6000) * np.exp(-t * 15) + square(330, 0.3) * np.exp(-t * 20) * 0.3, 0.8)

    t = seconds(0.9)
    effects["enemy_down"] = normalize(lowpass(noise(0.9), 600) * np.exp(-t * 5) + sine(45, 0.9) * np.exp(-t * 6), 0.8)

    t = seconds(1.2)
    effects["overheat"] = normalize(highpass(noise(1.2), 2500) * np.exp(-t * 2.5) * (0.6 + 0.4 * np.sin(2 * np.pi * 9 * t)), 0.6)

    t = seconds(0.12)
    effects["footstep"] = normalize(lowpass(noise(0.12), 900) * np.exp(-t * 50), 0.4)

    t = seconds(0.25)
    effects["glitch"] = normalize(square(140, 0.25) * (rng.uniform(0, 1, len(t)) > 0.5) * np.exp(-t * 6), 0.5)

    for name, sound in effects.items():
        write_wav(f"{SFX}/{name}.wav", sound)

    # Rain loop for the street, kept short and mono.
    write_wav(f"{SFX}/rain_loop.wav", rain(6.5))


if __name__ == "__main__":
    make_music()
    make_sfx()
    print("music:", sorted(os.listdir(MUSIC)))
    print("sfx:", sorted(os.listdir(SFX)))
