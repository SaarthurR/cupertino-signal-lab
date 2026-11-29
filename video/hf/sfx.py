# Synthesizes the sound effects as 48 kHz WAVs (from the product-ad template): whoosh, whoosh-down, click, tick.
# Run: uv run --no-project --with numpy python video/hf/sfx.py video/hf/assets
import numpy as np, wave, sys
R = 48000; out = sys.argv[1]; rng = np.random.default_rng(7)
def save(name, x):
    x = x / (np.abs(x).max() + 1e-9) * 0.9
    with wave.open(f'{out}/{name}.wav', 'wb') as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes((x * 32767).astype(np.int16).tobytes())
def bandsweep(n, f0, f1, q=1.2):
    # noise through a resonant band-pass whose center glides f0 -> f1 (state-variable filter)
    x = rng.standard_normal(n); f = np.geomspace(f0, f1, n); y = np.zeros(n); lo = bp = 0.0
    for i in range(n):
        g = 2 * np.sin(np.pi * f[i] / R); hp = x[i] - lo - bp / q; bp += g * hp; lo += g * bp; y[i] = bp
    return y
def env(n, a, peak=0.5):
    t = np.linspace(0, 1, n); return np.where(t < peak, (t / peak) ** a, ((1 - t) / (1 - peak)) ** a)
n = int(.55 * R); save('whoosh', bandsweep(n, 300, 3800) * env(n, 2.2, .6))
n = int(.45 * R); save('whoosh-down', bandsweep(n, 3000, 250) * env(n, 2.0, .35))
# a trackpad click: a short bright tap plus a low body
n = int(.07 * R); t = np.arange(n) / R
save('click', bandsweep(n, 4200, 2600, 3) * np.exp(-t * 160) + 0.5 * np.sin(2 * np.pi * 900 * t) * np.exp(-t * 120))
n = int(.06 * R); t = np.arange(n) / R; save('tick', np.sin(2 * np.pi * 2400 * t) * np.exp(-t * 90))
