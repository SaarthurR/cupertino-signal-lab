# Makes the voice with Gemini 2.5 Flash TTS (voice Aoede): the whole script in ONE call (the free quota is small),
# kept as ONE take. The take is loudness-normalised once (-16 LUFS) and never cut here; Whisper gives word times and
# silencedetect finds the real pauses, so each line runs from the end of one pause to the start of the next.
# Writes assets/vo/take.wav (raw), full.wav, lines.json. Lines come from ../SCRIPT.md.
# Run: GEMINI_API_KEY=... python3 video/hf/voice.py   (add --reuse to redo the timing on the saved take, no request)
import base64, difflib, json, os, re, subprocess, sys, urllib.request

HERE = os.path.dirname(os.path.abspath(__file__)); VO = f'{HERE}/assets/vo'
VOICE = 'Aoede'
STYLE = ('Read this in a calm, warm, unhurried voice, like a thoughtful narrator explaining how something works. '
         'Smooth and steady, relaxed pace, never rushed.\n\n')
rows = re.findall(r'^\| (\w+) \| ([^|]+) \| (.+?) \|$', open(f'{HERE}/../SCRIPT.md').read(), re.M)
LINES = {k: v for k, _, v in rows if k != 'id'}
SCENE = {k: s.split(',')[0].strip() for k, s, _ in rows if k != 'id'}
os.makedirs(VO, exist_ok=True)
run = lambda *a: subprocess.run(a, check=True, capture_output=True, text=True)

if '--reuse' not in sys.argv:
    # every line its own paragraph, so the take pauses between them
    text = '\n\n'.join(LINES.values())
    body = {'contents': [{'parts': [{'text': STYLE + text}]}],
            'generationConfig': {'responseModalities': ['AUDIO'],
                                 'speechConfig': {'voiceConfig': {'prebuiltVoiceConfig': {'voiceName': VOICE}}}}}
    req = urllib.request.Request('https://generativelanguage.googleapis.com/v1beta/models/gemini-2.5-flash-preview-tts:generateContent',
                                 json.dumps(body).encode(), {'Content-Type': 'application/json', 'x-goog-api-key': os.environ['GEMINI_API_KEY']})
    pcm = base64.b64decode(json.load(urllib.request.urlopen(req, timeout=600))['candidates'][0]['content']['parts'][0]['inlineData']['data'])
    open(f'{VO}/take.pcm', 'wb').write(pcm)
    run('ffmpeg', '-v', 'error', '-y', '-f', 's16le', '-ar', '24000', '-ac', '1', '-i', f'{VO}/take.pcm', f'{VO}/take.wav')
    os.remove(f'{VO}/take.pcm')

# loudness: one two-pass loudnorm over the whole take, nothing per line
m = json.loads(re.findall(r'\{[^{}]+\}', run('ffmpeg', '-hide_banner', '-i', f'{VO}/take.wav', '-af',
               'loudnorm=I=-16:TP=-1.5:LRA=11:print_format=json', '-f', 'null', '-').stderr)[-1])
run('ffmpeg', '-v', 'error', '-y', '-i', f'{VO}/take.wav', '-af',
    f"loudnorm=I=-16:TP=-1.5:LRA=11:measured_I={m['input_i']}:measured_TP={m['input_tp']}:measured_LRA={m['input_lra']}"
    f":measured_thresh={m['input_thresh']}:offset={m['target_offset']}:linear=true", '-ar', '48000', '-ac', '1', f'{VO}/full.wav')
dur = float(run('ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', f'{VO}/full.wav').stdout)

run('uvx', '--python', '3.12', '--from', 'mlx-whisper', 'mlx_whisper', f'{VO}/full.wav', '--model', 'mlx-community/whisper-large-v3-turbo',
    '--language', 'en', '--word-timestamps', 'True', '--condition-on-previous-text', 'False', '--output-format', 'json', '--output-dir', VO, '--initial-prompt', ' '.join(LINES.values()))
words = [x for s in json.load(open(f'{VO}/full.json'))['segments'] for x in s['words']]
os.replace(f'{VO}/full.json', f'{VO}/whisper.json')

# real pauses in the take
sil = [(float(a), float(b)) for a, b in re.findall(r'silence_start: ([\d.]+)[\s\S]*?silence_end: ([\d.]+)',
       run('ffmpeg', '-hide_banner', '-i', f'{VO}/full.wav', '-af', 'silencedetect=noise=-42dB:d=0.15', '-f', 'null', '-').stderr)]

# line up the script's words with what Whisper heard (it may write 968 for nine hundred sixty-eight)
norm = lambda w: re.sub(r'[^a-z0-9]', '', w.lower())
script = [(k, norm(w)) for k, t in LINES.items() for w in t.split()]
hit = {}
for blk in difflib.SequenceMatcher(None, [w for _, w in script], [norm(x['word']) for x in words], autojunk=False).get_matching_blocks():
    for d in range(blk.size): hit[blk.a + d] = words[blk.b + d]
keys = list(LINES)
got = {k: [hit[i] for i, (kk, _) in enumerate(script) if kk == k and i in hit] for k in keys}
for k in keys: assert got[k], f'Whisper did not hear line {k}'
# each boundary sits in the longest pause between one line's last heard word and the next line's first
bounds = []
for a, b in zip(keys, keys[1:]):
    lo, hi = got[a][-1]['end'] - 0.15, got[b][min(1, len(got[b]) - 1)]['start']
    cand = [(s, e) for s, e in sil if s < hi and e > lo]
    assert cand, f'no pause between {a} and {b} ({lo:.2f}-{hi:.2f})'
    bounds.append(max(cand, key=lambda p: p[1] - p[0]))
starts = [max(0, got[keys[0]][0]['start'] - 0.05)] + [e for _, e in bounds]
ends = [s for s, _ in bounds] + [min(dur, got[keys[-1]][-1]['end'] + 0.1)]
# on a long take Whisper sometimes invents a repeat, which throws its word times off, so the word times come from
# Whisper again on each line's stretch of the take (only read, never cut into the voice)
mids = [0] + [(a + b) / 2 for a, b in bounds] + [dur]
out = {}
for j, (k, s, e) in enumerate(zip(keys, starts, ends)):
    a, b = mids[j], min(mids[j + 1], e + 0.3)
    run('ffmpeg', '-v', 'error', '-y', '-i', f'{VO}/full.wav', '-ss', f'{a:.3f}', '-to', f'{b:.3f}', '-ar', '16000', f'{VO}/_line.wav')
    run('uvx', '--python', '3.12', '--from', 'mlx-whisper', 'mlx_whisper', f'{VO}/_line.wav', '--model', 'mlx-community/whisper-large-v3-turbo',
        '--language', 'en', '--word-timestamps', 'True', '--output-format', 'json', '--output-dir', VO, '--initial-prompt', LINES[k])
    lw = [x for sg in json.load(open(f'{VO}/_line.json'))['segments'] for x in sg['words']]
    out[k] = dict(start=round(s, 3), end=round(e, 3), words=[[x['word'].strip(), round(max(0, x['start'] + a - s), 3), round(x['end'] + a - s, 3)] for x in lw])
for f in ('_line.wav', '_line.json'): os.remove(f'{VO}/{f}')
json.dump(dict(duration=dur, lines=out, silences=sil), open(f'{VO}/lines.json', 'w'), indent=1)
for (k, v), (a, b) in zip(out.items(), bounds + [(dur, dur)]):
    print(f"{k:9s} {v['start']:7.2f}-{v['end']:7.2f}  pause {b - a:4.2f}s  {' '.join(w for w, _, _ in v['words'])}")
print(f'take {dur:.1f}s')
