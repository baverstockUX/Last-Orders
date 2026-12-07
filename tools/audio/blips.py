# Synthesises the per-speaker dialogue blips (blip_<speaker> cues in data/audio.json).
# Usage: python3 tools/audio/blips.py [<out dir>]   (default assets/audio/sfx/oneshots)
# No samples and no services: each blip is a short voiced syllable built here from a
# harmonic source (a different waveform and pitch per speaker) through two vowel
# formants, with a small pitch glide, then the house one-shot chain of
# tools/audio/sfx_process.py: 3 ms fade in, fade out, level to a target RMS, a -1 dBFS
# ceiling, stereo 44.1 kHz Ogg Vorbis q5. Three vowels per speaker, so the cue's
# variants and pitch_jitter make a murmur rather than a beep. Deterministic: the only
# noise (Tobin's breath) comes from a fixed seed, so a rerun writes the same audio.
# Writes blips_manifest.json beside this script (length, peak and RMS per file).
# NOT LISTENED TO BY A HUMAN at the time of writing: levels are measured, not judged.
import json, os, subprocess, sys
import numpy as np

SR = 44100
HERE = os.path.dirname(os.path.abspath(__file__))
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', '..', 'assets', 'audio', 'sfx', 'oneshots')
TARGET_RMS_DB = -27.0  # ui_move sits at -25: a blip is quieter than a menu tick

# Vowel formants (F1, F2) in Hz.
VOWELS = {'a': (800, 1250), 'o': (500, 900), 'e': (480, 1900), 'u': (350, 750), 'i': (300, 2300)}

# speaker: f0 Hz, harmonic amplitudes by (kind), length s, glide (ratio end/start),
# breath (0 voiced .. 1 whisper), formant shift, the three vowels.
SPEAKERS = {
    # Mara: warm alto, rounded.
    'mara':         dict(f0=220, wave='tri',    len_s=0.070, glide=0.94, breath=0.05, shift=1.00, vowels='aoe'),
    # Old Tobin before his voice returns: a whisper like a page turning.
    'tobin':        dict(f0=150, wave='saw',    len_s=0.080, glide=0.97, breath=0.92, shift=0.95, vowels='oua'),
    # Old Tobin with his voice back (hands_won >= 1): a soft baritone with some air left.
    'tobin_voiced': dict(f0=147, wave='tri',    len_s=0.080, glide=0.95, breath=0.25, shift=0.95, vowels='oua'),
    # Hal: the lowest voice in the room, slow and round.
    'hal':          dict(f0=110, wave='square', len_s=0.085, glide=0.96, breath=0.04, shift=0.88, vowels='oua'),
    # Brenna: clipped and a little bright, a smith's short answers.
    'brenna':       dict(f0=185, wave='saw',    len_s=0.055, glide=0.90, breath=0.06, shift=1.02, vowels='aeo'),
    # Pip: high and quick, chirps upwards.
    'pip':          dict(f0=392, wave='sine2',  len_s=0.050, glide=1.12, breath=0.03, shift=1.18, vowels='iea'),
    # Sister Ysolde: hollow and even, like a reed pipe.
    'ysolde':       dict(f0=262, wave='hollow', len_s=0.085, glide=1.00, breath=0.08, shift=1.05, vowels='uoe'),
    # Anyone else (the ending's narrator): a plain soft tick.
    'narrator':     dict(f0=300, wave='sine2',  len_s=0.045, glide=0.98, breath=0.02, shift=1.00, vowels='oae'),
}


def harmonics(wave, n):
    k = np.arange(1, n + 1, dtype=np.float64)
    if wave == 'saw':
        return 1.0 / k
    if wave == 'tri':
        a = np.where(k % 2 == 1, 1.0 / k ** 2, 0.25 / k ** 2)
        return a
    if wave == 'square':
        return np.where(k % 2 == 1, 1.0 / k, 0.0) * np.exp(-k / 14.0)
    if wave == 'hollow':
        return np.where(k % 2 == 1, 1.0 / k ** 1.3, 0.04 / k)
    if wave == 'sine2':
        a = np.zeros(n); a[0] = 1.0
        if n > 1: a[1] = 0.28
        if n > 2: a[2] = 0.08
        return a
    raise ValueError(wave)


