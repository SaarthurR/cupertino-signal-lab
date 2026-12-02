# Signal Learner demo video (v5): script

Product demo, 2:24. Voice: Gemini 2.5 Flash TTS `Aoede`, calm, the whole script in one call and kept as one take
(`video/hf/voice.py`). The picture is timed to the voice, never the other way round (`video/hf/build.py`).
The "next step" is on screen only: spoken, "Next, we test it on…" sounded like "we tested on…", which is not true.
Picture: the real engineer console, recorded (`video/rec/record.py`), inside a HyperFrames scene (`video/hf/`).
Facts only from `docs/report/REPORT.html` and the locked numbers in `docs/TEAM-TASKS.md`.
Music: Kevin MacLeod "Wholesome" (incompetech.com), CC BY 4.0.

| id | Scene | Line |
|---|---|---|
| hook | The problem | Every evening, Stevens Creek Boulevard backs up. |
| work | The problem | Traffic keeps changing, but signal timing stays the same until an engineer redoes it. |
| name | Name | This is Signal Learner. It learns a road from its sensors, practices on a copy, and hands the traffic engineer a better timing plan. |
| watch | How it works, 1 | Here's how it works. First, it watches the road's sensor counts for three evening rush hours, while the old timing runs. |
| learn | How it works, 2 | Then it learns the pattern: how many cars go each way, every fifteen minutes. |
| copy | How it works, 2 | And it builds a practice copy of the road in SUMO, an open traffic simulator. It never sees the true traffic, only the sensors. |
| practice | How it works, 3 | Next, it practices. Optuna tries a hundred fifty timing plans on the copy. |
| limits | How it works, 3 | Phase order, clearance and minimum greens never change, and every try is saved, so it can be checked. |
| whynn | How it works, 3 | Why not a neural network? A search inside fixed limits gives a plan an engineer can read. |
| card | How it works, 4 | Last, it recommends: one card with the old timing, the new timing, the reason, and the expected effect. The engineer approves or rejects it. |
| problem | Console, Wolfe step 1 | Here's Wolfe Road, at evening rush, in simulation. With the current timing, nine hundred sixty-eight cars never get through. |
| fix | Console, step 2 | Here's the fix. Every light gets a longer round, and the busy directions get more green. |
| proof | Console, step 3 | Now the proof. Same cars, same evening. |
| sides | Live run | On top is the current timing, and below is ours. |
| watchq | Live run | Watch the cars waiting to get on the road. With our timing, fewer are left waiting. |
| approve | Approve | The engineer approves it. Nothing changes until they do. |
| deanza | De Anza | On De Anza Boulevard, the best new plan jammed in practice. So it says: keep the old timing. |
| later | De Anza | A later check found that plan was six point four percent worse. |
| found | Results | Here's what we found, in simulation. On twenty test evenings it never practiced on, the delay score fell twenty-six percent, lower on all twenty. |
| trips | Results | And trips that never finished dropped from nine hundred sixty-eight to two hundred seventeen. |
| fits | How it fits | Signal Learner reads data beside the City's system, and never touches a light. |

v6 adds one line after "trips", in its own take, spliced into the v5 mp4 (`video/hf/env.py`). It is kept out of the
table above because the v5 take does not have it. Numbers: `dashboard/console/data/wolfe/metrics.json` (seed 200).

**env** (Environment): Fewer stops help the air, too. On one simulated evening, stops per trip fell from about twelve to nine, and fuel and carbon dioxide dropped about three percent.

On screen with the last line: Next: test it on Cupertino's real timing.
On screen at the end: Signal Learner · Saarth Ranka, Advaita Gupta, Prithvi Balasubramanian · Monta Vista High School ·
github.com/SaarthurR/cupertino-signal-lab. Credits: maps OpenStreetMap; counts VTA, 2024 CMP Monitoring and Conformance
Report; Music: “Wholesome” Kevin MacLeod (incompetech.com), CC BY 4.0.
