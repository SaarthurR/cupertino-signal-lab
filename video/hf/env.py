# v6: one environment scene spliced into the v5 mp4 right after Results, without rebuilding v5.
#   python3 video/hf/env.py voice           one Gemini request (Aoede, voice.py's STYLE): assets/env/take<n>.wav, checked by Whisper
#   python3 video/hf/env.py speed <n> <factor>   time-stretch take n (pitch kept): assets/env/vo<n>f.wav, build it as <n>f
#   uv run --no-project --with numpy python video/hf/env.py build <n> [--no-render]
#                                           page env.html from env.tpl for take n, render, the scene's audio, splice into v6
# The v5 picture is stream-copied except between its keyframes around the cut, which are re-encoded with v5's x264 settings.
# Numbers come from dashboard/console/data/wolfe/metrics.json (one simulated evening, seed 200).
import base64, glob, json, os, re, subprocess, sys, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__)); A = f'{HERE}/assets/env'; REPO = os.path.dirname(os.path.dirname(HERE))
OUT = os.path.expanduser('~/Documents/videos/signal-learner-explainer'); V5 = f'{OUT}/signal-learner-demo.mp4'; V6 = f'{OUT}/signal-learner-demo-v6.mp4'
STYLE = eval(re.search(r'^STYLE = (\(.*?\))$', open(f'{HERE}/voice.py').read(), re.M | re.S).group(1))
LINE = re.search(r'^\*\*env\*\* \([^)]*\): (.+)$', open(f'{HERE}/../SCRIPT.md').read(), re.M).group(1)
os.makedirs(A, exist_ok=True)
run = lambda *a: subprocess.run(a, check=True, capture_output=True, text=True)
norm = lambda w: re.sub(r'[^a-z0-9]', '', w.lower())
NUM = {'12': 'twelve', '9': 'nine', '3': 'three', '3%': 'threepercent'}

def whisper(wav, prompt=LINE):
    run('uvx', '--python', '3.12', '--from', 'mlx-whisper', 'mlx_whisper', wav, '--model', 'mlx-community/whisper-large-v3-turbo', '--language', 'en',
        '--word-timestamps', 'True', '--output-format', 'json', '--output-dir', A, '--initial-prompt', prompt)
    j = f'{A}/{os.path.splitext(os.path.basename(wav))[0]}.json'
    words = [[x['word'].strip(), round(x['start'], 3), round(x['end'], 3)] for s in json.load(open(j))['segments'] for x in s['words']]
    os.remove(j); return words

def heard(words):
    got = ''.join(NUM.get(w.lower().strip(',.'), norm(w)) for w, _, _ in words).replace('percent', '')
    return got == norm(LINE).replace('percent', '')