def formant_gain(freq, f1, f2):
    # Two resonance bumps on a gentle 6 dB per octave tilt: a vowel's outline.
    def bump(f, centre, width):
        return 1.0 / (1.0 + ((f - centre) / width) ** 2)
    return 0.12 + bump(freq, f1, 0.16 * f1 + 60.0) + 0.7 * bump(freq, f2, 0.10 * f2 + 80.0)


def blip(spec, vowel, seed):
    n = int(spec['len_s'] * SR)
    t = np.arange(n) / SR
    f1, f2 = (v * spec['shift'] for v in VOWELS[vowel])
    f0 = spec['f0'] * np.linspace(1.0, spec['glide'], n)
    phase = 2.0 * np.pi * np.cumsum(f0) / SR
    count = max(1, int(6000.0 / spec['f0']))  # nothing above 6 kHz: soft
    amps = harmonics(spec['wave'], count)
    voiced = np.zeros(n)
    for k in range(1, count + 1):
        if amps[k - 1] == 0.0:
            continue
        voiced += amps[k - 1] * formant_gain(k * spec['f0'], f1, f2) * np.sin(k * phase)
    voiced /= max(1e-9, np.abs(voiced).max())
    # Breath: seeded noise shaped by the same formants in the frequency domain.
    rng = np.random.default_rng(seed)
    spectrum = np.fft.rfft(rng.standard_normal(n))
    freqs = np.fft.rfftfreq(n, 1.0 / SR)
    shape = formant_gain(freqs, f1, f2) / (1.0 + (freqs / 5000.0) ** 4)
    shape[freqs < 120.0] = 0.0
    breath = np.fft.irfft(spectrum * shape, n)
    breath /= max(1e-9, np.abs(breath).max())
    b = spec['breath']
    y = (1.0 - b) * voiced + b * breath
    # Envelope: 5 ms rise, then an exponential fall to about -30 dB by the end.
    env = np.minimum(1.0, t / 0.005) * np.exp(-t / (spec['len_s'] / 3.4))
    return y * env


def house_chain(y):
    # sfx_process.py proc(): fades, level to the target RMS of the audible part, ceiling.
    y = y.copy()
    fi = int(0.003 * SR); y[:fi] *= np.linspace(0, 1, fi)
    fo = min(len(y) // 4, int(0.06 * SR)); y[-fo:] *= np.linspace(1, 0, fo)
    peak = np.abs(y).max()
    act = y[np.abs(y) > peak * 10 ** (-36 / 20)]
    rms = 20 * np.log10(np.sqrt(np.mean(act ** 2)) + 1e-9)
    y *= 10 ** ((TARGET_RMS_DB - rms) / 20)
    lim = 10 ** (-1 / 20)
    return np.clip(y, -lim, lim).astype(np.float32)


def main():
    os.makedirs(OUT, exist_ok=True)
    manifest = {}
    for s_i, (speaker, spec) in enumerate(SPEAKERS.items()):
        for v_i, vowel in enumerate(spec['vowels']):
            y = house_chain(blip(spec, vowel, 1000 + 10 * s_i + v_i))
            name = 'blip_%s%s.ogg' % (speaker, '' if v_i == 0 else '_%d' % (v_i + 1))
            stereo = np.repeat(y[:, None], 2, axis=1)
            subprocess.run(['ffmpeg', '-v', 'error', '-y', '-f', 'f32le', '-ac', '2', '-ar', str(SR), '-i', '-',
                '-c:a', 'libvorbis', '-q:a', '5', os.path.join(OUT, name)], input=stereo.tobytes(), check=True)
            manifest[name] = {
                'speaker': speaker, 'vowel': vowel, 'f0_hz': spec['f0'], 'wave': spec['wave'],
                'length_s': round(len(y) / SR, 3),
                'peak_dbfs': round(float(20 * np.log10(np.abs(y).max() + 1e-9)), 1),
                'rms_dbfs': round(float(20 * np.log10(np.sqrt(np.mean(y ** 2)) + 1e-9)), 1),
            }
    with open(os.path.join(HERE, 'blips_manifest.json'), 'w') as f:
        json.dump({'_comment': 'Written by tools/audio/blips.py. Synthesised, measured, not listened to by a human.',
            'target_rms_dbfs': TARGET_RMS_DB, 'files': manifest}, f, indent=1)
        f.write('\n')
    print('wrote %d blips to %s' % (len(manifest), os.path.normpath(OUT)))


if __name__ == '__main__':
    main()
