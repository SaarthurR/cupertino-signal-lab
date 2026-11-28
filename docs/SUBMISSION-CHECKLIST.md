# Submission and club checklist (Prithvi's part)

Prithvi owns the club rules, time-keeping in rehearsal and the submission (see [README Step 3](../README.md#step-3--prepare)).
This page turns that into things to ask, check and tick. Fill in the blanks as answers arrive. Do not guess any of them.

## 1. The rules (from the club email, Nov 28, and Devpost)

- **Where:** Devpost, https://artificiathon-2026.devpost.com/ . Submissions open Nov 28 and close **Fri Dec 4, 2026**.
- **Submit all three:** (1) a video that explains the problem, demonstrates the prototype and summarizes what we found; (2) a one-page report: problem, dataset, model, evaluation, results ([report/REPORT.pdf](report/REPORT.pdf)); (3) this GitHub repo with a README that has setup and run steps. Judges must be able to open it and run it.
- **Teams:** up to 3. Monta Vista students. The problem must affect people in Cupertino.
- **Finalists:** top projects announced Dec 5. Finalists make a 2–3 minute slideshow for judges from the City, then 1–2 minutes of questions, on Zoom, about Dec 9 (date not final). Focus on real-world impact for the community, and still say key technical details ("we used X to solve Y").
- **Judges:** MVAI, Vice Mayor Liang Chao, Planning Commissioner Santosh Rao.
- **Feeler form** (one per team): https://forms.gle/qqbW1daEdEfcHz5E8
- **Questions:** mvaiclub@gmail.com

### Rubric (40 points)

| Criterion | What judges look for | Points | Where we show it |
|---|---|---|---|
| Community impact | A specific Cupertino problem and how the project could help | 10 | Stevens Creek / Glenbrook backup, the City's time-of-day plans, RFP PW-2026-853, engineer card |
| Originality | A creative idea or new approach to a local problem | 5 | Learns a road from sensors only, recommends, never controls |
| Data and preprocessing | Data fits the problem; how we prepared it | 5 | OSM map, VTA 2024 counts (0 copy errors in 198 cells), learned 15-min pattern |
| AI approach | Why this model, and what we contributed | 5 | Pattern learning + Optuna TPE inside safe limits; why not a neural net |
| Evaluation | Fitting metrics, how we tested, limits | 5 | Hidden test roads, rules saved first, −26% on 20 evenings, limits |
| Integration | How someone could use it in practice | 5 | Engineer console: problem → fix → proof → approve |
| Video and report | Both explain problem, approach, results | 5 | Video + REPORT.pdf |

## 2. Before submitting

- [ ] `python3 -m tools.check_links` says `all links open`. Add `--web` once with internet to check outside links too.
- [ ] `python -m unittest discover -s tests` says `OK`.
- [ ] `python3 -m tools.demo` starts, and the slides, console, video and PDF links all open.
- [ ] Repo visibility matches what the club said in question 7.
- [ ] The VTA credit is in the README and on the slides.
- [ ] Nothing in `reports/learner_heldout/` has changed (never edit or rerun it).
- [ ] The version being submitted is the one tagged or frozen by Saarth.
- [ ] Open every link in the submission from a signed-out browser window, as a judge would.

## 3. On the day

- [ ] Laptop charged, Chrome open on the slides and the console, Wi-Fi off.
- [ ] PDF and the backup video on the desktop.
- [ ] A timer ready. Say the time at 60 and 120 seconds in rehearsal.
- [ ] Speaker order and seconds: the speaker notes in the judge deck (each slide's notes start with who speaks and for how long).

## 4. Prithvi's own part

- Slides 6–7: the De Anza no-change, our limits, and thank you. Read [Presenter Guide sections 2 and 5](PRESENTER-GUIDE.md#2-traffic-lights-in-2-minutes) and [research-hardware](research-hardware.md).
- Leads Q&A. Be able to answer the hardware, safety and "don't smart systems already exist?" questions in [Presenter Guide section 6](PRESENTER-GUIDE.md#6-judge-questions-and-short-answers) without looking.
