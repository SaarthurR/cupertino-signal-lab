# Builds the Signal Learner demo: places the picture around the ONE voice take, cuts the console recording into
# segments that fit it, mixes the voice, a ducked music bed and the sound effects into assets/mix.wav, and writes
# index.html from page.tpl.
# The voice is never moved to fit the picture, except that a pause between two lines may be held longer; that is
# done only inside a real silence (>= 0.3 s), with 20 ms fades.
# Needs: assets/vo/full.wav + lines.json (voice.py), ../raw/console.mp4 + events.json (../rec/record.py),
# assets/{whoosh,whoosh-down,click,tick}.wav (sfx.py). Run: python3 video/hf/build.py
import csv, json, os, random, re, shutil, subprocess, xml.etree.ElementTree as ET
HERE = os.path.dirname(os.path.abspath(__file__)); A = f'{HERE}/assets'; VO = f'{A}/vo'; REPO = os.path.dirname(os.path.dirname(HERE))
MUSIC = os.path.expanduser('~/Documents/videos/signal-learner-explainer/music-test/full/Wholesome.mp3')
run = lambda *a: subprocess.run(a, check=True, capture_output=True, text=True)
KEYS = [k for k in re.findall(r'^\| (\w+) \| [^|]+ \| .+? \|$', open(f'{HERE}/../SCRIPT.md').read(), re.M) if k != 'id']
TAKE = json.load(open(f'{VO}/lines.json')); LN, SIL = TAKE['lines'], TAKE['silences']
assert list(LN) == KEYS, 'lines.json is out of date: run voice.py --reuse'
LS = {k: LN[k]['start'] for k in KEYS}; L = {k: round(LN[k]['end'] - LN[k]['start'], 3) for k in KEYS}
WD = {k: LN[k]['words'] for k in KEYS}
rec = json.load(open(f'{HERE}/../raw/events.json')); E, BOX = rec['t'], rec['box']
shutil.copyfile(f'{HERE}/../raw/console.mp4', f'{A}/console.mp4')
word = lambda k, prefix, n=0: V[k] + [s for x, s, _ in WD[k] if x.lower().strip(',.:?').startswith(prefix)][n]
end = lambda k: V[k] + L[k]

# ---- the voice: line k plays at its take time + OFF; OFF grows only where the picture needs a longer pause
V = {}; HOLDS = []; OFF = [None]
def gap(k):
    j = KEYS.index(k); a = LN[KEYS[j - 1]]['end'] - 0.05; b = LS[k] + 0.05
    return max((s for s in SIL if s[0] >= a - 0.3 and s[1] <= b + 0.3 and s[0] < b and s[1] > a), key=lambda s: s[1] - s[0])
nat = lambda k: LS[k] + OFF[0]
def place(k, earliest=None):
    if OFF[0] is None: OFF[0] = earliest - LS[k]
    elif earliest is not None and nat(k) < earliest - 0.02:
        s0, s1 = gap(k); assert s1 - s0 >= 0.3, f'pause before {k} is only {s1 - s0:.2f} s'
        HOLDS.append(((s0 + s1) / 2, earliest - nat(k))); OFF[0] = earliest - LS[k]
    V[k] = round(nat(k), 3); return V[k]

# 1 · the problem, 2 · the name
place('hook', 0.5)
place('work')
S2 = end('work') + 0.45
place('name', S2 + 0.75)
# 3 · how it works: the board lands as the name line ends, then four steps
H = end('name') + 0.35
place('watch', H + 0.75)
place('learn')
place('copy', end('learn') + 0.45)
place('practice', end('copy') + 0.9)
place('limits')
place('whynn', end('limits') + 0.55)
place('card', end('whynn') + 0.9)
C = end('card') + 0.75                      # the console window lands

# 4 · the console. Segments of the recording: (global start, media start, media end, rate)
SEG = []
def seg(g0, m0, m1, dur=None):
    dur = dur or (m1 - m0); SEG.append(dict(g0=round(g0, 3), m0=round(m0, 3), dur=round(dur, 3), rate=round((m1 - m0) / dur, 4)))
    return g0 + dur