if sys.argv[1] == 'voice':
    n = len(glob.glob(f'{A}/take[0-9].wav')) + 1
    assert n <= 3, 'three requests used'
    body = {'contents': [{'parts': [{'text': STYLE + LINE}]}],
            'generationConfig': {'responseModalities': ['AUDIO'],
                                 'speechConfig': {'voiceConfig': {'prebuiltVoiceConfig': {'voiceName': 'Aoede'}}}}}
    req = urllib.request.Request('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-tts:generateContent',
                                 json.dumps(body).encode(), {'Content-Type': 'application/json', 'x-goog-api-key': os.environ['GEMINI_API_KEY']})
    pcm = base64.b64decode(json.load(urllib.request.urlopen(req, timeout=600))['candidates'][0]['content']['parts'][0]['inlineData']['data'])
    open(f'{A}/take.pcm', 'wb').write(pcm)
    run('ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', '24000', '-ac', '1', '-i', f'{A}/take.pcm', f'{A}/take{n}.wav')
    os.remove(f'{A}/take.pcm')
    # loudness as in voice.py: one two-pass loudnorm to -16 LUFS
    m = json.loads(re.findall(r'\{[^{}]+\}', run('ffmpeg', '-hide_banner', '-i', f'{A}/take{n}.wav', '-af',
                   'loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json', '-f', 'null', '-').stderr)[-1])
    run('ffmpeg', '-v', 'error', '-y', '-i', f'{A}/take{n}.wav', '-af',
        f"loudnorm=I=-16:TP=-1.5:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
        f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true", '-ar', '48000', '-ac', '1', f'{A}/vo{n}.wav')
    words = whisper(f'{A}/vo{n}.wav')
    json.dump(words, open(f'{A}/vo{n}.json', 'w'))
    dur = float(run('ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{A}/vo{n}.wav').stdout)
    span = words[-1][2] - words[0][1]
    print(f'take {n}: {dur:.2f} s, speech {span:.2f} s, {len(LINE.split()) / span * 60:.0f} wpm, every word right: {heard(words)}')
    print(' '.join(w for w, _, _ in words))
    sys.exit()

if sys.argv[1] == 'speed':                  # Aoede read this line slower than v5 (~143 vs ~170 wpm): speed it up, pitch kept
    n, f = sys.argv[2], float(sys.argv[3]); o = f'{n}f'
    run('ffmpeg', '-v', 'error', '-y', '-i', f'{A}/vo{n}.wav', '-af', f'atempo={f}', '-ar', '48000', '-ac', '1', f'{A}/vo{o}.wav')
    words = whisper(f'{A}/vo{o}.wav'); json.dump(words, open(f'{A}/vo{o}.json', 'w'))
    span = words[-1][2] - words[0][1]
    print(f'vo{o}: speech {span:.2f} s, {len(LINE.split()) / span * 60:.0f} wpm, every word right: {heard(words)}; build with: build {o}')
    sys.exit()

import numpy as np
n = sys.argv[2]; FPS = 30; R = 48000
# v5 frame 3972 is the empty frame between Results fading out and "How it fits" fading in; the scene goes right after it,
# inside the pause between "...two hundred seventeen." and "Signal Learner reads..."
CUT = 3973; T = CUT / FPS
# Wholesome is 128 BPM (beat 0.46873 s); the scene is seven bars long, so the bed is on the beat when v5's audio resumes
NF = round(7 * 4 * 0.46873 * FPS); D = NF / FPS
WHOOSH = 131.971                            # v5's whoosh into "How it fits" (S5 - 0.4), found by fitting the v5 audio
MUSIC = re.search(r"^MUSIC = os.path.expanduser\('(.+?)'\)", open(f'{HERE}/build.py').read(), re.M).group(1).replace('~', os.path.expanduser('~'))

m = json.load(open(f'{REPO}/dashboard/console/data/wolfe/metrics.json'))['corridor']
old, new = m['baseline'], m['proposed']
STOPS = (round(old['stops_per_veh'], 1), round(new['stops_per_veh'], 1))
FUEL, CO2 = (round(old['fuel_l']), round(new['fuel_l'])), (round(old['co2_kg']), round(new['co2_kg']))
PCT = round(100 * (1 - FUEL[1] / FUEL[0]))
assert STOPS == (11.8, 9.4) and FUEL == (3516, 3400) and CO2 == (8047, 7782) and PCT == round(100 * (1 - CO2[1] / CO2[0])) == 3
assert (round(STOPS[0]), round(STOPS[1])) == (12, 9)

# the voice starts 0.44 s into the scene, as "How it fits" starts 0.5 s after its scene change
vo = f'{A}/vo{n}.wav'; WD = json.load(open(f'{A}/vo{n}.json'))
assert heard(WD)
onset = float(re.search(r'silence_end: ([\d.]+)', run('ffmpeg', '-hide_banner', '-i', vo, '-af', 'silencedetect=noise=-42dB:d=0.1', '-f', 'null', '-').stderr).group(1))
VS = 0.44 - onset
vdur = float(run('ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', vo).stdout)
assert VS + WD[-1][2] + 0.6 < D - 0.45, 'the line runs into the fade out'

# ---- page and render
page = open(f'{HERE}/env.tpl').read()
fmt = lambda v: f'{v:,}'
for k, v in dict(D=f'{D:.4f}', STOPS_OLD=STOPS[0], STOPS_NEW=STOPS[1], FUEL_OLD=fmt(FUEL[0]), CO2_OLD=fmt(CO2[0])).items():
    page = page.replace('{' + k + '}', str(v))
page = page.replace('<!--DOTS12-->', '<i></i>' * 12).replace('/*DATA*/{}', json.dumps(dict(D=D, VS=round(VS, 3), WD=WD, FUEL=FUEL, CO2=CO2, PCT=PCT)))
open(f'{HERE}/env.html', 'w').write(page)
FR = f'{A}/frames'
if '--no-render' not in sys.argv:
    subprocess.run(['rm', '-rf', FR]); subprocess.run(['npx', '--yes', 'hyperframes', 'render', '-c', 'env.html', '--format', 'png-sequence',
                                                      '--fps', str(FPS), '-o', FR, '--quiet'], cwd=HERE, check=True)
pngs = sorted(glob.glob(f'{FR}/*.png'))
assert len(pngs) == NF, (len(pngs), NF)

# ---- audio: v5 up to the cut, the scene (Wholesome carried on at v5's ducked level, whoosh, voice), v5 from the cut.
# 60 ms linear crossfades at both joins. Levels follow build.py: music gain * (1 - 7 dB duck) (the pauses on both sides
# are under 1.3 s, so v5 keeps the music ducked across them); mono voice and whoosh go to stereo at -3 dB, as dec() decodes them.
dec = lambda src: np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', src, '-vn', '-ar', str(R), '-ac', '2', '-f', 'f32le', '-'],
                                check=True, capture_output=True).stdout, '<f4').reshape(-1, 2).astype(np.float64)
