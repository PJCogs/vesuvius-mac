# Reading a Herculaneum scroll on a MacBook: project record

**Project:** Solving the World's Mysteries (CogNexSys LLC)
**Investigator:** Philip Cognetta, working with Claude (Anthropic) as research assistant
**Repository:** `PJCogs/vesuvius-mac` (private) · local folder `~/Projects/vesuvius-mac`
**Status of this document:** living record; update it whenever a result, method or rule changes

## Revision history

| Rev | Date | Change |
|---|---|---|
| 1.0 | 2026-12-05 | First full record. Replaces the three November notes (`vesuvius-challenge-survey.md`, `vesuvius-mac-setup-notes.md`, `vesuvius-mac-status-2026-11-27.md`) as the starting point for any new working session. |

How to revise: add a row above, change the affected sections, and add a dated entry to section 9 (Journey). Do not delete superseded findings; mark them superseded and say why. Negative results stay in.

---

## 1. Purpose and scope

### 1.1 The overall project

The project's stated aim is to be among the first to solve problems of recognised difficulty, to prove open mathematical conjectures, and to earn from the results. Three lines of work have been opened so far:

1. **Riemann Hypothesis.** Selected first as the long-term target. A five-step study roadmap was outlined. No proof route is known, and prize money (Clay Mathematics Institute) follows only after peer review and years of validation. It remains a long-horizon goal, not active work.
2. **Erdős Problem #64 (Erdős–Gyárfás conjecture).** Chosen in November 2026 as a more tractable target with a verifiable prize. A computational counterexample search was run and written up as a note for researchers in the field; the work then wound down. Records: `erdos-64-*.md` in the project.
3. **Vesuvius Challenge.** Chosen on 2026-11-27 as the next target and the subject of this record.

The working principle that came out of the first two: prefer problems with a defined prize, a public verification path, and a place where steady, careful work on real data can produce a result.

### 1.2 The Vesuvius Challenge and the specific goal

The Vesuvius Challenge is an open competition, run by Scroll Prize, Inc., to read the carbonised papyrus scrolls of Herculaneum from X-ray CT scans without opening them. Code and data are public (`github.com/ScrollPrize/villa`, `scrollprize.org`).

**Our goal: a First Letters prize.** $50,000 for the first 10 legible letters within a 4 cm² area of an eligible, previously unread scroll. Deadline 2027-06-25. As read on scrollprize.org on 2026-12-04, five such prizes had been awarded in October and November 2026 (PHerc. 343, 306B, 211, 846A, 846B). Our target scroll so far is **PHerc. 0813**.

A submission needs: our own surface mesh (tifxyz format), a programmatically generated image, no overlap with model training data, false-positive controls, held-out validation, and a reproducible method. **A discovery must not be made public before the organisers announce it.**

### 1.3 The secondary goal

Show that this work can be done on one Apple Silicon laptop by a newcomer to the command line, and record how. This produced the project's first open-source contribution (section 9, 2026-11-30).

### 1.4 Where things stand (2026-12-05)

**No ink has been found on PHerc. 0813.** The pipeline is verified end to end on a scroll with known letters. About 581 confirmed patches of real papyrus sheet (roughly 760 cm², a ballpark figure) have been examined with the standard model and show only papyrus grain. A stronger community model (reader-v3) is being run over all of them today.

---

## 2. Background for a new reader

A scroll is a rolled sheet. In the CT scan it appears as a tight spiral of thin layers. Reading it takes three steps:

1. **Segmentation:** trace one stretch of sheet through the 3D scan as a surface mesh.
2. **Rendering:** sample the scan along that surface, a few dozen layers deep, to get a flat image stack.
3. **Ink detection:** a neural network trained on scrolls with known letters marks where carbon ink sits. The ink is nearly the same density as the papyrus, so it is usually invisible to the eye; on some scrolls it shows as faint bright shapes.

Our pipeline: automatic surface growing → render 28 layers → texture gate (is this really sheet?) → ink model in both depth directions → ranking → inspection by eye in a local viewer.

---

## 3. Equipment and software

| Item | Detail |
|---|---|
| Machine | MacBook Pro M5, 18 cores, 128 GB RAM, macOS 27, about 2.6 TB free |
| Upstream code | `~/Projects/villa` (clone of `ScrollPrize/villa`, branch `docs/ink-tutorial-macos-note`) |
| Python | Run with `cd ~/Projects/villa/vesuvius && uv run --extra models python …` (add `--with zarr` to read volumes) |
| Surface tools | `vc_grow_seg_from_seed`, `vc_render_tifxyz` in `~/Projects/villa/volume-cartographer/build-macos/bin`; VC3D desktop viewer |
| Our code | `~/Projects/vesuvius-mac` (`scripts/`, `training/`, `search/`, `viewer/`) |
| Data | `~/Projects/vesuvius-data` (outside git) |
| Scan | PHerc0813 volume `20250821151723-9.362um-1.2m-113keV-masked.zarr`; organisers' surface prediction `…-surface-m7-L0-th0.2` |
| Data source | S3 bucket `vesuvius-challenge-open-data`, fetched by Philip with `aws s3 … --no-sign-request` |