g = lambda r: next(s['g0'] + (r - s['m0']) / s['rate'] for s in SEG if s['m0'] - 1e-6 <= r <= s['m0'] + s['dur'] * s['rate'] + 1e-6)
place('problem', C + 0.7)
fixG = max(end('problem') + 0.3, nat('fix') - 0.35)
# the problem page is still until the mouse heads for See the fix, so it is slowed to fit the line
t = seg(C - 0.8, 0.4, E['fix'] - 0.8, dur=fixG - 0.8 - (C - 0.8))
place('fix', fixG + 0.35)
# the fix page is still until the mouse heads for See the proof: slowed only if the line needs more time
proofG = max(fixG + E['proof'] - E['fix'], end('fix') + 0.3, nat('proof') - 0.35)
place('proof', proofG + 0.35)
t = seg(t, E['fix'] - 0.8, E['proof'] - 0.8, dur=proofG - 0.8 - t)
t = seg(t, E['proof'] - 0.8, E['live'] + 0.3)               # proof, run: real time
# the run starts on empty roads: skip ahead until they fill, then real time while the two maps are explained
FF = [[t, t + 2.0]]
t = seg(t, E['live'] + 0.3, E['live'] + 8.8, dur=2.0)
place('sides', t + 0.15)
place('watchq', end('sides') + 0.3)
rt = t; t = end('watchq') + 0.4
seg(rt, E['live'] + 8.8, E['live'] + 8.8 + t - rt)
# then fast-forward to 6 PM, and real time again for Approve: the click lands on "approves"
off_app = next(s for x, s, _ in WD['approve'] if x.lower().startswith('approves'))
place('approve', t + 1.8 + 2.4 - off_app + 0.05)          # the fast-forward gets at least 1.8 s
approveG = V['approve'] + off_app - 0.05
FF.append([t, approveG - 2.4])
t = seg(t, E['live'] + 8.8 + t - rt, E['approve'] - 2.4, dur=approveG - 2.4 - t)
t = seg(t, E['approve'] - 2.4, E['approve'] + 3.5)
# De Anza: its problem page briefly, then the fix and the proof in real time
daG = max(t + 0.75, nat('deanza') - 0.35)
t = seg(t, E['deanza'] - 0.75, E['deanza'] + 1.4, dur=daG - t + 1.4)
place('deanza', daG + 0.35)
# the De Anza fix page: slowed only if the line needs more time before See the proof
dapG = max(t + E['daproof'] - (E['dafix'] - 0.75), end('deanza') + 0.3)
t = seg(t, E['dafix'] - 0.75, E['daproof'] - 0.8, dur=dapG - 0.8 - t)
t = seg(t, E['daproof'] - 0.8, E['end'] - 0.3)
place('later', dapG + 0.4)
CE = max(g(E['keep']) + 1.4, end('later') + 0.6)          # console out
SEG[-1]['dur'] = round(CE + 0.1 - SEG[-1]['g0'], 3)
assert SEG[-1]['m0'] + SEG[-1]['dur'] * SEG[-1]['rate'] <= float(run('ffprobe', '-v', 'error', '-show_entries', 'format=duration',
       '-of', 'csv=p=0', f'{A}/console.mp4').stdout) - 0.1, 'recording too short for the hold'
assert all(0.2 <= s['rate'] <= 10 for s in SEG), SEG

# 5 · results, 6 · how it fits, 7 · end card
S4 = CE + 0.1
place('found', S4 + 0.55)
T2 = end('found') + 1.0
place('trips', T2 + 0.45)
S5 = end('trips') + 0.6
place('fits', S5 + 0.5)
S6 = end('fits') + 2.6                      # the "next" pill gets its own moment
TOTAL = round(S6 + 5.0, 3)
for a, b in zip(KEYS, KEYS[1:]):
    assert end(a) + 0.2 <= V[b], f'{a} runs into {b}'

