<!doctype html>
<html lang="en"><head><meta charset="UTF-8" /><meta name="viewport" content="width=1920, height=1080" />
<title>Signal Learner demo</title>
<script src="https://cdn.jsdelivr.net/npm/gsap@3.14.2/dist/gsap.min.js"></script>
<style>
* { margin: 0; padding: 0; box-sizing: border-box; }
body { background: #f5f5f7; }
#root { position: relative; width: 100%; height: 100%; overflow: hidden; color: #1d1d1f;
  font-family: system-ui, -apple-system, sans-serif; -webkit-font-smoothing: antialiased; }
.bg { position: absolute; inset: 0; background: radial-gradient(1300px 900px at 50% 42%, #ffffff 0%, #f5f5f7 62%, #ebebef 100%); }
.scene { position: absolute; inset: 0; }
.w { display: inline-block; }
.kicker { font-size: 28px; font-weight: 600; color: #6e6e73; letter-spacing: .01em; }
.pillnote { display: inline-flex; align-items: center; gap: 10px; height: 44px; padding: 0 20px; border-radius: 22px; background: #fff;
  box-shadow: 0 0 0 1px rgba(0,0,0,.07), 0 10px 24px rgba(0,0,0,.07); font-size: 22px; font-weight: 600; color: #3a3a3c; }
.pillnote i { width: 10px; height: 10px; border-radius: 50%; background: #d97706; display: block; }

/* 1 · the problem: a headline written on with the voice, over a road that backs up */
#lines { position: absolute; left: 0; right: 0; top: 190px; height: 260px; }
.line { position: absolute; left: 160px; right: 160px; top: 0; text-align: center; font-size: 84px; font-weight: 700;
  letter-spacing: -0.035em; line-height: 1.1; opacity: 0; }
#road { position: absolute; left: 0; top: 560px; width: 1920px; height: 300px; }
#roadbar { position: absolute; left: 0; top: 140px; width: 1920px; height: 26px; background: #1d1d1f; border-radius: 13px; transform-origin: 0 50%; }
.sig { position: absolute; top: 140px; width: 26px; height: 26px; margin-left: -13px; border-radius: 50%; background: #2563eb;
  box-shadow: 0 0 0 5px #fff, 0 6px 14px rgba(0,0,0,.18); }
.sigl { position: absolute; top: 196px; width: 240px; margin-left: -120px; text-align: center; font-size: 28px; font-weight: 600; color: #3a3a3c; }
.car { position: absolute; top: 102px; width: 30px; height: 17px; border-radius: 6px; background: #e5484d; }
#roadname { position: absolute; left: 0; right: 0; top: 250px; text-align: center; font-size: 32px; font-weight: 700; color: #1d1d1f; }

/* 2 · name */
.center { position: absolute; inset: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; }
.mark { display: block; }
.mark rect { fill: #1d1d1f; }
.name { font-size: 150px; font-weight: 700; letter-spacing: -0.05em; line-height: 1; margin-top: 26px; }
.chips { display: flex; gap: 22px; margin-top: 56px; }
.chip { display: flex; align-items: center; gap: 14px; height: 76px; padding: 0 30px 0 16px; border-radius: 38px; background: #fff;
  box-shadow: 0 0 0 1px rgba(0,0,0,.06), 0 14px 30px rgba(0,0,0,.08); font-size: 30px; font-weight: 600; opacity: 0; }
.chip b { width: 46px; height: 46px; border-radius: 50%; background: #2563eb; color: #fff; font-size: 24px; display: flex; align-items: center; justify-content: center; }

/* 3 · how it works: one board, four steps */
#steps { position: absolute; left: 0; right: 0; top: 58px; display: flex; justify-content: center; align-items: center; gap: 18px; }
.st { display: flex; align-items: center; gap: 12px; font-size: 26px; font-weight: 600; color: #aeaeb2; }
.st b { width: 40px; height: 40px; border-radius: 50%; box-shadow: inset 0 0 0 2px #d2d2d7; color: #aeaeb2; font-size: 20px; display: flex;
  align-items: center; justify-content: center; }
.stl { position: relative; width: 90px; height: 3px; border-radius: 2px; background: #e3e3e8; overflow: hidden; display: block; }
.stl i { position: absolute; inset: 0; background: #2563eb; transform: scaleX(0); transform-origin: 0 50%; display: block; }
.hcard { position: absolute; top: 170px; height: 840px; border-radius: 24px; background: #fff; overflow: hidden;
  box-shadow: 0 0 0 1px rgba(0,0,0,.06), 0 24px 50px rgba(0,0,0,.08); opacity: 0; }
.ht { position: absolute; left: 32px; top: 28px; font-size: 30px; font-weight: 700; letter-spacing: -0.02em; }
.ht .tag { display: inline-flex; align-items: center; height: 32px; padding: 0 12px; margin-left: 10px; border-radius: 8px; background: #eef2ff;
  color: #2563eb; font-size: 18px; font-weight: 700; vertical-align: 4px; }
#mapA, #mapB { left: 150px; width: 520px; }
.mapbox { position: absolute; left: 0; top: 84px; width: 520px; height: 756px; }
.mapsvg { position: absolute; inset: 0; width: 100%; height: 100%; display: block; overflow: hidden; }
.mapsvg .sn { fill: #d97706; }
.mapsvg .sg { fill: #2563eb; stroke: #fff; stroke-width: 9; }
.mapsvg .cars circle { fill: #e5484d; }
.mapsvg .ring { fill: none; stroke: #d97706; stroke-width: 4; opacity: 0; }
.ml { position: absolute; font-size: 19px; font-weight: 600; color: #3a3a3c; white-space: nowrap; transform: translate(-100%, -50%); }
#hidden { position: absolute; left: 0; right: 0; bottom: 30px; margin: 0 auto; width: fit-content; opacity: 0; }
.pillnote svg { width: 22px; height: 22px; display: block; }
#panel, #chart2 { left: 750px; width: 1020px; }
.ph { position: absolute; left: 32px; top: 28px; font-size: 30px; font-weight: 700; letter-spacing: -0.02em; }
#ph1 { opacity: 0; }
#clock { position: absolute; right: 32px; top: 22px; display: flex; align-items: center; gap: 16px; }
#eve { font-size: 22px; font-weight: 600; color: #6e6e73; }
#clk { height: 48px; min-width: 150px; padding: 0 18px; border-radius: 24px; background: #1d1d1f; color: #fff; font-size: 24px; font-weight: 650;
  display: flex; align-items: center; justify-content: center; font-variant-numeric: tabular-nums; }
#oldrun { position: absolute; left: 32px; top: 96px; height: 40px; font-size: 19px; }
#legend { position: absolute; right: 32px; top: 34px; display: flex; gap: 20px; font-size: 19px; font-weight: 600; color: #3a3a3c; opacity: 0; }
#legend span { display: flex; align-items: center; gap: 8px; }
#legend i { width: 16px; height: 16px; border-radius: 4px; display: block; }
.row { position: absolute; left: 32px; right: 32px; height: 118px; border-top: 1px solid #ececf0; }
.rn { position: absolute; left: 0; top: 0; bottom: 0; width: 250px; display: flex; align-items: center; font-size: 25px; font-weight: 650; }
.rc { position: absolute; right: 0; top: 0; bottom: 0; display: flex; align-items: center; gap: 8px; font-size: 38px; font-weight: 700;
  font-variant-numeric: tabular-nums; letter-spacing: -0.02em; }
.rc small { font-size: 20px; color: #86868b; font-weight: 600; letter-spacing: 0; }
.rb { position: absolute; left: 260px; bottom: 14px; width: 480px; height: 92px; }
.qb { position: absolute; bottom: 0; width: 40px; display: flex; flex-direction: column-reverse; transform-origin: 50% 100%; transform: scaleY(0); }
.qb i { display: block; width: 100%; }
.qb i:last-child { border-radius: 5px 5px 0 0; }
#qax { position: absolute; left: 292px; top: 790px; width: 480px; height: 30px; font-size: 18px; font-weight: 600; color: #86868b; opacity: 0; }
#qax span { position: absolute; top: 0; transform: translateX(-50%); white-space: nowrap; }
#conn { position: absolute; inset: 0; width: 1920px; height: 1080px; pointer-events: none; }
#conn path { fill: none; stroke: #c7c7cc; stroke-width: 2; }
#feedarrow { position: absolute; left: 700px; top: 500px; width: 520px; height: 120px; opacity: 0; }
#feedarrow div { position: absolute; left: 0; right: 0; top: 0; text-align: center; font-size: 24px; font-weight: 700; color: #d97706; }
#feedarrow svg { position: absolute; left: 30px; top: 50px; width: 460px; height: 50px; }
.c2h { position: absolute; left: 32px; top: 28px; font-size: 30px; font-weight: 700; letter-spacing: -0.02em; }
#tryn { position: absolute; right: 32px; top: 22px; height: 48px; padding: 0 20px; border-radius: 24px; background: #1d1d1f; color: #fff;
  font-size: 24px; font-weight: 650; display: flex; align-items: center; font-variant-numeric: tabular-nums; }
#plot { position: absolute; left: 0; top: 96px; width: 1020px; height: 560px; }
#plot text { font-family: system-ui, -apple-system, sans-serif; }
.pt { opacity: 0; }
#best140 { opacity: 0; }
#locks { position: absolute; left: 32px; right: 32px; top: 690px; height: 120px; border-top: 1px solid #ececf0; display: flex; align-items: center; gap: 12px; }
#locks .lk { display: flex; align-items: center; gap: 10px; height: 58px; padding: 0 20px 0 16px; white-space: nowrap; border-radius: 29px; background: #f5f5f7;
  font-size: 21px; font-weight: 650; color: #1d1d1f; opacity: 0; }
#locks .lk svg { width: 24px; height: 24px; display: block; }
#locks .lab { font-size: 23px; font-weight: 600; color: #6e6e73; margin-right: 4px; opacity: 0; }
#saved { margin-left: auto; background: #ecfdf3 !important; color: #15803d !important; }
#plan { position: absolute; left: 1140px; top: 420px; width: 560px; padding: 30px 34px; border-radius: 22px; background: #fff; opacity: 0;
  box-shadow: 0 0 0 1px rgba(0,0,0,.08), 0 30px 70px rgba(0,0,0,.16); transform-origin: 100% 50%; }
#plan h4 { font-size: 26px; font-weight: 700; letter-spacing: -0.01em; margin-bottom: 18px; }
#plan p { display: flex; justify-content: space-between; gap: 20px; font-size: 22px; padding: 12px 0; border-top: 1px solid #ececf0; color: #3a3a3c; font-weight: 500; }
#plan p b { color: #1d1d1f; font-weight: 700; white-space: nowrap; }
#rcard { position: absolute; left: 290px; top: 200px; width: 1340px; height: 780px; border-radius: 22px; background: #fff; opacity: 0;
  box-shadow: 0 0 0 1px rgba(0,0,0,.08), 0 40px 90px rgba(0,0,0,.14); }
.rhead { position: absolute; left: 56px; right: 56px; top: 50px; display: flex; justify-content: space-between; align-items: flex-start; }
.rt { font-size: 46px; font-weight: 700; letter-spacing: -0.03em; color: #111827; }
.rs { font-size: 24px; color: #4b5563; margin-top: 10px; font-weight: 500; }
.rbtns { display: flex; gap: 16px; }
.rbtns span { height: 68px; padding: 0 34px; border-radius: 12px; font-size: 26px; font-weight: 700; display: flex; align-items: center; }
#rej { background: #fff; color: #111827; box-shadow: inset 0 0 0 1.5px #d1d5db; }
#apr { background: #0b67a3; color: #fff; }
.rrow { position: absolute; left: 56px; right: 56px; height: 120px; border-top: 1px solid #e5e7eb; display: flex; align-items: center; opacity: 0; }
.rl { width: 280px; flex: none; font-size: 26px; font-weight: 650; color: #6b7280; }
.rv { flex: 1; display: flex; align-items: center; gap: 22px; font-size: 27px; color: #1f2937; font-weight: 500; line-height: 1.35; }
.rv b { font-weight: 700; color: #111827; }
.tbar { position: relative; height: 46px; width: 760px; border-radius: 8px; background: #f1f3f6; overflow: hidden; display: flex; }
.tbar i { display: flex; align-items: center; justify-content: center; height: 100%; font-style: normal; font-size: 20px; font-weight: 700; color: #fff; }
.tsec { font-size: 26px; color: #4b5563; font-variant-numeric: tabular-nums; }
#rr1 .tsec { color: #111827; font-weight: 700; }

/* 4 · the console: a browser window that plays the real recording; the camera moves over it */
#console { position: absolute; inset: 0; opacity: 0; }
#cam { position: absolute; left: 0; top: 0; width: 1920px; height: 1080px; transform-origin: 0 0; will-change: transform; }
#win { position: absolute; left: {WX}px; top: {WY}px; width: {DW}px; height: {WH}px; border-radius: 14px; overflow: hidden; background: #fff;
  box-shadow: 0 0 0 1px rgba(0,0,0,.10), 0 40px 90px rgba(0,0,0,.16); }
.wbar { height: {BARH}px; display: flex; align-items: center; gap: 9px; padding: 0 18px; background: #ececf0; border-bottom: 1px solid #dedee3; }
.dot { width: 13px; height: 13px; border-radius: 50%; display: block; flex: none; }
.d1 { background: #ff5f57; } .d2 { background: #febc2e; } .d3 { background: #28c840; }
.wttl { flex: 1; text-align: center; font-size: 15px; font-weight: 600; color: #505055; margin-right: 60px; }
#screen { position: relative; width: {DW}px; height: {DH}px; background: #f3f4f6; }
#rec { position: absolute; left: 0; top: 0; width: {RW}px; height: {RH}px; transform: scale({K}); transform-origin: 0 0; }
.seg { position: absolute; left: 0; top: 0; width: {RW}px; height: {RH}px; }
#cursor { position: absolute; left: 0; top: 0; width: 30px; height: 30px; z-index: 5; }
#ripple { position: absolute; left: 0; top: 0; width: 64px; height: 64px; margin: -32px 0 0 -32px; border-radius: 50%; z-index: 4;
  border: 3px solid rgba(37,99,235,.85); background: rgba(37,99,235,.12); opacity: 0; display: block; }
.hud { position: absolute; left: 0; right: 0; bottom: 46px; display: flex; justify-content: center; z-index: 9; }
.hudpill { position: relative; height: 76px; width: 760px; border-radius: 38px; background: rgba(255,255,255,.94); opacity: 0;
  box-shadow: 0 0 0 1px rgba(0,0,0,.07), 0 18px 40px rgba(0,0,0,.14); }
.cap { position: absolute; inset: 0; display: flex; align-items: center; justify-content: center; gap: 14px; font-size: 30px; font-weight: 650;
  letter-spacing: -0.01em; opacity: 0; }
.cap b { min-width: 40px; height: 40px; padding: 0 10px; border-radius: 20px; background: #2563eb; color: #fff; font-size: 22px; display: flex; align-items: center; justify-content: center; }
.cap b.ok { background: #15803d; }
.ff { position: absolute; top: 44px; left: 0; right: 0; margin: 0 auto; width: fit-content; height: 64px; padding: 0 28px; border-radius: 32px; z-index: 9;
  background: #1d1d1f; color: #fff; display: flex; align-items: center; gap: 14px; font-size: 26px; font-weight: 600; opacity: 0; }
.ff svg { width: 30px; height: 30px; display: block; }

/* 4 · results */
.rk { position: absolute; left: 150px; top: 150px; opacity: 0; }
#l1 { font-size: 68px; }
#n26 { position: absolute; left: 140px; top: 250px; font-size: 250px; font-weight: 750; letter-spacing: -0.06em; color: #15803d; line-height: 1;
  font-variant-numeric: tabular-nums; opacity: 0; }
#n26l { position: absolute; left: 150px; top: 540px; width: 640px; font-size: 34px; line-height: 1.35; color: #3a3a3c; font-weight: 500; opacity: 0; }
#n26l b { color: #1d1d1f; font-weight: 700; }
#chart { position: absolute; left: 900px; top: 230px; width: 880px; height: 600px; }
.leg { position: absolute; left: 0; top: 0; display: flex; gap: 30px; font-size: 22px; font-weight: 600; color: #3a3a3c; opacity: 0; }
.leg span { display: flex; align-items: center; gap: 10px; }
.leg i { width: 18px; height: 18px; border-radius: 4px; display: block; }
.bar { position: absolute; bottom: 120px; width: 15px; border-radius: 4px 4px 0 0; transform-origin: 50% 100%; display: block; }
.bar.o { background: #c7c7cc; } .bar.n { background: #2563eb; }
.base { position: absolute; left: 0; right: 0; bottom: 118px; height: 2px; background: #d2d2d7; display: block; }
.ck { position: absolute; bottom: 74px; width: 32px; height: 32px; margin-left: -16px; border-radius: 50%; background: #15803d; color: #fff;
  font-size: 19px; font-weight: 800; display: flex; align-items: center; justify-content: center; opacity: 0; }
#all20 { position: absolute; left: 0; right: 0; bottom: 0; text-align: center; font-size: 40px; font-weight: 700; color: #15803d; opacity: 0; }
.cl { position: absolute; bottom: 136px; font-size: 18px; color: #86868b; font-weight: 600; }
#tripsk { position: absolute; left: 150px; top: 290px; opacity: 0; }
#trips { position: absolute; left: 140px; top: 360px; display: flex; align-items: baseline; gap: 34px; font-size: 190px; font-weight: 750;
  letter-spacing: -0.055em; line-height: 1; font-variant-numeric: tabular-nums; opacity: 0; }
#trips .from { color: #aeaeb2; }
#trips .arr { font-size: 120px; color: #aeaeb2; font-weight: 500; }
#tripsl { position: absolute; left: 150px; top: 600px; width: 700px; font-size: 32px; line-height: 1.4; color: #3a3a3c; font-weight: 500; opacity: 0; }
#dots { position: absolute; left: 1010px; top: 300px; width: 780px; height: 400px; display: block; }

/* 5 · how it fits */
.fit { position: absolute; top: 260px; width: 600px; height: 330px; border-radius: 36px; background: #fff; opacity: 0;
  box-shadow: 0 0 0 1px rgba(0,0,0,.06), 0 24px 50px rgba(0,0,0,.09); display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 18px; }
.fit h3 { font-size: 44px; font-weight: 700; letter-spacing: -0.03em; }
.fit p { font-size: 26px; color: #6e6e73; font-weight: 500; }
#fitA { left: 200px; } #fitB { left: 1120px; }
#arrow { position: absolute; left: 820px; top: 393px; width: 280px; height: 64px; opacity: 0; }
#arrowl { position: absolute; left: 790px; top: 350px; width: 340px; text-align: center; font-size: 22px; font-weight: 700; color: #2563eb; opacity: 0; }
#never { position: absolute; left: 1192px; top: 630px; width: 440px; height: 64px; border-radius: 32px; background: #1d1d1f; color: #fff;
  font-size: 26px; font-weight: 650; display: flex; align-items: center; justify-content: center; gap: 12px; opacity: 0; }
#next { position: absolute; left: 0; right: 0; top: 790px; text-align: center; opacity: 0; }
#next span { display: inline-flex; align-items: center; gap: 16px; height: 84px; padding: 0 40px; border-radius: 42px; background: #2563eb; color: #fff;
  font-size: 34px; font-weight: 650; box-shadow: 0 18px 40px rgba(37,99,235,.28); }

/* 6 · end card */
.ename { font-size: 128px; font-weight: 700; letter-spacing: -0.05em; line-height: 1; margin-top: 24px; }
.team { font-size: 36px; font-weight: 600; color: #3a3a3c; margin-top: 34px; }
.school { font-size: 28px; color: #6e6e73; margin-top: 12px; font-weight: 500; }
.url { margin-top: 40px; }
.url span { display: inline-flex; align-items: center; height: 64px; padding: 0 32px; border-radius: 32px; background: #1d1d1f; color: #fff; font-size: 28px; font-weight: 600; }
.credit { position: absolute; left: 0; right: 0; bottom: 48px; text-align: center; font-size: 23px; color: #86868b; font-weight: 500; }
</style></head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-width="1920" data-height="1080" data-duration="{TOTAL}">
  <div class="bg"></div>
  <!--AUDIO-->

  <section id="s1" class="scene clip" data-start="0" data-duration="{S1_LEN}" data-track-index="3">
    <div id="lines"><div class="line" id="l0"></div><div class="line" id="l1"></div></div>
    <div id="road"><i id="roadbar" style="display:block"></i><!--ROAD--><div id="roadname">Stevens Creek Blvd</div></div>
  </section>

  <section id="s2" class="scene clip" data-start="{S2}" data-duration="{S2_LEN}" data-track-index="4">
    <div class="center" id="s2c">
      <svg class="mark" id="mark1" width="92" height="184" viewBox="0 0 20 40"><rect x="0" y="0" width="20" height="40" rx="6"/>
        <circle cx="10" cy="8.5" r="4.2" fill="#ff5f57"/><circle cx="10" cy="20" r="4.2" fill="#febc2e"/><circle cx="10" cy="31.5" r="4.2" fill="#28c840"/></svg>
      <div class="name" id="name1">Signal Learner</div>
      <div class="chips"><div class="chip" id="ch0"><b>1</b>Learns from sensors</div><div class="chip" id="ch1"><b>2</b>Practices on a copy</div>
        <div class="chip" id="ch2"><b>3</b>Hands the engineer a plan</div></div>
    </div>
  </section>

  <section id="s3" class="scene clip" data-start="{H}" data-duration="{H_LEN}" data-track-index="8">
    <div id="steps">
      <div class="st" id="st0"><b>1</b>Watch</div><i class="stl"><i id="stf0"></i></i>
      <div class="st" id="st1"><b>2</b>Learn</div><i class="stl"><i id="stf1"></i></i>
      <div class="st" id="st2"><b>3</b>Practice</div><i class="stl"><i id="stf2"></i></i>
      <div class="st" id="st3"><b>4</b>Recommend</div>
    </div>
    <svg id="conn" viewBox="0 0 1920 1080"></svg>
    <div class="hcard" id="mapB"><div class="ht">Practice copy<span class="tag">SUMO</span></div><div class="mapbox" id="mapBbox"></div></div>
    <div class="hcard" id="mapA"><div class="ht">Wolfe Road</div><div class="mapbox" id="mapAbox"><!--MAP--></div>
      <div id="hidden"><span class="pillnote"><svg viewBox="0 0 24 24"><rect x="5" y="10.5" width="14" height="10" rx="2.5" fill="#3a3a3c"/>
        <path d="M8.5 10.5 V8 a3.5 3.5 0 0 1 7 0 V10.5" stroke="#3a3a3c" stroke-width="2.2" fill="none"/></svg>True traffic hidden</span></div></div>
    <div class="hcard" id="panel">
      <div class="ph" id="ph0">Sensor counts</div><div class="ph" id="ph1">Cars per direction, every 15 minutes</div>
      <div id="clock"><span id="eve">Evening 1 of 3</span><span id="clk">4:30 PM</span></div>
      <div id="legend"><span><i style="background:#1d4ed8"></i>From north</span><span><i style="background:#60a5fa"></i>South</span>
        <span><i style="background:#a5c8fb"></i>East</span><span><i style="background:#d6e6fd"></i>West</span></div>
      <div class="pillnote" id="oldrun"><i></i>Old timing running</div>
      <div id="rows"></div>
      <div id="qax"></div>
    </div>
    <div id="feedarrow"><div>Sensor counts only</div><svg viewBox="0 0 460 50"><path id="fap" d="M8 25 L440 25" stroke="#f4d9ae" stroke-width="5"
      stroke-linecap="round" fill="none"/><path d="M428 9 L448 25 L428 41" stroke="#d97706" stroke-width="5" stroke-linecap="round"
      stroke-linejoin="round" fill="none"/></svg></div>
    <div class="hcard" id="chart2">
      <div class="c2h">Timing plans tried on the copy</div><div id="tryn">Try 0 of 150</div>
      <svg id="plot" viewBox="0 0 1020 560"></svg>
      <div id="locks"><span class="lab" id="lkl">Fixed:</span>
        <span class="lk" id="lk0"><svg viewBox="0 0 24 24"><rect x="5" y="10.5" width="14" height="10" rx="2.5" fill="#1d1d1f"/><path d="M8.5 10.5 V8 a3.5 3.5 0 0 1 7 0 V10.5" stroke="#1d1d1f" stroke-width="2.2" fill="none"/></svg>Phase order</span>
        <span class="lk" id="lk1"><svg viewBox="0 0 24 24"><rect x="5" y="10.5" width="14" height="10" rx="2.5" fill="#1d1d1f"/><path d="M8.5 10.5 V8 a3.5 3.5 0 0 1 7 0 V10.5" stroke="#1d1d1f" stroke-width="2.2" fill="none"/></svg>Clearance</span>
        <span class="lk" id="lk2"><svg viewBox="0 0 24 24"><rect x="5" y="10.5" width="14" height="10" rx="2.5" fill="#1d1d1f"/><path d="M8.5 10.5 V8 a3.5 3.5 0 0 1 7 0 V10.5" stroke="#1d1d1f" stroke-width="2.2" fill="none"/></svg>Minimum greens</span>
        <span class="lk" id="saved"><svg viewBox="0 0 24 24"><path d="M5 12.5 L10 17.5 L19 7" stroke="#15803d" stroke-width="2.8" stroke-linecap="round" stroke-linejoin="round" fill="none"/></svg>All 150 tries saved</span>
      </div>
    </div>
    <div id="plan"><h4>The best plan</h4>
      <p>Every light's round<b>64.9 s → 87.7 s</b></p>
      <p>Busiest directions<b>up to 17 s more green</b></p>
      <p>Phase order, clearance, minimum greens<b>same</b></p></div>
    <div id="rcard">
      <div class="rhead"><div><div class="rt">Wolfe Road: new timing</div><div class="rs">I-280 north ramps, one round at evening rush</div></div>
        <div class="rbtns"><span id="rej">Reject</span><span id="apr">Approve</span></div></div>
      <div class="rrow" id="rr0" style="top:230px"><div class="rl">Old timing</div><div class="rv"><div class="tbar" id="tb0"></div><span class="tsec">64.9 s</span></div></div>
      <div class="rrow" id="rr1" style="top:350px"><div class="rl">New timing</div><div class="rv"><div class="tbar" id="tb1"></div><span class="tsec">87.7 s</span></div></div>
      <div class="rrow" id="rr2" style="top:470px"><div class="rl">Reason</div><div class="rv"><span><b>+14 s green</b> for the busiest direction: a learned peak of 502 cars per 15 minutes</span></div></div>
      <div class="rrow" id="rr3" style="top:590px"><div class="rl">Expected effect</div><div class="rv"><span>Delay score <b>137.6 s → 79.6 s</b>, forecast on the practice copy</span></div></div>
    </div>
  </section>

  <div id="console">
    <div id="cam">
      <div id="win"><div class="wbar"><i class="dot d1"></i><i class="dot d2"></i><i class="dot d3"></i><span class="wttl">Signal Learner · Engineer console</span></div>
        <div id="screen"><div id="rec"><!--VIDEO--></div></div></div>
      <i id="ripple"></i>
      <svg id="cursor" viewBox="0 0 30 30"><path d="M3 2 L3 24 L9 18.5 L13 27.5 L17 25.8 L13.2 17 L21 17 Z" fill="#111" stroke="#fff" stroke-width="2" stroke-linejoin="round"/></svg>
    </div>
    <div class="ff" id="ff0"><svg viewBox="0 0 30 30"><path d="M4 6 L15 15 L4 24 Z M15 6 L26 15 L15 24 Z" fill="#fff"/></svg>Fast-forward</div>
    <div class="ff" id="ff1"><svg viewBox="0 0 30 30"><path d="M4 6 L15 15 L4 24 Z M15 6 L26 15 L15 24 Z" fill="#fff"/></svg>Fast-forward to 6 PM</div>
    <div class="hud"><div class="hudpill" id="hud">
      <div class="cap" id="cap0"><b>1</b>The problem</div>
      <div class="cap" id="cap1"><b>2</b>The fix</div>
      <div class="cap" id="cap2"><b>3</b>The proof: a live simulation</div>
      <div class="cap" id="cap3"><b class="ok">✓</b>The engineer decides</div>
      <div class="cap" id="cap4"><b class="ok">✓</b>De Anza: keep the old timing</div>
    </div></div>
  </div>

  <section id="s4" class="scene clip" data-start="{S4}" data-duration="{S4_LEN}" data-track-index="5">
    <div id="r1">
      <div class="rk"><span class="pillnote"><i></i>What we found, in simulation</span></div>
      <div id="n26">−26%</div>
      <div id="n26l"><b>Lower delay score</b> on Wolfe Road, over 20 test evenings it never practiced on.</div>
      <div id="chart"><div class="leg" id="leg"><span><i style="background:#c7c7cc"></i>Old timing</span><span><i style="background:#2563eb"></i>Signal Learner</span></div>
        <i class="base"></i><!--BARS--><div id="all20">Lower on all 20 evenings</div></div>
    </div>
    <div id="r2">
      <div class="kicker" id="tripsk">Trips that never finished, per evening</div>
      <div id="trips"><span class="from">968</span><span class="arr">→</span><span id="tn">968</span></div>
      <div id="tripsl">Average over the same 20 test evenings on Wolfe Road.</div>
      <canvas id="dots" width="1560" height="800"></canvas>
    </div>
  </section>

  <section id="s5" class="scene clip" data-start="{S5}" data-duration="{S5_LEN}" data-track-index="6">
    <div class="fit" id="fitA"><svg width="44" height="88" viewBox="0 0 20 40"><rect x="0" y="0" width="20" height="40" rx="6" fill="#3a3a3c"/>
        <circle cx="10" cy="8.5" r="4.2" fill="#ff5f57"/><circle cx="10" cy="20" r="4.2" fill="#febc2e"/><circle cx="10" cy="31.5" r="4.2" fill="#28c840"/></svg>
      <h3>The City's system</h3><p>keeps running the lights</p></div>
    <div id="arrowl">reads data only</div>
    <svg id="arrow" viewBox="0 0 280 64"><path id="arrowp" d="M14 32 L262 32" stroke="#2563eb" stroke-width="6" stroke-linecap="round" stroke-dasharray="14 14" fill="none"/>
      <path id="arrowh" d="M250 14 L270 32 L250 50" stroke="#2563eb" stroke-width="6" stroke-linecap="round" stroke-linejoin="round" fill="none"/></svg>
    <div class="fit" id="fitB"><svg width="44" height="88" viewBox="0 0 20 40"><rect x="0" y="0" width="20" height="40" rx="6" fill="#1d1d1f"/>
        <circle cx="10" cy="8.5" r="4.2" fill="#ff5f57"/><circle cx="10" cy="20" r="4.2" fill="#febc2e"/><circle cx="10" cy="31.5" r="4.2" fill="#28c840"/></svg>
      <h3>Signal Learner</h3><p>sits beside it, recommends only</p></div>
    <div id="never">Never touches a light</div>
    <div id="next"><span>Next: test it on Cupertino's real timing</span></div>
  </section>

  <section id="s6" class="scene clip" data-start="{S6}" data-duration="{S6_LEN}" data-track-index="7">
    <div class="center" id="s6c">
      <svg class="mark" id="mark2" width="66" height="132" viewBox="0 0 20 40"><rect x="0" y="0" width="20" height="40" rx="6"/>
        <circle cx="10" cy="8.5" r="4.2" fill="#ff5f57"/><circle cx="10" cy="20" r="4.2" fill="#febc2e"/><circle cx="10" cy="31.5" r="4.2" fill="#28c840"/></svg>
      <div class="ename" id="e1">Signal Learner</div>
      <div class="team" id="e2">Saarth Ranka · Advaita Gupta · Prithvi Balasubramanian</div>
      <div class="school" id="e3">Monta Vista High School</div>
      <div class="url" id="e4"><span>github.com/SaarthurR/cupertino-signal-lab</span></div>
    </div>
    <div class="credit" id="e5" data-layout-ignore>All results in simulation. Maps: © OpenStreetMap contributors. Traffic counts: VTA, 2024 CMP Monitoring and Conformance Report.<br>Music: “Wholesome” Kevin MacLeod (incompetech.com), CC BY 4.0</div>
  </section>
</div>

<script>
const D = /*DATA*/{};
const tl = gsap.timeline({ paused: true });
const $ = id => document.getElementById(id);
const soft = 'power3.out', io = 'power3.inOut';
const norm = s => s.toLowerCase().replace(/[^a-z0-9%.]/g, '');
// global time a word starts in a voice line (n-th match)
const w = (k, word, n = 0) => { const hits = D.WD[k].filter(([x]) => norm(x).startsWith(norm(word)));
  if (!hits[n]) throw new Error(`no word ${word} in ${k}`); return D.V[k] + hits[n][1]; };
const vEnd = k => D.V[k] + D.L[k];
// recording time -> global time
const g = r => { for (const s of D.SEG) if (r >= s.m0 - 1e-6 && r <= s.m0 + s.dur * s.rate + 1e-6) return s.g0 + (r - s.m0) / s.rate;
  throw new Error('recording time not on screen: ' + r); };
const E = D.EV, B = D.BOX, ctr = k => [B[k][0] + B[k][2] / 2, B[k][1] + B[k][3] / 2];
const fadeIn = (el, at, d = 0.4, y = 16) => tl.fromTo(el, { opacity: 0, y }, { opacity: 1, y: 0, duration: d, ease: soft }, at);
const fadeOut = (el, at, d = 0.3) => tl.to(el, { opacity: 0, duration: d, ease: 'power2.in' }, at);

// words written on as they are spoken
const writeOn = (el, k, text, from = 0) => { const words = text.split(' ');
  el.innerHTML = words.map(x => `<span class="w">${x}</span>`).join(' ');
  const spans = el.querySelectorAll('.w'), wd = D.WD[k];
  tl.set(el, { opacity: 1 }, D.V[k] + wd[from][1] - 0.1);
  spans.forEach((s, i) => { const at = D.V[k] + wd[Math.min(from + i, wd.length - 1)][1] - 0.06;
    tl.fromTo(s, { opacity: 0, y: 18, filter: 'blur(8px)' }, { opacity: 1, y: 0, filter: 'blur(0px)', duration: 0.38, ease: soft, immediateRender: true }, at); }); };

// ---------- 1 · the problem ----------
{ writeOn($('l0'), 'hook', 'Every evening, Stevens Creek Boulevard backs up.');
  tl.to('#l0', { opacity: 0, y: -20, filter: 'blur(10px)', duration: 0.35, ease: 'power2.in' }, D.V.work - 0.4);
  const s1 = 'Traffic keeps changing, but signal timing stays the same until an engineer redoes it.';
  writeOn($('l1'), 'work', s1);
  document.querySelectorAll('.sig').forEach((s, i) => tl.fromTo(s, { scale: 1 }, { scale: 1.25, duration: 0.25, yoyo: true, repeat: 1, ease: 'power2.out' }, 0.3 + i * 0.09));
  // the queue grows from De Anza back toward Glenbrook while he talks
  document.querySelectorAll('.car').forEach((c, i) => tl.fromTo(c, { x: 2000 - parseFloat(c.style.left) }, { x: 0, duration: 1.3, ease: 'power3.out' }, 0.9 + i * 0.16));
  tl.to('#s1 > *', { opacity: 0, y: -30, filter: 'blur(14px)', duration: 0.45, ease: 'power2.in' }, D.S2 - 0.45); }

// ---------- 2 · name ----------
{ const N = D.S2;
  tl.fromTo('#mark1', { opacity: 0, scale: 0.6, y: 20 }, { opacity: 1, scale: 1, y: 0, duration: 0.7, ease: 'back.out(1.6)' }, N + 0.05);
  tl.fromTo('#name1', { opacity: 0, y: 30, filter: 'blur(12px)' }, { opacity: 1, y: 0, filter: 'blur(0px)', duration: 0.6, ease: soft }, N + 0.2);
  [['learns', 0], ['practices', 0], ['hands', 0]].forEach(([x, n], i) =>
    tl.fromTo('#ch' + i, { opacity: 0, y: 24, scale: 0.94 }, { opacity: 1, y: 0, scale: 1, duration: 0.5, ease: 'back.out(1.6)' }, w('name', x, n) - 0.1));
  const lights = document.querySelectorAll('#mark1 circle');
  ['learns', 'practices', 'hands'].forEach((x, i) => lights.forEach((c, j) =>
    tl.to(c, { opacity: j === i ? 1 : 0.22, duration: 0.3, ease: soft }, w('name', x) - 0.1)));
  tl.fromTo('#s2c', { scale: 1 }, { scale: 1.06, duration: D.H - 0.55 - (N + 0.6), ease: 'none' }, N + 0.6);
  tl.to('#s2c', { y: -140, scale: 0.92, opacity: 0, filter: 'blur(12px)', duration: 0.6, ease: 'power3.in' }, D.H - 0.55); }

// ---------- 3 · how it works ----------
{ const H = D.H, M = D.MAP, SITES = D.SITES, svgNS = 'http://www.w3.org/2000/svg';
  const mk = (tag, attrs, parent) => { const e = document.createElementNS(svgNS, tag); for (const k in attrs) e.setAttribute(k, attrs[k]); parent.appendChild(e); return e; };
  const end = k => D.V[k] + D.L[k];
  // map point (metres) -> page px inside a map card at left x
  const [vx, vy, vw, vh] = M.view, s = Math.min(520 / vw, 756 / vh), ox = (520 - vw * s) / 2, oy = (756 - vh * s) / 2;
  const mp = (x, y, left = 150) => [left + ox + (x - vx) * s, 170 + 84 + oy + (y - vy) * s];
  // the copy is the same map
  const mapSvgA = document.querySelector('#mapAbox svg'), mapSvgB = mapSvgA.cloneNode(true);
  $('mapBbox').appendChild(mapSvgB);
  mapSvgB.querySelectorAll('.sn').forEach(e => e.remove());
  // labels, left of each light
  [['mapA', 150], ['mapB', 150]].forEach(([id, left]) => M.sig.forEach(([n, x, y]) => { const [px, py] = mp(x, y, 0);
    const d = document.createElement('div'); d.className = 'ml'; d.textContent = n; d.style.left = (px - 24) + 'px'; d.style.top = (py - 170) + 'px'; $(id).appendChild(d); }));
  // sensor pulses: one soft ring per light per evening
  const rings = M.sig.map(([, x, y]) => mk('circle', { class: 'ring', cx: x, cy: y, r: 20 }, mapSvgA));

  // stepper
  D.STEPS.forEach((at, i) => {
    tl.to(`#st${i}`, { color: '#1d1d1f', duration: 0.35, ease: soft }, at - 0.1);
    tl.to(`#st${i} b`, { backgroundColor: '#2563eb', color: '#fff', boxShadow: 'inset 0 0 0 2px #2563eb', duration: 0.35, ease: soft }, at - 0.1);
    if (i) { tl.to(`#stf${i - 1}`, { scaleX: 1, duration: 0.5, ease: io }, at - 0.45);
      tl.to(`#st${i - 1}`, { color: '#6e6e73', duration: 0.35, ease: soft }, at - 0.1);
      tl.to(`#st${i - 1} b`, { backgroundColor: '#1d1d1f', boxShadow: 'inset 0 0 0 2px #1d1d1f', duration: 0.35, ease: soft }, at - 0.1); } });
  tl.fromTo('#s3', { scale: 1 }, { scale: 1.03, duration: D.C - H, ease: 'sine.inOut' }, H);
  tl.fromTo('#steps', { opacity: 0, y: -16 }, { opacity: 1, y: 0, duration: 0.5, ease: soft }, H);

  // ---- 1 · watch: the road, its sensors, counts climbing over three evenings while the old timing runs
  tl.fromTo('#mapA', { opacity: 0, y: 40 }, { opacity: 1, y: 0, duration: 0.7, ease: soft }, H + 0.1);
  tl.fromTo('#panel', { opacity: 0, y: 40 }, { opacity: 1, y: 0, duration: 0.7, ease: soft }, H + 0.25);
  tl.fromTo('#mapA .sens .sn', { opacity: 0, scale: 0, transformOrigin: '50% 50%', transformBox: 'fill-box' },
    { opacity: 1, scale: 1, duration: 0.4, ease: soft, stagger: 0.006 }, D.V.watch + 0.4);
  const rowsEl = $('rows'), maxQ = Math.max(...SITES.flatMap(n => D.PAT[n].map(q => q.reduce((a, b) => a + b, 0))));
  const SH = ['#1d4ed8', '#60a5fa', '#a5c8fb', '#d6e6fd'];
  SITES.forEach((n, r) => { const row = document.createElement('div'); row.className = 'row'; row.style.top = (160 + r * 118) + 'px';
    row.innerHTML = `<div class="rn">${n}</div><div class="rb">${D.PAT[n].map((q, i) => `<div class="qb" style="left:${i * 62}px">${q.map((v, j) =>
      `<i style="height:${(v / maxQ * 92).toFixed(1)}px;background:${SH[j]}"></i>`).join('')}</div>`).join('')}</div><div class="rc"><span id="rc${r}">0</span><small>cars</small></div>`;
    rowsEl.appendChild(row); });
  ['4:30', '5:00', '5:30', '6:00', '6:30 PM'].forEach((x, i) => { const sp = document.createElement('span'); sp.textContent = x; sp.style.left = (i * 124 - 2) + 'px'; $('qax').appendChild(sp); });
  tl.fromTo('.row', { opacity: 0, x: 24 }, { opacity: 1, x: 0, duration: 0.5, ease: soft, stagger: 0.08 }, H + 0.5);
  fadeIn('#oldrun', w('watch', 'old') - 0.15, 0.4, 10);
  // connectors from each light to its row
  const conn = $('conn');
  const lines = SITES.map((n, r) => { const [, x, y] = M.sig.find(([m]) => m === n), [px, py] = mp(x, y), ry = 170 + 160 + r * 118 + 59;
    const p = mk('path', { d: `M${px + 12} ${py} C ${px + 160} ${py}, ${750 - 140} ${ry}, 750 ${ry}` }, conn); const len = p.getTotalLength();
    p.style.strokeDasharray = len; p.style.strokeDashoffset = len; return p; });
  tl.to(lines, { strokeDashoffset: 0, duration: 0.8, ease: io, stagger: 0.07 }, w('watch', 'sensor') - 0.2);
  const w0 = w('watch', 'watches') + 0.1, w1 = end('watch') + 0.3, ticker = { p: 0 };
  const fmt = v => v.toLocaleString('en-US');
  const tick = () => { const i = Math.min(71, Math.floor(ticker.p * 72)), e = Math.floor(i / 24), m = (i % 24 + 1) * 5, hh = 4 + Math.floor((30 + m) / 60), mm = (30 + m) % 60;
    $('clk').textContent = `${hh}:${String(mm).padStart(2, '0')} PM`; $('eve').textContent = `Evening ${e + 1} of 3`;
    SITES.forEach((n, r) => { $('rc' + r).textContent = ticker.p > 0 ? fmt(D.CUM[n][i]) : '0'; }); };
  tl.fromTo(ticker, { p: 0 }, { p: 1, duration: w1 - w0, ease: 'none', immediateRender: false, onUpdate: tick }, w0);
  [0, 1, 2].forEach(e => rings.forEach((c, i) => tl.fromTo(c, { attr: { r: 18 }, opacity: 0.7 }, { attr: { r: 70 }, opacity: 0, duration: 1.2, ease: 'power2.out', immediateRender: false },
    w0 + e * (w1 - w0) / 3 + i * 0.05)));

  // ---- 2 · learn: the counts become a pattern, 15-minute bars per direction
  const lA = w('learn', 'pattern') - 0.2;
  tl.to('#ph0', { opacity: 0, y: -10, duration: 0.3, ease: 'power2.in' }, lA - 0.3);
  tl.to(['#clock', '#oldrun'], { opacity: 0, duration: 0.3, ease: 'power2.in' }, lA - 0.3);
  tl.fromTo('#ph1', { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.4, ease: soft }, lA);
  fadeIn('#legend', w('learn', 'each') - 0.2, 0.4, 8);
  tl.to('.rc', { opacity: 0.35, duration: 0.4, ease: soft }, lA);
  document.querySelectorAll('.row').forEach((row, r) => tl.to(row.querySelectorAll('.qb'), { scaleY: 1, duration: 0.6, ease: soft, stagger: 0.07 }, lA + 0.15 + r * 0.1));
  fadeIn('#qax', w('learn', 'fifteen') - 0.2, 0.4, 8);
  // and a practice copy of the road: the map slides out into a copy with cars on it
  const cA = w('copy', 'builds') - 0.3;
  tl.to(['#panel'], { opacity: 0, x: 40, filter: 'blur(8px)', duration: 0.45, ease: 'power2.in' }, cA - 0.2);
  tl.to(lines, { opacity: 0, duration: 0.3, ease: 'power2.in' }, cA - 0.2);
  tl.fromTo('#mapB', { opacity: 1, x: 0 }, { x: 1100, duration: 1.1, ease: io, immediateRender: false }, cA + 0.2);
  tl.set('#mapB', { opacity: 1 }, cA + 0.2);
  // the copy's roads draw themselves in as it slides out
  const roadsB = mapSvgB.querySelectorAll('g path');
  roadsB.forEach(p => { p.setAttribute('pathLength', 1); p.style.strokeDasharray = '1 1'; p.style.strokeDashoffset = 1; });
  tl.to(roadsB, { strokeDashoffset: 0, duration: 1.1, ease: io, stagger: 0.008 }, cA + 0.35);
  tl.fromTo(mapSvgB.querySelectorAll('.sg'), { opacity: 0 }, { opacity: 1, duration: 0.3, ease: soft, stagger: 0.08 }, cA + 1.2);
  tl.fromTo('#feedarrow', { opacity: 0 }, { opacity: 1, duration: 0.5, ease: soft }, cA + 1.0);
  // sensor counts travel along the arrow into the copy
  const fsvg = document.querySelector('#feedarrow svg'), pk = [0, 1, 2, 3, 4].map(() => mk('circle', { r: 7, cy: 25, cx: 8, fill: '#d97706', opacity: 0 }, fsvg)), fl = { t: 0 };
  const movePk = () => pk.forEach((c, i) => { const u = (fl.t * 0.55 + i / pk.length) % 1;
    c.setAttribute('cx', (8 + u * 420).toFixed(1)); c.setAttribute('opacity', (Math.min(1, fl.t * 3) * Math.min(1, u * 6, (1 - u) * 6)).toFixed(3)); });
  const pk0 = cA + 1.2, pk1 = D.V.practice - 0.6;
  tl.fromTo(fl, { t: 0 }, { t: pk1 - pk0, duration: pk1 - pk0, ease: 'none', immediateRender: false, onUpdate: movePk }, pk0);
  fadeIn('#hidden', w('copy', 'never') - 0.1, 0.45, 12);
  // cars running both ways on the copy, deterministic in time
  const carsG = mapSvgB.querySelector('.cars'), NC = 16, cars = [];
  for (let i = 0; i < NC; i++) cars.push(mk('circle', { r: 14, cx: M.mx, cy: 0, opacity: 0 }, carsG));
  const ylo = vy + 30, yhi = vy + vh - 30, flow = { t: 0 };
  const moveCars = () => cars.forEach((c, i) => { const dir = i % 2 ? 1 : -1, u = (flow.t * 0.09 + i / NC) % 1;
    c.setAttribute('cy', (dir > 0 ? ylo + u * (yhi - ylo) : yhi - u * (yhi - ylo)).toFixed(1));
    c.setAttribute('cx', (M.mx + dir * 5).toFixed(1)); c.setAttribute('opacity', flow.t > 0 ? Math.min(1, flow.t * 2) : 0); });
  const carsFrom = w('copy', 'practice') + 0.5, carsTo = end('card');
  tl.fromTo(flow, { t: 0 }, { t: carsTo - carsFrom, duration: carsTo - carsFrom, ease: 'none', immediateRender: false, onUpdate: moveCars }, carsFrom);

  // ---- 3 · practice: 150 tries on the copy, inside fixed limits
  const pA = D.V.practice - 0.35;
  tl.to(['#mapA', '#feedarrow', '#hidden'], { opacity: 0, x: -50, filter: 'blur(8px)', duration: 0.45, ease: 'power2.in' }, pA - 0.3);
  tl.to('#mapB', { x: 0, duration: 1.0, ease: io }, pA);
  tl.fromTo('#chart2', { opacity: 0, x: 40 }, { opacity: 1, x: 0, duration: 0.6, ease: soft }, pA + 0.45);
  const plot = $('plot'), PX0 = 138, PX1 = 980, BAND = 40, PY0 = 120, PY1 = 530, V0 = 70, V1 = 190;
  const xOf = i => PX0 + i / 149 * (PX1 - PX0), yOf = v => PY1 - (Math.min(v, V1) - V0) / (V1 - V0) * (PY1 - PY0);
  mk('line', { x1: PX0, x2: PX1, y1: PY1 + 14, y2: PY1 + 14, stroke: '#d2d2d7', 'stroke-width': 2 }, plot);
  mk('line', { x1: PX0, x2: PX1, y1: BAND + 26, y2: BAND + 26, stroke: '#ececf0', 'stroke-width': 2, 'stroke-dasharray': '4 8' }, plot);
  const tx = (x, y, t, a = {}) => { const e = mk('text', { x, y, 'font-size': 18, 'font-weight': 600, fill: '#86868b', ...a }, plot); e.textContent = t; return e; };
  tx(PX0 - 10, BAND + 6, 'Thrown out', { 'text-anchor': 'end', 'font-size': 17 });
  tx(PX0 - 10, PY0 + 6, 'Slower', { 'text-anchor': 'end' }); tx(PX0 - 10, PY1 + 6, 'Faster', { 'text-anchor': 'end' });
  tx(PX0, PY1 + 46, 'Try 1', {}); tx(PX1, PY1 + 46, 'Try 150', { 'text-anchor': 'end' });
  tx((PX0 + PX1) / 2, PY1 + 46, 'Delay score on the practice copy', { 'text-anchor': 'middle', fill: '#6e6e73' });
  // best so far: a staircase, revealed as the tries come in
  let best = Infinity, d = '', prevY = null; const bests = [];
  D.TRI.forEach((v, i) => { if (v < 1e8 && v < best) { best = v; bests.push(i); const x = xOf(i), y = yOf(v);
    d += prevY === null ? `M${x} ${y}` : ` L${x} ${prevY} L${x} ${y}`; prevY = y; } });
  d += ` L${PX1} ${prevY}`;
  const clip = mk('clipPath', { id: 'reveal' }, mk('defs', {}, plot)), clipR = mk('rect', { x: 0, y: 0, width: PX0, height: 560 }, clip);
  mk('path', { d, fill: 'none', stroke: '#2563eb', 'stroke-width': 4, 'stroke-linejoin': 'round', 'clip-path': 'url(#reveal)' }, plot);
  const t0 = w('practice', 'practices') + 0.15, t1 = end('limits') - 0.4, tOf = i => t0 + Math.acos(1 - 2 * (i + 0.5) / 150) / Math.PI * (t1 - t0);
  const dots = D.TRI.map((v, i) => v < 1e8
    ? mk('circle', { class: 'pt', cx: xOf(i), cy: yOf(v), r: bests.includes(i) ? 9 : 7, fill: bests.includes(i) ? '#2563eb' : '#aeaeb2' }, plot)
    : mk('path', { class: 'pt', d: `M${xOf(i) - 5} ${BAND - 5} l10 10 m0 -10 l-10 10`, stroke: '#c7c7cc', 'stroke-width': 3, 'stroke-linecap': 'round' }, plot));
  dots.forEach((e, i) => tl.fromTo(e, { opacity: 0 }, { opacity: 1, duration: 0.25, ease: soft }, tOf(i)));
  const cnt = { i: 0 };
  tl.fromTo(cnt, { i: 0 }, { i: 1, duration: t1 - t0, ease: 'sine.inOut', immediateRender: false,
    onUpdate: () => { $('tryn').textContent = `Try ${Math.max(1, Math.round(cnt.i * 150))} of 150`; } }, t0);
  tl.set('#tryn', { textContent: 'Try 0 of 150' }, 0);
  tl.fromTo(clipR, { attr: { width: PX0 } }, { attr: { width: PX1 + 20 }, duration: t1 - t0, ease: 'sine.inOut', immediateRender: false }, t0);
  // the best one
  const bi = bests[bests.length - 1], ring = mk('circle', { id: 'best140', cx: xOf(bi), cy: yOf(D.TRI[bi]), r: 22, fill: 'none', stroke: '#2563eb', 'stroke-width': 3 }, plot);
  tl.fromTo(ring, { opacity: 0, attr: { r: 40 } }, { opacity: 1, attr: { r: 20 }, duration: 0.6, ease: soft }, t1 + 0.1);
  // fixed limits, then every try saved
  fadeIn('#lkl', w('limits', 'phase') - 0.25, 0.35, 8);
  [['phase', 0], ['clearance', 1], ['minimum', 2]].forEach(([x, i]) => tl.fromTo('#lk' + i, { opacity: 0, y: 14, scale: 0.94 }, { opacity: 1, y: 0, scale: 1, duration: 0.45, ease: soft }, w('limits', x) - 0.12));
  tl.fromTo('#saved', { opacity: 0, y: 14, scale: 0.94 }, { opacity: 1, y: 0, scale: 1, duration: 0.45, ease: soft }, w('limits', 'saved') - 0.12);
  // why not a neural network: the best plan opens, and it reads like a timing sheet
  const qA = w('whynn', 'search') - 0.15;
  tl.to(dots.filter((_, i) => i !== bi), { opacity: 0.35, duration: 0.5, ease: soft }, qA - 0.2);
  tl.fromTo('#plan', { opacity: 0, scale: 0.9, x: 30 }, { opacity: 1, scale: 1, x: 0, duration: 0.6, ease: soft }, qA);
  tl.fromTo('#plan p', { opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.4, ease: soft, stagger: 0.25 }, qA + 0.3);

  // ---- 4 · recommend: one card, in the console's own look
  const rA = D.V.card - 0.35;
  tl.to(['#chart2', '#mapB'], { opacity: 0, scale: 0.96, filter: 'blur(10px)', duration: 0.5, ease: 'power2.in' }, rA - 0.3);
  tl.to('#plan', { opacity: 0, x: -200, y: -120, scale: 1.3, duration: 0.5, ease: 'power2.in' }, rA - 0.25);
  tl.fromTo('#rcard', { opacity: 0, scale: 0.94, y: 30 }, { opacity: 1, scale: 1, y: 0, duration: 0.7, ease: soft }, rA + 0.05);
  const seg = (el, parts, total) => { $(el).innerHTML = parts.map(([sec, col, lab]) => `<i style="width:${(sec / 87.7 * 760).toFixed(1)}px;background:${col}">${lab || ''}</i>`).join('');
    $(el).style.width = (total / 87.7 * 760).toFixed(1) + 'px'; };
  const Y = '#d4a20b', R = '#dc2626';
  seg('tb0', [[21, '#86cf9c', 21], [3.6, '#ead08a'], [10, '#8fbf9f', 10], [3.6, '#ead08a'], [2.6, '#ee9a9a'], [10, '#86cf9c', 10], [3.6, '#ead08a'], [2.5, '#ee9a9a']], 64.9);
  seg('tb1', [[34.9, '#16a34a', 35], [3.6, Y], [10.4, '#15803d', 10], [3.6, Y], [2.6, R], [15.8, '#16a34a', 16], [3.6, Y], [2.5, R]], 87.7);
  [['old', 0], ['new', 1], ['reason', 2], ['expected', 3]].forEach(([x, i]) => tl.fromTo('#rr' + i, { opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.45, ease: soft }, w('card', x) - 0.15));
  tl.fromTo('#tb1 i', { scaleX: 0, transformOrigin: '0 50%' }, { scaleX: 1, duration: 0.35, ease: soft, stagger: 0.05 }, w('card', 'new') - 0.05);
  tl.fromTo('#apr', { scale: 1, boxShadow: '0 0 0 0px rgba(11,103,163,.0)' }, { scale: 1.06, boxShadow: '0 0 0 8px rgba(11,103,163,.18)', duration: 0.35, ease: soft, yoyo: true, repeat: 1 }, w('card', 'approves') - 0.1);
  tl.fromTo('#rej', { scale: 1, boxShadow: 'inset 0 0 0 1.5px #d1d5db' }, { scale: 1.06, boxShadow: 'inset 0 0 0 1.5px #6b7280', duration: 0.35, ease: soft, yoyo: true, repeat: 1 }, w('card', 'rejects') - 0.1);
  tl.fromTo('#rcard', { scale: 1 }, { scale: 1.025, duration: D.C - 1.15 - (rA + 0.75), ease: 'none', immediateRender: false }, rA + 0.75);
  tl.to(['#rcard', '#steps'], { opacity: 0, y: -120, filter: 'blur(12px)', duration: 0.5, ease: 'power2.in' }, D.C - 1.15); }

// ---------- 3 · the console ----------
const G = D.GEO, K = G.K;
const P = (x, y) => [G.WX + x * K, G.WY + G.BARH + y * K];
let camNow = { x: 0, y: 0, scale: 1 }, camEnd = 0;
// moves never overlap: a move asked for before the last one ends waits for it
const camTo = (at, wx, wy, s, d, ease, dy = 0, over = 0) => { at = Math.max(at, camEnd);
  const WH = G.WH, DW = G.DW; wy -= dy / s;
  if (s * DW > 1920) wx = Math.min(Math.max(wx, G.WX + 960 / s), G.WX + DW - 960 / s); else wx = G.WX + DW / 2;
  if (s * WH > 1080) wy = Math.min(Math.max(wy, G.WY + 540 / s), G.WY + WH - 540 / s + over); else wy = G.WY + WH / 2;
  const to = { x: 960 - wx * s, y: 540 - wy * s, scale: s };
  tl.fromTo('#cam', { ...camNow }, { ...to, duration: d, ease, immediateRender: false }, at); camNow = to; camEnd = at + d; };
// look at recording point (x, y) at zoom s
const cam = (at, x, y, s, d = 1.2, ease = io, dy = 0, over = 0) => { const [wx, wy] = P(x, y); camTo(at, wx, wy, s, d, ease, dy, over); };
const wide = (at, s = 0.94, d = 1.2, ease = io) => camTo(at, 960, 540, s, d, ease);
let cur = { x: 0, y: 0 };
const curTo = (at, x, y, d = 0.75) => { const [wx, wy] = P(x, y), to = { x: wx, y: wy };
  tl.fromTo('#cursor', { ...cur }, { ...to, duration: d, ease: 'power2.inOut', immediateRender: false }, at); cur = to; };
// the cursor arrives as the button lights up in the recording, then presses it
const click = (key, recT) => { const at = g(recT ?? E[key]), [x, y] = ctr(key), [wx, wy] = P(x, y);
  curTo(at - 0.45 - 0.7, x, y, 0.7);
  tl.fromTo('#cursor', { scale: 1 }, { scale: 0.82, duration: 0.08, yoyo: true, repeat: 1, ease: 'power2.out', immediateRender: false, transformOrigin: '10% 8%' }, at);
  tl.fromTo('#ripple', { x: wx, y: wy, scale: 0.3, opacity: 0.95 }, { scale: 1.5, opacity: 0, duration: 0.55, ease: 'power2.out', immediateRender: false }, at);
  return at; };
const away = (at, dx = 60, dy = 160) => curTo(at, (cur.x - G.WX) / K + dx, (cur.y - G.WY - G.BARH) / K + dy, 0.6);
const cap = (i, at, until) => { const out = Math.min(until, at + 2.8);
  tl.fromTo('#hud', { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.4, ease: soft, immediateRender: false }, at);
  tl.fromTo('#cap' + i, { opacity: 0 }, { opacity: 1, duration: 0.01, immediateRender: false }, at);
  tl.to('#hud', { opacity: 0, y: 30, duration: 0.3, ease: 'power2.in' }, out);
  tl.set('#cap' + i, { opacity: 0 }, out + 0.3); };

{ const C = D.C;
  tl.set('#console', { opacity: 1 }, C - 0.8);
  tl.set('#cursor', { x: P(1500, 980)[0], y: P(1500, 980)[1] }, 0); cur = { x: P(1500, 980)[0], y: P(1500, 980)[1] };
  tl.set('#ripple', { opacity: 0 }, 0);
  camNow = { x: 960 - 960 * 0.94, y: 540 - 540 * 0.94, scale: 0.94 };
  tl.fromTo('#cam', { ...camNow, y: camNow.y + 700 }, { ...camNow, duration: 1.0, ease: 'power3.out', immediateRender: true }, C - 0.8);
  camEnd = C + 0.2;

  // 1 · the problem
  cap(0, C + 0.25, g(E.fix) + 0.1);
  cam(w('problem', 'wolf') - 0.2, 860, 300, 1.5, 1.3);
  cam(w('problem', 'nine') - 0.25, 1150, 360, 1.7, 1.1);
  const fixAt = click('fix');
  cam(fixAt - 1.0, 1450, 330, 1.3, 1.0);
  // 2 · the fix
  cap(1, fixAt + 0.15, g(E.proof) + 0.1);
  cam(w('fix', 'longer') - 0.35, 560, 600, 1.55, 1.1);
  cam(w('fix', 'busy') - 0.3, 1500, 640, 1.22, 1.2);
  away(fixAt + 0.3, 40, 260);
  const proofAt = click('proof');
  cam(proofAt - 0.9, 1560, 420, 1.22, 0.9);
  // 3 · the proof: run it live
  cap(2, proofAt + 0.15, g(E.approve) - 1.6);
  cam(proofAt + 0.25, 1236, 760, 1.4, 1.0);
  const runAt = click('run');
  // roads fill while it skips ahead, then the two maps, then the waiting cars
  cam(runAt + 0.3, 1300, 640, 1.1, 1.3);
  away(runAt + 0.3, 260, 330);
  D.FF.forEach(([a, b], i) => { tl.fromTo('#ff' + i, { opacity: 0, y: -14 }, { opacity: 1, y: 0, duration: 0.3, ease: soft, immediateRender: false }, a + 0.05);
    tl.to('#ff' + i, { opacity: 0, y: -10, duration: 0.25, ease: 'power2.in' }, b - 0.05); });
  cam(w('sides', 'top') - 0.35, 1446, 520, 1.42, 1.0);
  cam(w('sides', 'below') - 0.3, 1446, 900, 1.42, 1.0);
  cam(w('watchq', 'watch') - 0.3, 620, 560, 1.55, 1.2);
  cam(w('watchq', 'with') - 0.2, 560, 600, 1.7, 1.6, 'power2.inOut');
  wide(D.FF[1][0] + 0.1, 1.0, 1.8);
  // approve
  const appAt = click('approve');
  cam(appAt - 1.4, 1250, 1170, 1.35, 1.1, io, 230, 170);
  cap(3, appAt - 1.2, g(E.deanza) - 0.9);
  cam(appAt + 0.7, 1620, 1170, 1.5, 1.4, 'power2.inOut', 230, 170);
  // De Anza: it keeps the old timing
  const daAt = click('deanza');
  wide(daAt - 1.35, 1.0, 1.0);
  cap(4, daAt + 0.25, D.CE - 0.5);
  cam(daAt + 0.45, 900, 280, 1.35, 1.1);
  const dafixAt = click('dafix');
  cam(dafixAt + 0.3, 900, 500, 1.3, 1.1);
  cam(w('deanza', 'keep') - 0.4, 560, 640, 1.5, 1.1);
  const dapAt = click('daproof');
  cam(dapAt - 0.9, 1500, 360, 1.3, 0.9);
  cam(dapAt + 0.3, 760, 360, 1.5, 1.1);
  const keepAt = click('keep');
  cam(keepAt - 1.3, 1500, 460, 1.4, 1.1);
  away(keepAt + 0.3, 80, 200);
  // out to the results
  tl.to('#console', { opacity: 0, scale: 0.94, filter: 'blur(16px)', duration: 0.5, ease: 'power3.in' }, D.CE - 0.5); }

// ---------- 4 · results ----------
{ const R = D.S4;
  fadeIn('.rk', R + 0.15, 0.45);
  const at26 = w('found', 'fell') - 0.1;
  tl.fromTo('#n26', { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.4, ease: soft }, at26 - 0.15);
  const o = { v: 0 };
  tl.fromTo(o, { v: 0 }, { v: 26, duration: 1.1, ease: 'power2.out', immediateRender: false, onUpdate: () => { $('n26').textContent = '−' + Math.round(o.v) + '%'; } }, at26);
  fadeIn('#n26l', w('found', 'on') + 0.1, 0.5);
  fadeIn('#leg', R + 0.35, 0.4, 10);
  document.querySelectorAll('.bar').forEach((b, i) => tl.fromTo(b, { scaleY: 0 }, { scaleY: 1, duration: 0.7, ease: soft }, R + 0.45 + Math.floor(i / 2) * ((w('found', 'fell') - R - 1.2) / 19) + (i % 2) * 0.2));
  document.querySelectorAll('.ck').forEach((c, i) => tl.fromTo(c, { opacity: 0, scale: 0.3 }, { opacity: 1, scale: 1, duration: 0.3, ease: 'back.out(2.4)' }, w('found', 'lower') + i * 0.045));
  fadeIn('#all20', w('found', 'lower') + 0.35, 0.4, 12);
  // card 2: 968 dots, most go out
  const T2 = D.T2;
  tl.to('#r1', { opacity: 0, x: -80, filter: 'blur(10px)', duration: 0.4, ease: 'power2.in' }, T2 - 0.4);
  fadeIn('#tripsk', T2 + 0.05, 0.4);
  tl.fromTo('#trips', { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.5, ease: soft }, T2 + 0.15);
  fadeIn('#tripsl', T2 + 0.5, 0.5);
  const cv = $('dots'), ctx = cv.getContext('2d'), N = 968, COLS = 44, ORDER = D.ORDER;
  const dots = { a: 0, p: 0 };
  const draw = () => { ctx.clearRect(0, 0, cv.width, cv.height);
    for (let i = 0; i < N; i++) { const c = i % COLS, r = Math.floor(i / COLS), gone = ORDER[i] < dots.p * 751;
      const pop = Math.min(1, Math.max(0, dots.a * 1.6 - (c + r) / 66));
      if (pop <= 0) continue;
      ctx.globalAlpha = pop; ctx.fillStyle = gone ? '#e3e3e8' : '#e5484d';
      ctx.beginPath(); ctx.arc(c * 35.5 + 16, r * 36 + 16, 12 * (0.6 + 0.4 * pop), 0, 7); ctx.fill(); } ctx.globalAlpha = 1; };
  tl.fromTo(dots, { a: 0 }, { a: 1, duration: 0.9, ease: 'power1.out', onUpdate: draw, immediateRender: false }, T2 + 0.2);
  const t217 = w('trips', 'dropped') - 0.05, n = { v: 968 };
  tl.fromTo(dots, { p: 0 }, { p: 1, duration: 1.6, ease: 'power2.inOut', onUpdate: draw, immediateRender: false }, t217);
  tl.fromTo(n, { v: 968 }, { v: 217, duration: 1.6, ease: 'power2.inOut', immediateRender: false, onUpdate: () => { $('tn').textContent = Math.round(n.v); } }, t217);
  tl.fromTo('#s4', { scale: 1 }, { scale: 1.03, duration: D.S5 - R, ease: 'none' }, R);
  tl.to('#s4 > *', { opacity: 0, filter: 'blur(12px)', duration: 0.4, ease: 'power2.in' }, D.S5 - 0.4);
  draw(); }

// ---------- 5 · how it fits ----------
{ const F = D.S5;
  tl.fromTo('#fitA', { opacity: 0, y: 40, scale: 0.95 }, { opacity: 1, y: 0, scale: 1, duration: 0.6, ease: 'back.out(1.4)' }, F + 0.05);
  tl.fromTo('#fitB', { opacity: 0, y: 40, scale: 0.95 }, { opacity: 1, y: 0, scale: 1, duration: 0.6, ease: 'back.out(1.4)' }, w('fits', 'reads') - 0.15);
  tl.fromTo('#arrow', { opacity: 0, x: 40 }, { opacity: 1, x: 0, duration: 0.6, ease: soft }, w('fits', 'beside') - 0.1);
  tl.fromTo('#arrowp', { strokeDashoffset: 0 }, { strokeDashoffset: -112, duration: 4, ease: 'none' }, w('fits', 'beside'));
  fadeIn('#arrowl', w('fits', 'data') - 0.1, 0.4, 8);
  tl.fromTo('#never', { opacity: 0, y: 20, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.45, ease: 'back.out(2)' }, w('fits', 'never') - 0.1);
  tl.fromTo('#next', { opacity: 0, y: 30 }, { opacity: 1, y: 0, duration: 0.5, ease: soft }, vEnd('fits') + 0.25);
  tl.fromTo('#s5', { scale: 1 }, { scale: 1.04, duration: D.S6 - F, ease: 'none' }, F);
  tl.to('#s5 > *', { opacity: 0, y: -20, filter: 'blur(12px)', duration: 0.4, ease: 'power2.in' }, D.S6 - 0.4); }

// ---------- 6 · end card ----------
{ const N = D.S6;
  tl.fromTo('#mark2', { opacity: 0, scale: 0.6 }, { opacity: 1, scale: 1, duration: 0.7, ease: 'back.out(1.6)' }, N + 0.05);
  tl.fromTo('#e1', { opacity: 0, y: 26, filter: 'blur(10px)' }, { opacity: 1, y: 0, filter: 'blur(0px)', duration: 0.6, ease: soft }, N + 0.2);
  ['#e2', '#e3', '#e4', '#e5'].forEach((e, i) => fadeIn(e, N + 0.65 + i * 0.18, 0.5, 14));
  tl.fromTo('#s6c', { scale: 1 }, { scale: 1.025, duration: D.TOTAL - N, ease: 'none' }, N); }

window.__timelines['main'] = tl;
</script>
</body></html>