### 3.1 macOS findings

- `uv sync --extra models` fails on a Mac in three successive ways: missing Homebrew libraries; `Could NOT find OpenMP_C` with Apple's clang; undefined symbols at link time. The fix is Homebrew LLVM as compiler plus LLVM's `ar`/`ranlib`. `scripts/mac-uv-sync.sh` applies it; the build then takes under 3 minutes. Upstream issue #2728 reported the same causes independently, so this is confirmation, not a new finding.
- PyTorch runs on the Apple GPU (`--device mps`). Whole-segment ink inference on PHerc. 0139 w035: 1 min 38 s on GPU, 7 min 4 s on CPU.
- Workload that leaves the laptop usable by day: one GPU job plus 4 to 6 CPU workers ("minor sluggishness"). Overnight: GPU plus 12 CPU workers.
- A LaunchAgent (`com.cognexsys.vesuvius-search`) starts the nightly search at 22:15.

---

## 4. Methods

### 4.1 Surface growing

`vc_grow_seg_from_seed` grows a patch of surface along the organisers' surface prediction. Three seeding modes were tried:

| Mode | Outcome |
|---|---|
| Random seed (v1) | About 90% of patches were crumpled: the surface cut across several sheets. |
| Explicit seed coordinates | Failed. 1,544 blank patches in one night; the chosen points were not on a surface. Withdrawn. |
| **Expansion (v2, current)** | Seeds on the edge of an existing good patch. Parameters: step 20, minimum area 0.5 cm², 50 generations, `tgt_overlap_count` 3. |

### 4.2 Quality gates

- **Bend gate (superseded):** angle between neighbouring surface normals. It passed a patch of non-papyrus material and rejected the best patch.
- **Texture gate (current):** `scripts/texture_gate.py`. The middle layer is cut into 64-pixel tiles; a tile counts as papyrus fibre if it is filled (>0.98), has contrast (std >18), gradient energy between 8 and 17, and low directional coherence (<0.45). A patch is kept if at least half its tiles pass. **Limitation:** thresholds were tuned on the same six hand-judged patches used to validate it, and it is slightly generous at the margins.
- **Empty-volume gate:** rejects renders that are nearly blank.

### 4.3 Ink models

| Model | Source | Role | Result on our render of known letters (w035) |
|---|---|---|---|
| `ink_9um` hybrid_3d2d, seeds 42 and 43 | `scrollprize/ink_9um` | Nightly search | 79% / 87% |
| reader-v3 | `domenicor046/reader-v3` (132 MB) | Second opinion; today's full run | 85% / 87% |
| Hecate | `scrollprize/hecate` (498 MB) | Under test | Not working yet (section 6) |
| Our own retrained models | this Mac | Learning exercise | Did not generalise (section 5.2) |

Third-party model files are checked with a restricted load (`torch.load(…, weights_only=True)`) before use, because the standard loader would otherwise execute whatever the file contains.

**Depth direction.** Our renders stack layers in the opposite order to the organisers'. The models read the known letters only in the "reversed" direction on our renders, so both directions are always run.

### 4.4 Ranking and inspection

`scripts/search_report.py` ranks confirmed patches by agreement between the two model seeds, counted only inside the fibre map. The **Scroll Patch Viewer** (`/Applications/Scroll Patch Viewer.app`, local only) shows each patch with a depth slider, drag-pan, wheel and click zoom, contrast controls, model and known-ink overlays, a letter-size reference box and exportable marks. It was built keyboard-accessible with labelled controls and visible focus. Training pages show real letters from PHerc. 0139 so the eye learns what ink looks like. As of this revision it still shows the 162 v1 patches, not the v2 set.

---

## 5. Results to date

### 5.1 Pipeline validation (positive control)

We downloaded the published mesh for PHerc. 0139 segment w035, rendered it ourselves from the raw scan, and ran the ink model. The known letters appear (reversed direction). The organisers' own render scores 97% / 98% against our 79% / 87%, so **our rendering loses some quality for a reason not yet found.** Brightness ranges match.

### 5.2 Training our own model