# geometry: the recording (2160x1320) shown 1600 wide in a browser window centred on the frame
W, H_ = rec['size']
DW = 1600; K = DW / W; DH = H_ * K; BARH = 44; WH = DH + BARH
GEO = dict(K=K, DW=DW, DH=round(DH, 2), BARH=BARH, WH=round(WH, 2), WX=(1920 - DW) / 2, WY=round((1080 - WH) / 2, 2))

# ---- audio: one voice track from the take, music, sound effects, mixed once into mix.wav
dur = TAKE['duration']
tail = next((s0 + s1) / 2 for s0, s1 in SIL if s1 > LN['fits']['end'] - 0.1)   # the take ends at the last line
cuts = [0.0] + [c for c, _ in HOLDS] + [tail]
offs = [OFF[0] - sum(x for _, x in HOLDS)]
for _, x in HOLDS: offs.append(offs[-1] + x)
parts = []
for i, (a, b) in enumerate(zip(cuts, cuts[1:])):
    f = 'afade=t=in:d=0.02,' if i else ''
    parts.append(f'[0]atrim={a:.4f}:{b:.4f},asetpts=PTS-STARTPTS,{f}afade=t=out:st={b - a - 0.02:.4f}:d=0.02,'
                 f'adelay={int(round((a + offs[i]) * 1000))}[p{i}]')
run('ffmpeg', '-v', 'error', '-y', '-i', f'{VO}/full.wav', '-filter_complex',
    ';'.join(parts) + ';' + ''.join(f'[p{i}]' for i in range(len(parts))) + f'amix=inputs={len(parts)}:normalize=0,apad=whole_dur={TOTAL},atrim=0:{TOTAL}',
    '-ar', '48000', '-ac', '1', f'{A}/voice.wav')

# music: Wholesome from the top at about -24 LUFS, 7 dB under the voice (merged over short pauses), soft ramps
spans = []
for k in KEYS:
    if spans and V[k] - spans[-1][1] < 1.3: spans[-1][1] = end(k)
    else: spans.append([V[k], end(k)])
I = float(re.findall(r'I:\s+(-?[\d.]+) LUFS', run('ffmpeg', '-hide_banner', '-t', f'{TOTAL}', '-i', MUSIC, '-af', 'ebur128', '-f', 'null', '-').stderr)[-1])
gain = 10 ** ((-24 - I) / 20); duck = 1 - 10 ** (-7 / 20)
ramp = lambda a, b: f'clip(min((t-{a - 0.45:.2f})/0.45,({b + 0.7:.2f}-t)/0.7),0,1)'
dips = '+'.join(ramp(a, b) for a, b in spans)
run('ffmpeg', '-v', 'error', '-y', '-i', MUSIC, '-filter_complex',
    f"[0]atrim=0:{TOTAL},asetpts=PTS-STARTPTS,volume='{gain:.4f}*(1-{duck:.4f}*min(1,{dips}))':eval=frame,"
    f"afade=t=in:d=2.0,afade=t=out:st={TOTAL - 4.5}:d=4.5", '-ar', '48000', '-ac', '2', f'{A}/music.wav')

clicks = [g(E[k]) for k in ('fix', 'proof', 'run', 'approve', 'deanza', 'dafix', 'daproof', 'keep')]
FX = [('whoosh', H - 0.45, 0.16), ('whoosh', C - 0.85, 0.2), ('whoosh-down', CE - 0.5, 0.16), ('whoosh', T2 - 0.4, 0.13),
      ('whoosh', S5 - 0.4, 0.13), ('whoosh', S6 - 0.4, 0.16)]
FX += [('click', c, 0.3) for c in clicks]
# how it works: a soft tick as each step lights up, a soft whoosh when the board rearranges
STEPS = [word('watch', 'first'), word('learn', 'then'), word('practice', 'next'), word('card', 'last')]
FX += [('tick', s - 0.05, 0.12) for s in STEPS]
FX += [('whoosh-down', word('copy', 'builds') - 0.35, 0.09), ('whoosh', V['practice'] - 0.5, 0.09), ('whoosh', V['card'] - 0.45, 0.1)]