v5a = dec(V5); TOTAL5 = len(v5a) / R
I = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', run('ffmpeg', '-hide_banner', '-t', f'{TOTAL5}', '-i', MUSIC, '-af', 'ebur128', '-f', 'null', '-').stderr)[-1])
mgain = 10 ** ((-24 - I) / 20) * 10 ** (-7 / 20)
X = int(0.03 * R); Ts = CUT * R // FPS; Ds = NF * R // FPS
music = dec(MUSIC) * mgain
seg = music[Ts - X: Ts + Ds + X].copy()
run(sys.executable, f'{HERE}/sfx.py', A)
wh = dec(f'{A}/whoosh.wav')[:, 0] * 0.13
for at in (WHOOSH, WHOOSH + D):              # v5's whoosh carries over the cut; the same one leads back into "How it fits"
    s = round(at * R) - (Ts - X); a, b = max(0, s), min(len(seg), s + len(wh))
    if b > a: seg[a:b] += wh[a - s:b - s, None]
voice = dec(vo)[:, 0]
s = round((T + VS) * R) - (Ts - X); seg[s:s + len(voice)] += voice[:len(seg) - s, None]
ramp = np.linspace(0, 1, 2 * X)[:, None]
out = np.zeros((len(v5a) + Ds, 2))
head = v5a[:Ts + X].copy(); head[-2 * X:] *= 1 - ramp; out[:Ts + X] += head
seg[:2 * X] *= ramp; seg[-2 * X:] *= 1 - ramp; out[Ts - X:Ts + Ds + X] += seg
tail = v5a[Ts - X:].copy(); tail[:2 * X] *= ramp; out[Ts + Ds - X:] += tail
assert np.abs(out).max() < 10 ** (-0.5 / 20)
open(f'{A}/v6.f32', 'wb').write(out.astype('<f4').tobytes())
# how well the scene's bed matches v5 just before the cut (music + whoosh, no voice there)
a, b = Ts - int(0.35 * R), Ts - X; s = round(WHOOSH * R)
fit = np.sum((v5a[a:b] - music[a:b] - wh[a - s:b - s, None]) ** 2) / np.sum(v5a[a:b] ** 2)
print(f'music I {I:.2f} LUFS, bed gain {mgain:.4f}; v5 before the cut vs the rebuilt bed: residual {fit:.3f} of its energy')