Two runs on the Mac (60,000 and 10,000 iterations; training loss fell from 0.605 to 0.451). On segments held out of training (w044, w040) the models performed at chance: they had memorised their four training segments. Conclusion: retraining the published recipe on a laptop does not beat the published checkpoints. The exercise taught held-out validation, memorisation, early stopping and fair-test controls, all of which a submission requires.

### 5.3 Search of PHerc. 0813

| Stage | Dates | Patches | Finding |
|---|---|---|---|
| v1, random seeds | to Dec 2 | 725 scored | **Invalid.** Most were crumpled, and the ranking favoured them. |
| Explicit seeds | night of Dec 2 | 1,544 | Blank. Demoted. |
| v2, expansion + texture gate | Dec 3 onward | about 581 confirmed, about 760 cm² | Grain only with `ink_9um`. |

Yield is falling: about 42 cm² of new sheet per hour on Dec 3, about 13 by Dec 4, with batches now taking about 29 minutes. The search is saturating the region it can reach from its starting patches.

### 5.4 Depth

A sweep of 12 depth windows across 64-layer renders of 8 confirmed patches, both directions, showed letters at no depth (about ±0.3 mm around the surface). An earlier depth test was void because it used crumpled patches.

### 5.5 Second model on a sample

reader-v3 on 8 confirmed patches: clean dark background, no letters.

---

## 6. Open questions

1. **Does reader-v3 see anything across all 581 patches?** Run started 2026-12-05 about 09:50; output in `…/v2/ink-reader3/`.
2. **Why does Hecate output a checkerboard?** The CPU result (2026-12-05) is pixel-identical to the GPU result, so the Mac GPU is not the cause. Suspects: no tile overlap (`--stride 64`), input brightness range, or declaring 9.6 µm spacing on 9.362 µm data.
3. **Why is our render weaker than the organisers'?**
4. **Is the surface in the right place?** Recent winners used whole-winding meshes snapped to the surface prediction, 66-layer renders, wider depth sweeps and ensembles of four models on rented GPUs.
5. **Is PHerc. 0813 the right scroll?** Sixteen other volumes are eligible. A community benchmark reports that `ink_9um` output "looks like noise" on some scrolls.
6. **Can growth be steered to unexplored sheet** (`tgt_overlap_count`)? Needs a small daytime test.

---

## 7. Standing rules

**Evidence**
- Open and look at outputs before reporting on their quality. State what was tested and what was not.
- Every claim about ink needs a control: known letters through the same pipeline, both directions, held-out data.

**Operations**
- Every command is labelled with its load and duration, and comes with a way to pause or stop.
- Pause: `bash ~/Projects/vesuvius-mac/scripts/pause.sh`; resume: `resume.sh`. Skip a night: `touch ~/Projects/vesuvius-mac/search/SUSPEND`.
- Night rule (agreed 2026-12-04): overnight, intervene only to stop something broken. Efficiency ideas are tested small, by day, and checked by eye first. Never edit `search-expand.sh` while it runs.
- Downloads are stated with name, source and size and run by Philip. No secrets in chat.

**Community and confidentiality**
- Discoveries stay private until announced: private repository, nothing in Discord, viewer local only.
- Discord forbids AI-written posts (except the `robots` channel). Pull requests need human-written commentary. Claude does not post, comment or push for Philip.

---

## 8. Command reference

| Purpose | Command |
|---|---|
| Nightly search (automatic, 22:15) | `bash ~/Projects/vesuvius-mac/scripts/search-expand.sh 5000 9.5 12 4` |
| reader-v3 over all confirmed patches | `bash ~/Projects/vesuvius-mac/scripts/reader-all.sh [workers] [hours]` |
| Positive control (w035) | `bash ~/Projects/vesuvius-mac/scripts/control-render-test.sh` |
| Depth sweep on confirmed patches | `bash ~/Projects/vesuvius-mac/scripts/depth-sweep2.sh [workers]` |
| Hecate CPU check | `bash ~/Projects/vesuvius-mac/scripts/hecate-cpu-check.sh` |
| Overnight training | `bash ~/Projects/vesuvius-mac/training/train-overnight.sh [iters] [batch] [name]` |
| Install nightly job | `bash ~/Projects/vesuvius-mac/scripts/install-nightly.sh` |
| Install viewer app | `bash ~/Projects/vesuvius-mac/scripts/install-viewer-app.sh` |

Data layout: `~/Projects/vesuvius-data/search/PHerc0813/v2/{segments,volumes,ink,ink-reader3,logs,rejected-segments}`; control files in `~/Projects/vesuvius-mac/search/v2/` (`texture.csv`, `quality.csv`, `report.csv`, `maps/`).

---

## 9. Journey

