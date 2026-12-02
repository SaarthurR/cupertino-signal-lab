<!doctype html>
<html lang="en"><head><meta charset="UTF-8" /><meta name="viewport" content="width=1920, height=1080" />
<title>Signal Learner demo: environment</title>
<script src="https://cdn.jsdelivr.net/npm/gsap@3.14.2/dist/gsap.min.js"></script>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body { background: #f5f5f7; }
#root { position: relative; width: 100%; height: 100%; overflow: hidden; color: #1d1d1f;
  font-family: system-ui, -apple-system, sans-serif; -webkit-font-smoothing: antialiased; }
.bg { position: absolute; inset: 0; background: radial-gradient(1300px 900px at 50% 42%, #ffffff 0%, #f5f5f7 62%, #ebebef 100%); }
.scene { position: absolute; inset: 0; }
.kicker { font-size: 28px; font-weight: 600; color: #6e6e73; letter-spacing: .01em; }
.pillnote { display: inline-flex; align-items: center; gap: 10px; height: 44px; padding: 0 20px; border-radius: 22px; background: #fff;
  box-shadow: 0 0 0 1px rgba(0,0,0,.07), 0 10px 24px rgba(0,0,0,.07); font-size: 22px; font-weight: 600; color: #3a3a3c; }
.pillnote i { width: 10px; height: 10px; border-radius: 50%; background: #d97706; display: block; }

.rk { position: absolute; left: 150px; top: 150px; opacity: 0; }
#stopsk { position: absolute; left: 150px; top: 262px; opacity: 0; }
.drow { position: absolute; left: 150px; height: 64px; display: flex; align-items: center; }
#rowA { top: 318px; } #rowB { top: 410px; }
.drow em { width: 190px; font-style: normal; font-size: 30px; font-weight: 600; color: #6e6e73; opacity: 0; }
.dots { display: flex; gap: 24px; width: 1032px; }
.dots i { width: 64px; height: 64px; border-radius: 50%; display: block; opacity: 0; }
#rowA .dots i { background: #c7c7cc; } #rowB .dots i { background: #15803d; }
.dv { margin-left: 40px; font-size: 52px; font-weight: 750; letter-spacing: -0.03em; font-variant-numeric: tabular-nums; opacity: 0; }
#rowA .dv { color: #aeaeb2; } #rowB .dv { color: #15803d; }

.erow { position: absolute; left: 150px; width: 1620px; height: 96px; display: flex; align-items: center; opacity: 0; }
#fuel { top: 572px; } #co2 { top: 692px; }
.erow h4 { width: 190px; font-size: 38px; font-weight: 700; letter-spacing: -0.02em; }
.ev { width: 400px; font-size: 32px; font-weight: 600; color: #3a3a3c; font-variant-numeric: tabular-nums; }
.ev .from { color: #aeaeb2; }
.eb { width: 640px; display: grid; gap: 8px; }
.eb i { display: block; height: 16px; border-radius: 8px; transform-origin: 0 50%; }
.eb .now { background: #c7c7cc; } .eb .ours { background: #15803d; }
.tag { margin-left: 60px; font-size: 36px; font-weight: 700; color: #15803d; font-variant-numeric: tabular-nums; opacity: 0; }
#foot { position: absolute; left: 150px; top: 880px; font-size: 26px; font-weight: 500; color: #86868b; opacity: 0; }
</style></head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-width="1920" data-height="1080" data-duration="{D}">
  <div class="bg"></div>
  <section id="env" class="scene clip" data-start="0" data-duration="{D}" data-track-index="1">
    <div class="rk"><span class="pillnote"><i></i>Fewer stops, in simulation</span></div>
    <div class="kicker" id="stopsk">Stops per trip</div>
    <div class="drow" id="rowA"><em>Current</em><div class="dots"><!--DOTS12--></div><span class="dv">{STOPS_OLD}</span></div>
    <div class="drow" id="rowB"><em>Ours</em><div class="dots"><!--DOTS12--></div><span class="dv">{STOPS_NEW}</span></div>
    <div class="erow" id="fuel"><h4>Fuel</h4><div class="ev"><span class="from">{FUEL_OLD}</span> → <span class="n">{FUEL_OLD}</span> L</div>
      <div class="eb"><i class="now"></i><i class="ours"></i></div><div class="tag">about <span class="p">0</span>% lower</div></div>
    <div class="erow" id="co2"><h4>CO₂</h4><div class="ev"><span class="from">{CO2_OLD}</span> → <span class="n">{CO2_OLD}</span> kg</div>
      <div class="eb"><i class="now"></i><i class="ours"></i></div><div class="tag">about <span class="p">0</span>% lower</div></div>
    <div id="foot">One simulated evening, Wolfe Road.</div>
  </section>
</div>

<script>
const D = /*DATA*/{};
const tl = gsap.timeline({ paused: true });
const soft = 'power3.out';
const norm = s => s.toLowerCase().replace(/[^a-z0-9]/g, '');
// scene time a word starts (n-th match)
const w = (word, n = 0) => { const hits = D.WD.filter(([x]) => norm(x).startsWith(norm(word)));
  if (!hits[n]) throw new Error(`no word ${word}`); return D.VS + hits[n][1]; };
const fadeIn = (el, at, d = 0.4, y = 16) => tl.fromTo(el, { opacity: 0, y }, { opacity: 1, y: 0, duration: d, ease: soft }, at);
const fmt = v => Math.round(v).toLocaleString('en-US');

fadeIn('.rk', 0.1, 0.45);
fadeIn('#stopsk', w('fewer') + 0.1, 0.4);
// current: 12 grey dots, one per stop (rounded)
fadeIn('#rowA em', w('fewer') + 0.2, 0.4, 10);
document.querySelectorAll('#rowA .dots i').forEach((d, i) =>
  tl.fromTo(d, { opacity: 0, scale: 0.3 }, { opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(2.2)' }, w('stops') + i * 0.06));
fadeIn('#rowA .dv', w('help') + 0.2, 0.4, 10);
fadeIn('#foot', w('simulated') - 0.05, 0.5, 10);
// one soft ripple across the stops while "one simulated evening" is said
tl.to('#rowA .dots i', { scale: 1.16, duration: 0.24, ease: 'power2.out', yoyo: true, repeat: 1, stagger: 0.07 }, w('one'));
// ours: starts at the same 12 on "fell", three drop out on "nine"
fadeIn('#rowB em', w('stops', 1) - 0.1, 0.4, 10);
const B = [...document.querySelectorAll('#rowB .dots i')];
B.forEach((d, i) => tl.fromTo(d, { opacity: 0, scale: 0.3 }, { opacity: 1, scale: 1, duration: 0.4, ease: 'back.out(2.2)' }, w('stops', 1) + i * 0.05));
B.slice(9).forEach((d, i) => tl.to(d, { opacity: 0, scale: 0.4, y: 26, duration: 0.45, ease: 'power2.in' }, w('twelve') + 0.15 + i * 0.08));
fadeIn('#rowB .dv', w('nine') - 0.05, 0.4, 10);
// fuel and CO2: rows on their words, bars and numbers move on "dropped"
const row = (id, at, from, to) => {
  fadeIn(id, at, 0.45, 20);
  tl.fromTo(`${id} .now`, { scaleX: 0 }, { scaleX: 1, duration: 0.7, ease: soft }, at + 0.1);
  tl.fromTo(`${id} .ours`, { scaleX: 0 }, { scaleX: 1, duration: 0.7, ease: soft }, at + 0.2);
  const t = w('dropped') - 0.05, o = { v: from, p: 0 }, n = document.querySelector(`${id} .n`), p = document.querySelector(`${id} .p`);
  tl.to(`${id} .ours`, { scaleX: to / from, duration: 1.2, ease: 'power2.inOut' }, t);
  fadeIn(`${id} .tag`, t, 0.4, 10);
  tl.fromTo(o, { v: from, p: 0 }, { v: to, p: D.PCT, duration: 1.2, ease: 'power2.inOut', immediateRender: false,
    onUpdate: () => { n.textContent = fmt(o.v); p.textContent = Math.round(o.p); } }, t); };
row('#fuel', w('fuel') - 0.1, D.FUEL[0], D.FUEL[1]);
row('#co2', w('carbon') - 0.1, D.CO2[0], D.CO2[1]);
// slow push, then out to an empty frame as Results did
tl.fromTo('#env', { scale: 1 }, { scale: 1.03, duration: D.D, ease: 'none' }, 0);
tl.to('#env > *', { opacity: 0, filter: 'blur(12px)', duration: 0.4, ease: 'power2.in' }, D.D - 0.45);

window.__timelines['main'] = tl;
</script>
</body></html>