# ---- picture: v5 packets copied up to the keyframe before the cut and from the keyframe after it; between them, v5's
# own frames and the scene are encoded with v5's x264 settings (they share one SPS/PPS, checked below)
key = [round(float(x.strip(',')) * FPS) for x in run('ffprobe', '-v', 'error', '-select_streams', 'v', '-skip_frame', 'nokey', '-show_entries',
       'frame=pts_time', '-of', 'csv=p=0', V5).stdout.split()]
K1 = max(k for k in key if k <= CUT); K2 = min(k for k in key if k >= CUT)
N5 = int(run('ffprobe', '-v', 'error', '-select_streams', 'v', '-count_packets', '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', V5).stdout)
W = f'{A}/work'; os.makedirs(W, exist_ok=True)
X264 = ['-c:v', 'libx264', '-preset', 'fast', '-crf', '15', '-pix_fmt', 'yuv420p', '-x264-params',
        'bframes=0:deblock=1,1:aq-mode=3:aq-strength=0.8:keyint=250:min-keyint=25:scenecut=40:threads=6',
        '-color_range', 'tv', '-colorspace', 'bt709', '-color_trc', 'bt709', '-color_primaries', 'bt709', '-video_track_timescale', '15360']
run('ffmpeg', '-v', 'error', '-y', '-i', V5, '-map', '0:v', '-c', 'copy', '-frames:v', str(K1), f'{W}/head.mp4')
run('ffmpeg', '-v', 'error', '-y', '-i', V5, '-framerate', str(FPS), '-pattern_type', 'glob', '-i', f'{FR}/*.png', '-filter_complex',
    f'[0:v]split[a][c];[a]trim=start_frame={K1}:end_frame={CUT},setpts=PTS-STARTPTS[a1];'
    f'[1:v]scale=out_color_matrix=bt709:out_range=tv,format=yuv420p,setpts=PTS-STARTPTS[b1];'
    f'[c]trim=start_frame={CUT}:end_frame={K2},setpts=PTS-STARTPTS[c1];[a1][b1][c1]concat=n=3:v=1:a=0,fps={FPS}[v]',
    '-map', '[v]', *X264, f'{W}/mid.mp4')
run('ffmpeg', '-v', 'error', '-y', '-ss', f'{K2 / FPS}', '-i', V5, '-map', '0:v', '-c', 'copy', f'{W}/tail.mp4')
cnt = lambda f: int(run('ffprobe', '-v', 'error', '-select_streams', 'v', '-count_packets', '-show_entries', 'stream=nb_read_packets', '-of', 'csv=p=0', f).stdout)
assert (cnt(f'{W}/head.mp4'), cnt(f'{W}/mid.mp4'), cnt(f'{W}/tail.mp4')) == (K1, CUT - K1 + NF + K2 - CUT, N5 - K2)
sps = lambda f: run('ffprobe', '-v', 'error', '-select_streams', 'v', '-show_data_hash', 'md5', '-show_entries', 'stream=extradata_hash', '-of', 'csv=p=0', f).stdout
assert sps(V5) == sps(f'{W}/mid.mp4'), 'the re-encoded part has a different SPS/PPS from v5'
open(f'{W}/list.txt', 'w').write(''.join(f"file '{W}/{p}.mp4'\n" for p in ('head', 'mid', 'tail')))
run('ffmpeg', '-v', 'error', '-y', '-f', 'concat', '-safe', '0', '-i', f'{W}/list.txt', '-c', 'copy', f'{W}/video.mp4')
run('ffmpeg', '-v', 'error', '-y', '-i', f'{W}/video.mp4', '-f', 'f32le', '-ar', str(R), '-ac', '2', '-i', f'{A}/v6.f32',
    '-map', '0:v', '-map', '1:a', '-c:v', 'copy', '-c:a', 'aac', '-b:a', '192k', '-shortest', '-movflags', '+faststart', V6)
print(f'v6: {V6}\nscene at {T:.3f}-{T + D:.3f} s ({NF} frames, {D:.3f} s); voice {T + VS:.3f}-{T + VS + vdur:.3f} s; '
      f're-encoded v5 frames {K1}-{CUT - 1} and {CUT}-{K2 - 1}')