Dated entries, oldest first. Each ends with what was learned. This section is also the source material for a planned article series (section 10).

**Before 2026-11-27. Choosing a problem.** The Riemann Hypothesis was the first target; the roadmap showed how far the prerequisites reach. Erdős #64 followed as something computable now; the search ran, was written up, and closed. *Learned: pick problems where honest partial progress is visible and checkable.*

**2026-11-27. Entry survey.** Read the prize rules and three months of winners. Small awards go to people who hit real problems while running the tools; scanning the code for bugs with an AI is explicitly unwelcome. Philip joined the Discord and introduced himself in his own words. *Learned: read the community's rules before writing a line.*

**2026-11-27. First ink on a Mac.** The upstream build failed three ways; all three were fixed the same day. The published model ran on the Apple GPU first time and showed clear letters on a known segment. Someone else had reported the same build fixes two days earlier. *Learned: check who got there first before claiming anything.*

**2026-11-27 to 11-30. Committing to First Letters.** Chose the $50,000 First Letters prize and PHerc. 0813, set up VC3D, and began growing surface patches automatically. (Detail for these days is thin in this record; the repository's `LOG.md` holds more.)

**2026-11-30. First pull request.** Philip opened ScrollPrize/villa #2813, a macOS note for the ink tutorial, his first pull request anywhere. An automated reviewer recommends merging; human review is pending.

**2026-11-30 to 12-01. Training a model overnight.** Loss fell steadily; the model looked as if it was learning. On held-out segments it scored at chance. *Learned: a falling training loss proves nothing; only unseen data counts.*

**2026-12-02. The first search was invalid.** Looking at the raw CT under the top-ranked patches showed crumpled surfaces crossing several sheets. The ranking had been rewarding the worst patches, and the 725-patch negative result meant nothing. *Learned: look at the raw data under every score.*

**2026-12-02, night. 1,544 blank patches.** A new seeding method was reported as "98% smooth" without anyone opening a patch, and its share of the run was raised. Every patch was blank. *Learned: smooth and empty look the same to a number. Open the files.*

**2026-12-02 to 12-03. The viewer.** Philip asked whether shapes in a screenshot could be letters. A viewer was built so he could judge for himself, then made into a Mac app with pan, zoom, marks and training pages of real letters. *Learned: the human eye is an instrument here, and it needs calibrating on known ink.*

**2026-12-03. Texture gate and search v2.** The bend measure was replaced by a test of whether the image looks like papyrus fibre; seeding moved to expansion from known-good patches.

**2026-12-03, night. An unnecessary intervention.** A healthy run was stopped at 21:33 to add an untested "novelty" filter; yield fell. Reverted the next day, and the night rule was agreed. *Learned: do not change an unattended experiment on a hunch.*

**2026-12-04. Controls.** Our own render of known letters was readable by the model, which cleared the pipeline of blame, and revealed that our layer order is reversed. The depth sweep was redone properly and came back negative. The winners' write-ups showed methods well beyond ours. reader-v3 was installed and verified.

**2026-12-05. Scaling the second model.** Hecate's checkerboard reproduced on CPU, ruling out the GPU. reader-v3 started over all 581 confirmed patches.

---

## 10. Planned article series (backlog)

Philip intends to write a LinkedIn series about this work. **Decision: no separate log for now.** Section 9 is kept in dated, lesson-per-entry form so it can serve as the outline, and one record is easier to keep accurate than two. A separate drafting file becomes worthwhile when writing starts.

Constraints on anything published:
- Nothing about an unannounced discovery, including which patches or regions look promising.
- Articles are Philip's own writing; the Vesuvius community's rules on AI-written posts apply in its spaces.
- Credit upstream tools and the community models used.

Candidate themes: choosing a tractable problem; a command-line newcomer building scientific software on a Mac; the invalid first search and what "look at the data" means; training loss versus held-out truth; building an accessible viewer; working with an AI assistant, including its mistakes and the rules that followed.

---

## 11. Related records

- Repository `PJCogs/vesuvius-mac`: `LOG.md`, `scripts/`, `training/`, `search/`, `viewer/`. Many files are uncommitted since commit `ed04b35`.
- Project docs: `vesuvius-challenge-survey.md`, `vesuvius-mac-setup-notes.md`, `vesuvius-mac-status-2026-11-27.md` (historical); `erdos-64-*.md`.
- Upstream: ScrollPrize/villa pull request #2813; issue #2728.
- External sources read 2026-12-04: scrollprize.org prize and winners pages; `ArcheyChen/vesuvius-eligible-scouting`; `Nieuwlaar/pherc343-first-letters`; `LimeGS/ink-sdk`.
