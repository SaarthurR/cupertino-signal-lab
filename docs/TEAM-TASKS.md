# Team tasks: Nov 28 – Dec 4, 2026

**Read this first.** It is written for you and for any AI agent you use. Give your agent this whole file.

## Where we are

The research, the data and the result are **done and locked**. Do not rerun or change them.
The one-page report is done ([report/REPORT.pdf](report/REPORT.pdf)). What is left: polish the deck and the console, the video, and the Devpost submission by **Fri Dec 4**.

## Who does what

| Person | Owns | Done means |
|---|---|---|
| **Advaita** | **The slide deck**: `dashboard/signal-learner/index.html` (talk slides 1–7, the backup slides B1–B9, the 60-second slide). | Every slide reads clearly in 5 seconds. The 7 talk slides flow as one story. It looks like a real product launch, not a school template. |
| **Prithvi** | **The engineer console** (the live demo): `dashboard/console/` (`index.html`, `console.js`, `console.css`, `sim.js`, `charts.js`). | Someone who never saw it understands each screen of the Wolfe Road path (1 The problem → 2 The fix → 3 The proof → Approve) in 5 seconds. The 45-second demo works with no confusion. |
| **Saarth** | Reviews and merges your PRs. Presents the demo. Makes the video. Freezes the final version on Dec 3. | |
| **Prithvi (also)** | The feeler form and the Devpost submission. | Submitted by Fri Dec 4; every link opens from a signed-out browser. |

When you finish your part, review the other person's part once, as a judge would.

## Step 0: get the latest code (do this first)

1. `git checkout main && git pull`
2. Make your own branch: `git checkout -b deck/<your-name>` or `console/<your-name>`.

## Step 1: understand the project (30 minutes)

1. Read [PRESENTER-GUIDE.md](PRESENTER-GUIDE.md) top to bottom.
2. Run the demo: `python3 -m tools.demo`. Open the links it prints in Chrome.
   - `/` is the slide deck. Arrow keys move. **N** shows speaker notes.
   - On slide 5, press **Right**. The live console opens. **Back to slides** returns to slide 6.
