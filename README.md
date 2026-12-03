# Signal Learner

**Software that learns how traffic moves on a road, then suggests better traffic-light timing to a city engineer.**
By Saarth Ranka, Advaita Gupta and Prithvi Balasubramanian (Monta Vista High School) for
[Artificiathon 2026](https://artificiathon-2026.devpost.com/).

In simulation, on Wolfe Road (a road it never practiced on), the delay score fell **26%**, from 870.5 to 643.1 seconds
per trip, and it was lower on all 20 test evenings.

## Submission

| Item | Link |
|---|---|
| One-page report | [docs/report/REPORT.pdf](docs/report/REPORT.pdf) |
| Video | [Watch on YouTube (2:37)](https://youtu.be/DJPIGg-uhsk) |
| Code | This repo. Run it with the steps below. |

## The project in 30 seconds

| | |
|---|---|
| **Problem** | Stevens Creek backs up toward Glenbrook at evening rush hour. The City told us (Nov 1, 2026): "Stevens Creek Blvd is running time of day plans." When traffic changes, the plans stay the same until an engineer retimes them. |
| **User** | A Cupertino traffic engineer deciding when and how to retime a road. |
| **How it works** | Watch the road's sensors for 3 rush hours. Learn the 15-minute traffic pattern and build a practice copy in SUMO. Optuna tries 150 timing plans on the copy, inside safe limits. The engineer gets one card to approve or reject. It never touches a real light. |
| **Result** | Wolfe Rd: delay score 870.5 → 643.1 s (−26%), lower in all 20 held-out test runs. De Anza Blvd: it said keep the old timing; the plan it turned down was 6.4% worse. |
| **Limits** | Everything is simulated. The test traffic was made up, the "old timing" is not Cupertino's real timing, and Wolfe's worst-origin delay score rose about 203 s. |
| **Next step** | Review a recommendation with a Cupertino traffic engineer using the City's real timing and counts. |

The test was fair: the test roads stayed hidden until the end, and the rules were saved before the run
([pre-registration](docs/PREREGISTRATION-LEARNER.md)).

## Run it

Quick look, no setup (the console plays a saved run):

```sh
python3 -m tools.demo
```

Full setup, so the simulation runs live. Needs Python 3.12 and [uv](https://docs.astral.sh/uv/). About 7 minutes, 1.4 GB.

```sh
git clone https://github.com/SaarthurR/cupertino-signal-lab.git && cd cupertino-signal-lab
uv venv --python 3.12 && source .venv/bin/activate
uv pip install -r requirements.txt && uv pip install -e .
export PYTHONPATH=src
python -m tools.learner build-world --road wolfe   # once: makes the files the live simulation needs
python -m unittest discover -s tests              # about 1 minute, all should pass
python -m tools.demo
```

Open the links it prints: the slides (press **N** for notes), the engineer console and the Wolfe Road video.
Mac notes: [docs/SETUP-MACOS.md](docs/SETUP-MACOS.md).

## Team status

| Done | |
|---|---|
| Research, data, simulation and the held-out test | Locked. Do not rerun. |
| Slide deck and engineer console | On `main` |
| One-page report | [docs/report/REPORT.pdf](docs/report/REPORT.pdf) |
| Demo video | [YouTube (2:37)](https://youtu.be/DJPIGg-uhsk) |
| Extra video (optional, not part of the submission) | [impact-video.mp4](dashboard/signal-learner/impact-video.mp4), 36 s animated recap of the simulated results |

| Left | Who | By |
|---|---|---|
| Freeze: no changes after this | Saarth | Dec 3 |
| Submit on Devpost: video, report, repo link | Prithvi | Fri Dec 4 |
| If finalists (Dec 5): 2–3 min Zoom talk for City judges, lead with community impact | All 3 | ~Dec 9 |

Team plan, roles and the talk: [docs/TEAM-TASKS.md](docs/TEAM-TASKS.md). Rules and rubric:
[docs/SUBMISSION-CHECKLIST.md](docs/SUBMISSION-CHECKLIST.md).

## Where things are

| Path | What |
|---|---|
| `src/learner/`, `tools/learner.py` | The learner: watch, learn, practice, recommend, check |
| `dashboard/signal-learner/` | Slides, PDF and video |
| `dashboard/console/` | The engineer console (live demo) |
| `reports/learner_heldout/` | The final test results. Never edit or rerun. |
| `roads/`, `worlds/`, `data/` | Road maps, hidden test traffic, VTA data |
| `docs/` | Guides for the team and the research record ([docs index](docs/README.md)) |
| `tests/` | 130 tests: `python -m unittest discover -s tests` |
| `src/signal_lab/`, `sim/`, `dashboard/deck.html`, `dashboard/index.html` | The older Stevens Creek study (Oct 2026, 40.7%). Not this project's result. [History](docs/history/README-sim-v5.md) |

## Credits

Traffic counts and timing in `data/processed/vta_*` are from the Santa Clara Valley Transportation Authority (VTA),
*2024 CMP Monitoring and Conformance Report*, shared with us by VTA, which approved their use in our hackathon
presentation. Cite VTA, and ask VTA before reusing them. Road maps © OpenStreetMap contributors.
Simulation: [SUMO](https://eclipse.dev/sumo/). Search: [Optuna](https://optuna.org/).
