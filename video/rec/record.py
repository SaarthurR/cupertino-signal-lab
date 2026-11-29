"""Record the real engineer console (Wolfe Road path, then De Anza) as a high-res screen recording.

Needs the demo server: `PYTHONPATH=src python -m tools.demo --port 8769` (SUMO Python, for the live run).
The 1440x880 layout is drawn at 1.5x, so camera push-ins in the edit stay sharp.
Writes video/raw/console.mp4 (2160x1320, 30 fps) and video/raw/events.json:
  event times in seconds from the first frame, and element boxes in recording pixels.
Run: uv run --no-project --with playwright python video/rec/record.py [out dir]
"""
import base64
import json
import pathlib
import shutil
import subprocess
import sys
import time

from playwright.sync_api import sync_playwright

URL = "http://127.0.0.1:8769/console/"
# Headless screencast only sends CSS pixels, so the page is drawn 1.5x bigger with CSS zoom. Its vh-based
# heights are pinned to what an 880 px tall window gives, so the layout is exactly the 1440x880 one.
Z = 1.5
W, H = int(1440 * Z), int(880 * Z)
PIN = ("body{min-height:880px}.app{min-height:832px}.side{height:832px}.path-page.fill{min-height:776px}"
       ".sim-map{height:218px}")
INIT = f"""Object.defineProperty(window, 'devicePixelRatio', {{get: () => {Z}}});
document.addEventListener('DOMContentLoaded', () => {{ document.documentElement.style.zoom = {Z};
  const s = document.createElement('style'); s.textContent = {PIN!r}; document.head.appendChild(s); }});"""
RAW = pathlib.Path(sys.argv[1]) if len(sys.argv) > 1 else pathlib.Path(__file__).resolve().parents[1] / "raw"


def main():
    shutil.rmtree(RAW, ignore_errors=True)
    (RAW / "frames").mkdir(parents=True)
    ev, boxes, frames = {}, {}, []
    with sync_playwright() as p:
        b = p.chromium.launch()
        ctx = b.new_context(viewport={"width": W, "height": H}, device_scale_factor=1)
        ctx.add_init_script(INIT)
        pg = ctx.new_page()
        pg.goto(URL + "#/wolfe/problem")
        pg.evaluate("localStorage.clear()")
        pg.goto(URL + "#/wolfe/problem")
        pg.reload()
        pg.get_by_text("cars never got through").first.wait_for()
        pg.mouse.move(1000, 700)
        pg.wait_for_timeout(1500)

        cdp = ctx.new_cdp_session(pg)

        def on_frame(f):
            path = RAW / "frames" / f"{len(frames):05d}.jpg"
            path.write_bytes(base64.b64decode(f["data"]))
            frames.append((f["metadata"]["timestamp"], path.name))
            try:
                cdp.send("Page.screencastFrameAck", {"sessionId": f["sessionId"]})
            except Exception:
                pass  # the page closed while a frame was in flight

        cdp.on("Page.screencastFrame", on_frame)
        cdp.send("Page.startScreencast", {"format": "jpeg", "quality": 90, "maxWidth": W, "maxHeight": H})
        t0 = time.time()
        mark = lambda k: ev.__setitem__(k, round(time.time() - t0, 3))

        def box(name, loc):
            r = loc.first.bounding_box()
            boxes[name] = [round(r["x"], 1), round(r["y"], 1), round(r["width"], 1), round(r["height"], 1)]

        def click(loc, key):
            loc = loc.first
            box(key, loc)
            x, y, w, h = boxes[key]
            pg.mouse.move(x + w / 2, y + h / 2, steps=12)
            pg.wait_for_timeout(450)
            mark(key)
            pg.mouse.down(); pg.wait_for_timeout(90); pg.mouse.up()
            pg.wait_for_timeout(150)
            pg.mouse.move(x + w / 2 + 40, y + h + 120, steps=6)

        pg.wait_for_timeout(300)
        mark("problem")
        box("headline", pg.locator("main h1, main h2").filter(has_text="evening rush"))
        box("stat870", pg.get_by_text("average delay per trip").locator("xpath=.."))
        box("stat968", pg.get_by_text("cars never got through").locator("xpath=.."))
        pg.wait_for_timeout(6000)
        click(pg.get_by_role("button", name="See the fix").or_(pg.get_by_role("link", name="See the fix")), "fix")
        pg.get_by_text("busy directions get more green").first.wait_for()
        box("fixhead", pg.get_by_text("busy directions get more green"))
        box("bars", pg.get_by_text("Green time at each light").locator("xpath=../.."))
        box("round", pg.get_by_text("one full round of greens").locator("xpath=.."))
        pg.wait_for_timeout(6000)
        click(pg.get_by_role("button", name="See the proof").or_(pg.get_by_role("link", name="See the proof")), "proof")
        pg.wait_for_timeout(1600)
        click(pg.get_by_role("button", name="Run the simulation"), "run")
        pg.get_by_text("Live SUMO run").first.wait_for(timeout=20000)
        mark("live")
        box("maps", pg.locator("main canvas").first.locator("xpath=../.."))
        box("result", pg.get_by_text("across 20 test evenings").first.locator("xpath=.."))
        pg.wait_for_timeout(36000)
        mark("simend")
        click(pg.get_by_role("button", name="Approve new timing"), "approve")
        pg.wait_for_timeout(4500)
        box("afterapprove", pg.locator("main"))
        mark("approved")
        click(pg.get_by_role("link", name="De Anza Boulevard").or_(pg.get_by_text("De Anza Boulevard")), "deanza")
        pg.get_by_text("every car on De Anza").first.wait_for()
        pg.wait_for_timeout(3500)
        click(pg.get_by_role("button", name="See the fix").or_(pg.get_by_role("link", name="See the fix")), "dafix")
        pg.wait_for_timeout(3500)
        click(pg.get_by_role("button", name="See the proof").or_(pg.get_by_role("link", name="See the proof")), "daproof")
        pg.wait_for_timeout(3500)
        click(pg.get_by_role("button", name="Keep current timing"), "keep")
        pg.wait_for_timeout(4000)
        mark("end")
        cdp.send("Page.stopScreencast")
        ctx.close()
        b.close()
    # Frames arrive only when the page changes; hold each one until the next.
    lines = []
    for (ts, name), nxt in zip(frames, frames[1:] + [(t0 + ev["end"], None)]):
        lines += [f"file 'frames/{name}'", f"duration {max(nxt[0] - ts, 0.001):.4f}"]
    lines.append(f"file 'frames/{frames[-1][1]}'")
    (RAW / "frames.txt").write_text("\n".join(lines) + "\n")
    lead = frames[0][0] - t0
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", str(RAW / "frames.txt"),
                    "-vf", "fps=30,format=yuv420p", "-c:v", "libx264", "-crf", "12", "-preset", "slow",
                    "-g", "15", str(RAW / "console.mp4")], check=True)
    ev = {k: round(v - lead, 3) for k, v in ev.items()}
    (RAW / "events.json").write_text(json.dumps({"t": ev, "box": boxes, "size": [W, H]}, indent=1))
    span = frames[-1][0] - frames[0][0]
    print(len(frames), "frames over", round(span, 1), "s =", round(len(frames) / span, 1), "fps;", ev)


if __name__ == "__main__":
    main()