# ---- data for the how-it-works board (all from the repo)
ROAD = f'{REPO}/roads/wolfe'; LR = f'{REPO}/reports/learner/wolfe'
yml = open(f'{ROAD}/road.yaml').read()
SIGN = re.findall(r'- name: (.+)\n\s+lat: [\d.]+\n\s+lon: [-\d.]+\n\s+osm_signal_nodes:\n(?:\s+- .+\n)+\s+sumo_tls_id: (\S+)', yml)
MAIN = set(x.strip("'") for x in re.findall(r"^- '?([^'\n]+)'?$", re.split(r'\n\w', yml.split('mainline_edges:')[1])[0], re.M))
net = ET.parse(f'{ROAD}/net.net.xml').getroot()
NH = float(net.find('location').get('convBoundary').split(',')[3])
pts = lambda s: [(float(a), NH - float(b)) for a, b in (p.split(',') for p in s.split())]
lanes, roads = {}, []
for e in net.iter('edge'):
    if e.get('function') == 'internal': continue
    ls = e.findall('lane')
    for l in ls: lanes[l.get('id')] = pts(l.get('shape'))
    shape = pts(e.get('shape')) if e.get('shape') else lanes[ls[len(ls) // 2].get('id')]
    kind = 'main' if e.get('id') in MAIN else 'fwy' if 'motorway' in (e.get('type') or '') else 'st'
    roads.append((kind, len(ls), shape))
junc = {j.get('id'): (float(j.get('x')), NH - float(j.get('y'))) for j in net.iter('junction')}
sigxy = [(n, junc[t.removeprefix('GS_')]) for n, t in SIGN]
def along(shape, pos):
    for (x0, y0), (x1, y1) in zip(shape, shape[1:]):
        d = ((x1 - x0) ** 2 + (y1 - y0) ** 2) ** 0.5
        if pos <= d: return x0 + (x1 - x0) * pos / d, y0 + (y1 - y0) * pos / d
        pos -= d
    return shape[-1]
sensors = [along(lanes[d.get('lane')], float(d.get('pos'))) for d in ET.parse(f'{ROAD}/detectors.add.xml').getroot()]
ys = [y for _, (_, y) in sigxy]; Y0, Y1 = min(ys) - 170, max(ys) + 150
mx = sorted(x for k, _, s in roads if k == 'main' for x, _ in s); MX = mx[len(mx) // 2]
X0, X1 = MX - 230, MX + 230
path = lambda s: 'M' + ' L'.join(f'{x:.1f} {y:.1f}' for x, y in s)
STYLE = {'fwy': ('#ebebef', 22), 'st': ('#d8d8dd', 9), 'main': ('#1d1d1f', 24)}
svg = ''.join(f'<path d="{path(s)}" stroke="{STYLE[k][0]}" stroke-width="{STYLE[k][1] + (n - 1) * (0 if k == 'main' else 2):.1f}" />'
              for order in ('fwy', 'st', 'main') for k, n, s in roads if k == order)
inside = lambda x, y: X0 - 20 <= x <= X1 + 20 and Y0 - 20 <= y <= Y1 + 20
sens = ''.join(f'<circle class="sn" cx="{x:.1f}" cy="{y:.1f}" r="9" />' for x, y in sensors if inside(x, y))
MAP = dict(view=[round(X0, 1), round(Y0, 1), round(X1 - X0, 1), round(Y1 - Y0, 1)], sig=[[n, round(x, 1), round(y, 1)] for n, (x, y) in sigxy],
           mx=round(MX, 1))
mapsvg = (f'<svg class="mapsvg" viewBox="{X0:.1f} {Y0:.1f} {X1 - X0:.1f} {Y1 - Y0:.1f}" preserveAspectRatio="xMidYMid meet">'
          f'<g fill="none" stroke-linecap="round" stroke-linejoin="round">{svg}</g><g class="sens">{sens}</g>'
          + ''.join(f'<circle class="sg" cx="{x:.1f}" cy="{y:.1f}" r="21" />' for _, (x, y) in sigxy) + '<g class="cars"></g></svg>')
# rows, north to south as on the map
order = sorted(range(len(sigxy)), key=lambda i: sigxy[i][1][1])
SITES = [sigxy[i][0] for i in order]
feed = {}
for s in range(3):
    for r in csv.DictReader(open(f'{LR}/feed/seed{s}/feed.csv')):
        feed.setdefault(r['site'], {}).setdefault((s, r['window_end']), 0); feed[r['site']][(s, r['window_end'])] += int(r['count'])
WIN = sorted(set(w for d in feed.values() for _, w in d))
assert len(WIN) == 24, len(WIN)
CUM = {}
for site in SITES:
    c = 0; CUM[site] = []
    for s in range(3):
        for w in WIN: c += feed[site].get((s, w), 0); CUM[site].append(c)
pat = {}
for r in csv.DictReader(open(f'{LR}/pattern.csv')):
    pat.setdefault(r['site'], {}).setdefault(r['approach'], {})[int(r['quarter_start_s'])] = float(r['mean_count'])
QS = sorted({q for d in pat.values() for a in d.values() for q in a})
assert len(QS) == 8 and QS[0] == 16.5 * 3600
APP = ['N', 'S', 'E', 'W']
PAT = {site: [[pat[site].get(a, {}).get(q, 0) for a in APP] for q in QS] for site in SITES}
trials = list(csv.DictReader(open(f'{LR}/trials.csv')))
TRI = [float(r['value']) for r in trials]
practice = json.load(open(f'{LR}/practice.json'))
assert len(TRI) == 150 and practice['best_trial'] == 140 and min(TRI) == TRI[140]
card = json.load(open(f'{LR}/card.json'))
c280 = next(s for s in card['signals'] if s['signal'] == 'I-280 north ramps')
assert [round(x['max_green_s']) for x in c280['old']['greens']] == [21, 10, 10] and [round(x['max_green_s']) for x in c280['new']['greens']] == [35, 10, 16]
assert '502 veh/15 min' in c280['reason'] and (card['expected_in_copy']['old_delay_s'], card['expected_in_copy']['new_delay_s']) == (137.6, 79.6)

# results: the 20 held-out Wolfe evenings, old timing vs Signal Learner
rows = [r for r in csv.DictReader(open(f'{REPO}/reports/learner_heldout/results.csv')) if r['road'] == 'wolfe']
by = {(r['arm'], int(r['seed'])): float(r['all_requested_delay_s']) for r in rows}
seeds = sorted(s for a, s in by if a == 'old')
assert len(seeds) == 20 and all(by['learner', s] < by['old', s] for s in seeds)
mean = lambda a: sum(by[a, s] for s in seeds) / 20
assert round(mean('old'), 1) == 870.5 and round(mean('learner'), 1) == 643.1
bars = ''
for i, s in enumerate(seeds):
    x = 22 + i * 43
    bars += f'<i class="bar o" style="left:{x}px;height:{by["old", s] / 1000 * 380:.1f}px"></i>'
    bars += f'<i class="bar n" style="left:{x + 17}px;height:{by["learner", s] / 1000 * 380:.1f}px"></i>'
    bars += f'<div class="ck" style="left:{x + 16}px">✓</div>'
dots_order = list(range(968)); random.Random(7).shuffle(dots_order)

# ---- mix: voice + music + effects, one file, nothing pumps; peaks checked
fxin = sum((['-i', f'{A}/{n}.wav'] for n, _, _ in FX), [])
fxf = ';'.join(f'[{i + 2}]volume={v},adelay={int(at * 1000)}|{int(at * 1000)}[f{i}]' for i, (n, at, v) in enumerate(FX))
run('ffmpeg', '-v', 'error', '-y', '-i', f'{A}/voice.wav', '-i', f'{A}/music.wav', *fxin, '-filter_complex',
    f'{fxf};[0]aformat=channel_layouts=stereo[v];[v][1]' + ''.join(f'[f{i}]' for i in range(len(FX)))
    + f'amix=inputs={2 + len(FX)}:normalize=0,atrim=0:{TOTAL}', '-ar', '48000', '-ac', '2', f'{A}/mix.wav')
peak = float(re.findall(r'Peak level dB:\s+(-?[\d.]+|-inf)', run('ffmpeg', '-hide_banner', '-i', f'{A}/mix.wav', '-af', 'astats=measure_overall=Peak_level:measure_perchannel=none', '-f', 'null', '-').stderr)[-1])
assert peak < -0.5, f'mix peaks at {peak} dB'
tags = f'<audio id="mix" src="assets/mix.wav" data-start="0" data-duration="{TOTAL}" data-track-index="20" data-volume="1"></audio>'

# segments back to back; each runs one frame into the next so no frame is ever empty
video = ''.join(f'<video id="v{i}" class="clip seg" src="assets/console.mp4" muted playsinline data-start="{s["g0"]:.3f}" '
                f'data-duration="{s["dur"] + (1 / 30 if i < len(SEG) - 1 else 0):.3f}" data-media-start="{s["m0"]:.3f}" '
                f'data-playback-rate="{s["rate"]}" data-track-index="{1 + i % 2}"></video>' for i, s in enumerate(SEG))

# the road on the title: five lights on Stevens Creek (positions from the deck's OpenStreetMap figure) and a queue
SIGS = [('Mary Ave', 469), ('Stelling Rd', 881), ('Saich Way', 1275), ('Bandley Dr', 1481), ('De Anza Blvd', 1716)]
road = ''.join(f'<i class="sig" style="left:{x}px;display:block"></i><div class="sigl" style="left:{x}px">{n}</div>' for n, x in SIGS)
road += ''.join(f'<i class="car" style="left:{500 + i * 40}px;display:block"></i>' for i in range(31))

DATA = dict(V=V, L=L, WD=WD, SEG=SEG, EV=E, BOX=BOX, GEO=GEO, C=round(C, 3), CE=round(CE, 3), H=round(H, 3),
            FF=[[round(a, 3), round(b, 3)] for a, b in FF], S2=round(S2, 3), S4=round(S4, 3), T2=round(T2, 3), S5=round(S5, 3),
            S6=round(S6, 3), TOTAL=TOTAL, ORDER=dots_order, MAP=MAP, SITES=SITES, CUM=CUM, PAT=PAT, TRI=TRI, STEPS=STEPS)
page = open(f'{HERE}/page.tpl').read()
for k, v in dict(TOTAL=TOTAL, S1_LEN=S2, S2=S2, S2_LEN=H - S2 + 0.1, H=H - 0.1, H_LEN=C - H + 0.2, S4=S4, S4_LEN=S5 - S4, S5=S5,
                 S5_LEN=S6 - S5, S6=S6, S6_LEN=TOTAL - S6, WX=GEO['WX'], WY=GEO['WY'], DW=DW, DH=GEO['DH'], WH=GEO['WH'], BARH=BARH, RW=W, RH=H_).items():
    page = page.replace('{' + k + '}', f'{v:.3f}'.rstrip('0').rstrip('.'))
page = page.replace('{K}', f'{K:.6f}')
page = (page.replace('<!--AUDIO-->', tags).replace('<!--VIDEO-->', video).replace('<!--ROAD-->', road).replace('<!--MAP-->', mapsvg)
        .replace('<!--BARS-->', bars).replace('/*DATA*/{}', json.dumps(DATA)))
open(f'{HERE}/index.html', 'w').write(page)
print(f'total {TOTAL:.1f} s; how {H:.1f}; console {C:.1f}-{CE:.1f}; results {S4:.1f}; fits {S5:.1f}; end {S6:.1f}; mix peak {peak} dB; music gain {gain:.3f}')
print('holds', [(round(c, 2), round(x, 2)) for c, x in HOLDS])
print('segments', [(s['g0'], s['m0'], s['dur'], s['rate']) for s in SEG])