3. Click the demo once, following [DEMO.md](DEMO.md#demo-script-45-seconds).

## Step 2: improve your part

Work on your own branch. Look at your part on a laptop screen (1440×900) and a projector-size screen (1920×1080).
For each slide or screen, ask:
- What is the **one** thing a judge should take from this? Is it the biggest thing on the screen?
- Can I remove a word, a box or a number and lose nothing? Then remove it.
- Is every number labelled in plain words: what it measures, and where it comes from?
- Does it flow from the screen before it?

### Rules (for you and your agent)

- **No new numbers or claims.** Every number must already be in the data or in the table below. You may cut words; you may not add facts.
- **Do not change** anything in `reports/`, `src/`, `roads/` or `data/`. Those are the research. They are locked.
- Use these exact words for the one weak result: "worst-origin delay score" or "worst-off starting point" got slower. **Never** say "one group got worse".
- No filler lines like "tested on a computer first". No emojis.
- Keep it working offline. No fonts or scripts from the internet. A new image file must also be added to `ASSETS` in `tools/demo.py`, or it will not load.
- Keep the deck → console → deck flow working (slide 5 → Right → console → **Back to slides** → slide 6).

### The locked numbers

| Number | What it means (say it this way) |
|---|---|
| **−26%** (870.5 → 643.1 s) | The result. Average delay per trip on Wolfe Road, over 20 test evenings the tool never practiced on. Lower on **all 20**. This is the number we quote. |
| −42% (137.6 → 79.6 s) | The tool's own guess before testing, on its practice copy. Only used to pick the plan. Not the result. |
| −24% (856.0 → 650.2 s) | The one evening shown in the demo. |
| about +203 s (2,565.8 → 2,768.6 s) | Wolfe's worst-origin delay score got slower. Our main limit. |
| De Anza: no change (269.9 s) | The best new plan failed a jam check, so the tool kept the old timing. A later check found that plan was 6.4% worse, on 13 of 20 evenings. |
| 968 → 217 | Cars that never got through, per evening, on Wolfe. Each counts as 15 minutes of delay. |
| 150 | Timing plans the tool tried on the practice copy. |
| Real streets | Not tested. Everything is a simulation. It never touches a real light. |

## Step 3: check, then open a PR

1. `python3 -m tools.check_links` → must say `all links open`.
2. `python -m unittest discover -s tests` → must say `OK`. (Run it with `PYTHONPATH=src`.)
3. Click through the full talk and the demo once more.
4. Push your branch and open a PR to `main`. Add before and after screenshots of what you changed.

## Dates

| What | Who | By |
|---|---|---|
| Deck PR (#14) | Advaita | Nov 30 |
| Console PR | Prithvi | Nov 30 |
| Fill in "Who did what" (backup slide B9): one thing each of us built | All 3 | Dec 1 |
| Expository video | Saarth | Dec 2 |
| Freeze: no changes after this | Saarth | Dec 3 |
| Submit on Devpost | Prithvi | Fri Dec 4 |
| If finalists: Zoom talk for city judges (2–3 min + 1–2 min questions) | All 3 | ~Dec 9 |

Submission rules and the rubric: [SUBMISSION-CHECKLIST.md](SUBMISSION-CHECKLIST.md).

## Game plan: learn the project and the talk

### Step 1 · Everyone learns the whole project (30 minutes)
Every one of us must be able to explain the whole project, not only our own part.
1. Read **[docs/PRESENTER-GUIDE.md](PRESENTER-GUIDE.md)** top to bottom. It explains traffic lights from zero, what our software does, what the numbers mean, and the judge answers.
2. Open the **slide deck** (`python3 -m tools.demo`, then the Slides link). It is the main talk: slides 1–9 are the talk (about 2.5 minutes), then a “Questions?” slide; B1–B10 after it are backup for questions only, and the last slide is the 60-second version. Read every speaker note.
3. Run `python3 -m tools.demo` and open the links in Chrome:
   - **Slides:** the main deck, with a console preview on slide 5. Press Right there to open the live console; **Back to slides** returns to slide 6. Press **N** for speaker notes.
   - **Engineer console:** the demo shows the same simulated evening on Wolfe Road under two plans, modeled old timing above and our plan below.
   - **Video:** one Wolfe Rd rush hour, old timing vs our plan, side by side.
4. Click the demo once, following the [45-second script](DEMO.md#demo-script-45-seconds): **slide 5 preview → Right → Wolfe Road: 1 The problem → See the fix → See the proof → Run the simulation (240×) → Back to slides**. Then look at **Deploy & monitor** and **How it connects** (under More) for questions only. They are not part of the main talk.
5. Test yourself: answer every question in [section 6 of the guide](PRESENTER-GUIDE.md#6-judge-questions-and-short-answers) out loud without looking.

### Step 2 · Learn your own part

| | **Advaita: the story** | **Saarth: the simulation and the demo** | **Prithvi: the real-world side** |
|---|---|---|---|
| **Presents** | Slides 1–4: title, problem, solution and how it works (47 s). | Slides 5–6: the live demo and the Wolfe Rd result (63 s). | Slides 7–9: environment, what's next and thank you (30 s). Leads Q&A with the backup slides (De Anza is B6). |
| **Learns deeply** | Guide sections [1](PRESENTER-GUIDE.md#1-the-problem) and [3](PRESENTER-GUIDE.md#3-what-signal-learner-does). The city email and the VTA data in [PROJECT-DETAILS](PROJECT-DETAILS.md). | Guide sections [3](PRESENTER-GUIDE.md#3-what-signal-learner-does) and [4](PRESENTER-GUIDE.md#4-the-results-and-what-the-numbers-mean). The results in [PROJECT-DETAILS](PROJECT-DETAILS.md). How the code runs: `src/learner/`, `tools/learner.py`. | Guide sections [2](PRESENTER-GUIDE.md#2-traffic-lights-in-2-minutes) and [5](PRESENTER-GUIDE.md#5-how-it-would-connect-to-a-real-city). The sourced facts in [research-hardware](research-hardware.md). The "How it connects" screen in the console. |
| **Answers judge questions on** | Why Cupertino needs this. Who the user is. What we do next. | What the AI is. Is the data real. Is the test fair. What −26% means. Could it make things worse. | What hardware is in a traffic light. How it connects. Is it safe. Don't smart systems already exist. |
| **Also owns** | The backup screen recording of the demo | The presentation laptop setup and the live demo working | Club rules, time-keeping in rehearsal, the submission |

If one of us is away on the day, the other two cover their part. That is why Step 1 is for everyone.

### Step 4 · On the day
Laptop charged. Chrome open on the slide deck (`python3 -m tools.demo`). Wi-Fi off. PDF and backup video on the desktop.

| Slide | Who | Seconds |
|---|---|---:|
| 1 · Signal Learner (title) | Advaita | 8 |
| 2 · Traffic changes. Light timing doesn't. | Advaita | 12 |
| 3 · Signal Learner learns a road from its sensors and suggests better timing. | Advaita | 12 |
| 4 · How it works | Advaita | 15 |
| 5 · The engineer console, then the live console ([script](DEMO.md#demo-script-45-seconds)) | Saarth | 45 |
| 6 · 26% less delay on Wolfe Road | Saarth | 18 |
| 7 · Fewer stops, less fuel | Prithvi | 10 |
| 8 · Next: a pilot on a real Cupertino street | Prithvi | 12 |
| 9 · Thank you, and the team | Prithvi | 8 |
| Hand-offs | | 5 |
| **Total** | | **145** |

The seconds are word-count targets, so time a real rehearsal. If the demo breaks, go to slide 6. If the whole talk breaks, or the slot is shorter than 2.5 minutes, give the 60-second version (last slide).

