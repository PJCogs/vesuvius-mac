# Reading a Herculaneum scroll on a MacBook: Vesuvius Challenge project record

**Project:** Vesuvius Challenge, First Letters prize (CogNexSys LLC)
**Investigator:** Philip Cognetta, working with Claude (Anthropic) as research assistant
**Repository:** `PJCogs/vesuvius-mac` (private until revision 1.8; cleared for publication) · local folder `~/Projects/vesuvius-mac`
**Status of this document:** closing account of the First Letters attempt (revision 1.8); later work will be recorded in new revisions
**Confidentiality:** lifted on 2026-12-30. The organisers announced the last First Letters prizes on 2026-12-28 (section 10)

## Revision history

| Rev | Date | Change |
|---|---|---|
| 1.8 | 2026-12-30 | Closing account. The organisers awarded every remaining First Letters prize on 2026-12-28, including PHerc. 0257 and PHerc. 0125, to other teams; this project found no legible letters. Adds the third area and its tests (50 patches tested, 48 meeting the thresholds), two negative imaging tests, a known-ink benchmark through our own pipeline, a page-layout test, a claim made and withdrawn on 2026-12-29, and a comparison with how the winners worked (section 6.11). Confidentiality lifted. Sections 1, 6.6, 6.7, 6.9, 7 and 10 amended; earlier text is kept as written. |
| 1.7 | 2026-12-22 | Color figures of the two training pages with known letters (section 6.1). Close-range gap check applied to the main shapes: the stepped stroke and the rows pass, both closed shapes fail. Best-depth picture tried and rejected. Aimed scouting built: starting from exact points failed, expanding from a small pool of named patches works; about 480 patches added around the second and third areas in two nights. Third area now the richest: several patches with columns of compact shapes on intact sheet, untested by the other models as of this revision. 36 tested, 34 confirmed. Pull request #2813 closed automatically and not reopened. |
| 1.6 | 2026-12-20 | Correction, same day. Philip marked spots in the viewer; a close look at the bare scan under them (2.8 mm windows, five depths) shows gaps in the sheet inside the best shapes on patch 221005325. The statement in revision 1.5 that these shapes lie "on undamaged sheet" is withdrawn. A seventh test, the close-range gap check, is added to section 5.5. |
| 1.5 | 2026-12-20 | PHerc. 0257 after five more scout runs: 2,487 patches, 31 tested, 29 confirmed against written thresholds, three separate written areas, and the first compact group of letter-sized shapes on undamaged sheet. Confirmation thresholds written down (section 5.5) and earlier counts corrected. Second wide patch failed. Viewer extended to PHerc. 0257 with patch-number search. Plan revised: stop broad scouting, aim at the second area and at sharper imaging. Scan resolutions added to the survey table. |
| 1.4 | 2026-12-15 | Full rewrite. Scope narrowed to the Vesuvius Challenge only; earlier unrelated work removed. Adds background on the scrolls and the competition, a statement of what we are trying to accomplish and what a submission requires, a list of what has been accomplished, a fuller history from the repository log (27 to 30 November especially), and a plan. Sections renumbered. No new experimental results since revision 1.3. |
| 1.3 | 2026-12-14 | Added the first-look survey of every remaining eligible scroll and the lasting way to switch off the nightly job. |
| 1.2 | 2026-12-12 | Added the PHerc. 0191 scout and the PHerc. 0257 candidate, the comparison with known letters, the same-face check, the combined-model picture, the candidate figure, and two methods that did not help. |
| 1.1 | 2026-12-10 | Added scouting across scrolls, the four-model check, the PHerc. 0125 candidate, the PHerc. 0813 negative result, and the withdrawn fine-tuning idea. |
| 1.0 | 2026-12-05 | First full record. |

How to revise: add a row above, change the affected sections, and add a dated entry to section 8 (History). Do not delete superseded findings; mark them superseded and say why. Negative results stay in.

---

## 1. Summary

This project is an attempt to win a **First Letters prize** in the Vesuvius Challenge: $50,000 for the first ten legible letters found inside a Herculaneum scroll that nobody has read. All of the work is done on one MacBook Pro by a newcomer to the command line, with an AI assistant writing the scripts, analysing the output and keeping this record.

**Outcome, 2026-12-30 (revision 1.8).** The attempt did not succeed. On 2026-12-28 the organisers announced that every remaining First Letters prize had been awarded. Two of them went to other teams for the two scrolls this project had spent most of its nights on: PHerc. 0257 and PHerc. 0125. Both winning entries relied on an ink model this project never ran (the public "Studio" model) and on surfaces far larger and more continuous than our 19 mm patches. Our own tests on PHerc. 0257 found responses that were consistent, one-sided and repeatable across independent tracings, and never legible. Section 6.11 gives the last eight days, including one claim that was wrong and was withdrawn the same day. The paragraphs below are kept as they stood at revision 1.7.

**Where things stood on 2026-12-22, after 26 days:**

- **No legible letters have been found.**
- The full pipeline runs on the Mac and is verified against a scroll with known letters. Four independent ink-detection models are installed and checked.
- All 17 eligible scrolls have had at least a first look. One was searched in depth and gave nothing (PHerc. 0813, about 1,150 patches). Twelve were set aside after a first scout. One could not be traced with our method.
- **One scroll, PHerc. 0257, has a strong candidate.** Of 2,966 patches, 36 have been taken through the full tests and 34 pass every written threshold: four models agree, in one depth direction only, in a layer about 0.1 mm thick. They fall in three separate parts of the scroll. The first shows four rows of letter-sized strokes about 5 mm apart. The second, about 8 cm away in the scan, holds a stepped stroke on continuous sheet and several closed shapes whose outlines coincide with gaps in the papyrus and so cannot be trusted (section 6.7). The third, searched on purpose for the first time on 2026-12-21, gave the most promising first looks of the project: several patches with columns of compact, letter-sized shapes on sheet that measures as intact. Those have been seen by one model only and are not yet tested.
- Two weaker candidates exist, on PHerc. 0125 and PHerc. 0483A.
- A side result: the project's first contribution to the challenge's open-source code, a pull request documenting how to build the tools on macOS. It drew no human review and was closed automatically after 14 days.

**What remains:** the limit is no longer finding ink-like marks; it is that the strokes are too soft to read. The work ahead is to make them readable, or have them read by someone qualified, and to build the controls a submission requires. The deadline is 2027-06-25.

---

## 2. Background

### 2.1 The Herculaneum scrolls

In AD 79 the eruption of Mount Vesuvius buried the Roman town of Herculaneum. In one villa, now called the Villa of the Papyri, a library of papyrus scrolls was carbonised by the heat and then sealed under volcanic material. Excavators found the scrolls in the 1750s. They are the only library to survive from the ancient world, and most of what has been read from them is Greek philosophy of the Epicurean school.

The scrolls look like lumps of charcoal. Papyrus that has been carbonised is brittle, and the layers are fused. For more than two centuries the only way to read one was to open it physically, which destroyed much of it. Several hundred scrolls were never opened and remain rolled. They are held mainly in Naples, with a small number in Paris, Oxford and London. Each has a catalogue number of the form "PHerc." followed by digits.

The difficulty for any imaging method is the ink. It is carbon-based, and so is the burnt papyrus it sits on. In an X-ray scan the two have almost the same density, so the writing is close to invisible.

### 2.2 The Vesuvius Challenge

The Vesuvius Challenge is an open competition to read the unopened scrolls from X-ray CT scans without touching them. It was launched on 15 March 2023 by Nat Friedman, Daniel Gross and Brent Seales, whose research group at the University of Kentucky had developed the "virtual unwrapping" approach. The organisers publish the scans, the software and the results openly (`scrollprize.org`, `github.com/ScrollPrize/villa`) and pay prizes for progress.

Milestones before this project began:

| Date | Event |
|---|---|
| October 2023 | The first word is read inside a closed scroll: a Greek word meaning "purple". Luke Farritor receives the first First Letters prize ($40,000), which required at least 10 letters in a 4 cm² area. |
| February 2024 | The 2023 Grand Prize ($700,000) goes to Youssef Nader, Luke Farritor and Julian Schilliger for reading more than 2,000 letters of one scroll (PHerc. Paris. 4), a text about pleasure, music and food. |
| 2024 to 2026 | More scrolls are scanned; tools for tracing surfaces and detecting ink improve; monthly progress prizes fund open-source work. By our reading of the site on 2026-11-27, about $2.2 million had been paid since 2023. |
| October to November 2026 | Five First Letters prizes are awarded for five further scrolls (PHerc. 343, 306B, 211, 846A, 846B), as read on the site on 2026-12-04. |

### 2.3 How a scroll is read

A scroll is a rolled sheet. In the scan it appears as a tight spiral of thin layers, often crushed and torn. Reading it takes three steps:

1. **Segmentation.** Trace one stretch of sheet through the 3D scan as a surface mesh. This is the hardest step: the layers touch, split and fold.
2. **Rendering.** Sample the scan along that surface, a few dozen voxels deep, to produce a flat stack of images as if the sheet had been unrolled.
3. **Ink detection.** A neural network trained on scrolls where letters are already known marks where ink sits. On some scrolls the ink shows as a faint raised or cracked texture; on others nothing is visible to the eye and only the model responds.

The organisers publish, for every scroll, a machine prediction of where sheet surfaces are. A tool called `vc_grow_seg_from_seed` can grow a patch of surface along that prediction automatically. That is what makes this project possible on a laptop without weeks of manual tracing.

### 2.4 The prizes open during this project

Read from `scrollprize.org/prizes` on 2026-11-27 and re-read on 2026-12-08:

| Prize | Amount | Requirement | Deadline |
|---|---|---|---|
| 2027 Grand Prize | $800,000 first place, $1 million in total | Fully unroll and make readable one of 13 eligible scroll scans, with an open-source pipeline | 2027-06-25 |
| **First Letters** | **$50,000 per scroll, up to five more scrolls** | **10 legible letters within one 4 cm² area of an eligible scroll** | **2027-06-25** |
| PHerc. Paris. 4 title | $50,000 | Find the title of the first scroll read | Open until won |
| Progress prizes | $250 to $20,000, monthly | Open-source tools, models, methods or data that help read the scrolls | Monthly |

**Eligible for First Letters (17 volumes):** PHerc. 0125, 0175A, 0175B, 0191, 0257, 0268, 0358, 0483A, 0483B, 0490A, 0490B, 0800, 0813, 0826, 1203, 1218, 1545.

### 2.5 The field we entered

From the entry survey of 2026-11-27 and later reading:

- The community is active and skilled. On 2026-11-26, twenty submissions were under review for a single scroll (PHerc. 1545).
- Recent winners used methods well beyond a single model on a single patch: an ensemble of four ink models, each run at 31 depths and averaged; continuous surfaces spanning whole windings of a scroll; a 24 GB NVIDIA GPU.
- The published write-up of the PHerc. 343 submission states that none of its models was trained on the target scroll. A related repository reports single-scroll fine-tuning as a negative result.
- Small progress prizes go to people who hit real problems while running the tools and fix them, including several for Apple Silicon. Scanning the code for bugs with an AI is explicitly unwelcome.
- Community rules: Discord forbids AI-written posts outside one channel; pull requests need human-written commentary; discoveries must not be made public before the organisers announce them.

---

## 3. What we are trying to accomplish

### 3.1 Primary goal

Win a First Letters prize: produce an image, from an eligible scroll nobody has read, in which a papyrologist can read ten letters inside one 4 cm² area.

### 3.2 What a submission must contain

From the prize page:

| Requirement | Our status |
|---|---|
| Our own surface mesh in tifxyz format, flattened with low distortion | Have: every patch is our own tracing |
| One programmatically generated image with at least 10 legible letters in 4 cm² | Have the image pipeline and a candidate figure; **do not have 10 legible letters** |
| No manual marking of characters | Met: rows and scale bar are drawn by script |
| No overlap between the model's training data and the area shown | Met: none of the published models was trained on these scrolls |
| Image labelled with scroll, 1 cm scale bar, letter dimensions and text-row marks | Have, in `candidate-figure.png` |
| A reproducible method (container, or written instructions and a video) | Scripts exist and are committed; not yet packaged |
| False-positive mitigation, for example plausible different letters on a held-out region | Not started |
| Held-out validation | Not started |
| Findings not made public until the prize is announced | Observed (section 10) |

### 3.3 Secondary goals

1. **Show that this work can be done on one Apple Silicon laptop by a newcomer to the command line, and record how.** The challenge's documentation assumes Linux and NVIDIA hardware.
2. **Contribute back.** Fix or document what we trip over, in the project's own repository, in Philip's own words.
3. **Keep a record honest enough to publish.** Philip plans an article series about the journey (section 11). Negative results and mistakes stay in.

### 3.4 The gap, stated plainly

We can now find ink-like signal and tell it apart from papyrus structure with some confidence. We cannot yet turn it into letters anyone can read. On our best patch the strokes are about as soft as real letters appear under the same model on a known scroll, which is encouraging, but "consistent with writing" is not "legible". Closing that gap, or learning that it cannot be closed with public models on this scan, is the work that remains.

---

## 4. What has been accomplished

**Infrastructure**
- Built the challenge's Python tools and the VC3D desktop application from source on macOS 27 and Apple Silicon, after the published instructions failed in three ways and the released application crashed on launch.
- Ran published ink models on the Apple GPU: a whole known segment in 1 min 38 s, against 7 min 4 s on CPU.
- Wrote about 50 scripts covering search, scouting, quality gating, cross-checking, depth testing, combining models, ranking and reporting, all with pause and stop controls.
- Built an accessible local viewer for inspecting patches, as a Mac application; extended on 2026-12-20 to PHerc. 0257 with search by patch number.

**Method**
- An automatic pipeline: grow a surface patch, render it, test whether it is really papyrus sheet, run ink detection in both depth directions, rank, inspect.
- A texture-based quality gate that replaced a geometric one after the first search proved invalid.
- A battery of seven tests for a candidate mark, each added after a specific false alarm (section 5.5).
- A scouting method that gives a first look at a new scroll in under an hour, and a whole-night loop that covered eleven scrolls in under seven hours.

**Results**
- A positive control: known letters on PHerc. 0139 are recovered through our own rendering.
- A clean negative on PHerc. 0813 from three models over about 1,150 patches.
- A survey of every eligible scroll.
- A strong candidate on PHerc. 0257: 34 patches confirmed in three written areas, with a figure in the form the prize requires for the first area.
- A way to aim the search at a chosen part of a scroll (section 5.6), used to add about 480 patches around two of those areas in two nights.

**Learning**
- Three training exercises that demonstrated, on our own hardware, why a falling training loss proves nothing and why held-out validation is required.

**Contribution**
- Pull request #2813 to `ScrollPrize/villa`: a macOS note for the ink-detection tutorial. Philip's first pull request anywhere. An automated reviewer recommended merging and a second contributor confirmed it on different hardware, but no maintainer reviewed it. A repository bot closed it on 2026-12-21 for 14 days without activity. Philip chose not to reopen it.

**Scale of the work**

| Scroll | Patches kept |
|---|---|
| PHerc. 0813 | about 1,150 |
| PHerc. 0125 | 1,435 |
| PHerc. 0257 | 2,966 |
| Thirteen others (first scouts) | 217 in total |

---

## 5. Equipment and methods

### 5.1 Equipment and software

| Item | Detail |
|---|---|
| Machine | MacBook Pro M5, 18 cores (6 performance, 12 efficiency), 128 GB RAM, macOS 27; 1.3 TB free on 2026-12-22 |
| Upstream code | `~/Projects/villa` (clone of `ScrollPrize/villa`, branch `docs/ink-tutorial-macos-note`) |
| Python | `cd ~/Projects/villa/vesuvius && uv run --extra models python …` (add `--with zarr` to read volumes) |
| Surface tools | `vc_grow_seg_from_seed`, `vc_render_tifxyz` in `~/Projects/villa/volume-cartographer/build-macos/bin`; VC3D desktop viewer |
| Our code | `~/Projects/vesuvius-mac` (`scripts/`, `training/`, `search/`, `viewer/`, `docs/`) |
| Data | `~/Projects/vesuvius-data` (outside git) |
| Data source | S3 bucket `vesuvius-challenge-open-data`, fetched by Philip with `aws s3 … --no-sign-request` |

### 5.2 macOS findings

- The tutorial's one-line setup (`uv sync --extra models`) fails on a Mac in three successive ways: about 30 missing Homebrew libraries; `Could NOT find OpenMP_C`, because Apple's compiler ships no OpenMP; and undefined symbols at link time, because Apple's `ranlib` cannot index the libraries the LLVM compiler produces. The fix is Homebrew LLVM as compiler plus LLVM's `ar` and `ranlib`. `scripts/mac-uv-sync.sh` applies it; the build then takes 2 min 45 s. Upstream issue #2728 had reported the same causes two days earlier, so this is independent confirmation, not a new finding.
- The released VC3D application for macOS crashes at launch on macOS 27. Building it from source with the project's own script works (325 s).
- In VC3D the tutorial's Control + right-click does nothing useful on this Mac; Command + right-click opens the volume menu.
- PyTorch runs on the Apple GPU (`--device mps`). Mirror averaging and 0.75 tile overlap also work there.
- Workload that leaves the laptop usable by day: one GPU job plus 4 to 6 CPU workers. Overnight: GPU plus 12 CPU workers.
- Closing the lid sleeps the Mac even while a script holds a stay-awake request, unless it is on power with an external display. On 2026-12-11 this stretched an eight-minute step to four hours. Overnight runs need the lid open and the charger connected.
- A scheduled job stopped with `launchctl bootout` comes back at the next login. `launchctl disable` keeps it off.

### 5.3 Surface growing and quality gates

`vc_grow_seg_from_seed` grows a patch along the organisers' surface prediction. A standard patch is about 19 mm square (2,040 pixels at 9.36 µm) and 3 to 4 cm².

| Seeding mode | Outcome |
|---|---|
| Random seed (v1) | About 90% of patches were crumpled: the surface cut across several sheets. |
| Explicit seed coordinates for a search | Failed: 1,544 blank patches in one night. Withdrawn for searching; still used to place a single patch at a known point. |
| **Expansion (v2, current)** | Seeds on the edge of an existing good patch. Step 20, minimum area 0.5 cm², 50 generations, `tgt_overlap_count` 3. |
| Explicit points taken from the rim of a good patch (2026-12-20) | Failed: 8 of 8 patches cut across layers (starbursts), although every point lay on a sheet the tracer had itself followed. One of the 8 passed the texture gate at 0.56. Withdrawn. |
| **Aimed expansion (2026-12-20, current for aimed work)** | The same expansion mode, given a target folder (the pool) that holds only the patches we name, so those are the only edges it can start from. Kept patches join the pool. About half the patches grown are kept. |

Gates:
- **Bend gate (superseded):** angle between neighbouring surface normals. It passed non-papyrus material and rejected the best patch.
- **Texture gate (current):** `scripts/texture_gate.py`. The middle layer is cut into 64-pixel tiles; a tile counts as papyrus fibre if it is filled, has contrast, has gradient energy in a set range and low directional coherence. A patch is kept if at least half its tiles pass. Limitation: thresholds were tuned on the same six hand-judged patches used to validate it.
- **Empty-volume gate:** rejects renders that are nearly blank.

### 5.4 Ink models

| Model | Source | Result on our render of known letters (PHerc. 0139 w035) |
|---|---|---|
| `ink_9um` hybrid 3D/2D, seeds 42 and 43 | `scrollprize/ink_9um` | 0.91 separation score |
| reader-v3 | `domenicor046/reader-v3` | 0.92 |
| Hecate | `scrollprize/hecate` | 0.85; the strictest of the four |
| dense_native | `Nieuwlaar/ink9um-dense-native` (checksum verified) | 0.92 |
| Our own retrained models | this Mac | Did not generalise (section 6.2) |

Third-party model files are checked with a restricted load before use, because the standard loader would execute whatever the file contains.

**Depth direction.** Our renders stack layers in the opposite order to the organisers'. On our renders the known letters are read only in the "reversed" direction, so both directions are always run. Separately grown patches can face either side of the sheet, so the good direction varies from patch to patch.

**Orientation.** Patches that read in reverse are the right way round, like the control. Patches that read forward face the other way and need flipping left to right.

### 5.5 Tests applied to a candidate mark

A mark is treated as ink-like only if it passes all of these. Each was added after a specific false alarm.

| Test | What it rules out |
|---|---|
| Several independent models respond at the same place | An artefact of one model |
| One depth direction only | Structure running through the sheet (weave, grains) |
| Response peaks at the traced surface and vanishes about 0.1 mm either side (64-layer depth sweep, nine windows) | Cracks, dense particles, a misplaced surface |
| Same mark in separately grown patches, compared after aligning them by 3D position | An artefact of one tracing |
| Not parallel to the fibre directions in the bare scan (share of stroke pixels within 15° of the local fibre, against 17% by chance) | Papyrus weave |
| Ink on the same physical face in every patch of a sheet: patches reading in opposite directions must face opposite ways | A response unrelated to the written surface |
| Close-range gap check (added 2026-12-20): the bare scan in a window about 3 mm across, at five depths through the sheet, set beside the ink picture at the same scale | A "letter shape" whose outline or enclosed centre is really the edge of a hole or a missing flake of papyrus. A model cannot respond where there is no sheet, so gaps carve shapes out of any response |

Ranking by bright area alone favours weave and blotches. Shape, and the tests above, are needed.

**Written thresholds for "confirmed" (set down 2026-12-20).** Until this revision the first three tests were judged from printed numbers case by case, and the running count drifted by one. A patch is now counted as confirmed only if all of these hold, measured at the pixels where reader-v3 exceeds 0.75:

| Measure | Threshold |
|---|---|
| Each of `ink_9um` seed 42, seed 43 and dense_native, mean in the direction with ink | at least 0.50 |
| The same three, direction with ink minus the other direction | at least 0.10 |
| Hecate, mean in the direction with ink | at least 0.40 |
| Depth sweep in the direction with ink: highest of nine windows | at least 0.70 |
| Depth sweep: the higher of the two outermost windows | at most 0.50 |
| Depth sweep in the other direction: highest window | below 0.50 |

The check is `scripts/confirm_tested.py`, run on Claude's side; it writes `scout/<scroll>/tested.csv`, one row per tested patch with every number above. The thresholds were chosen after seeing the data, to match the judgments already made, so they make the count reproducible; they are not an independent validation. "Confirmed" means ink-like by these tests. It does not mean read. The fibre-angle, crack and repeat tests are applied separately and are recorded per patch in section 6.7.

### 5.6 Scouting, combining and inspecting

- **Scouting.** `scripts/scout.sh <scroll>` reads the scan and prediction names from a saved listing, downloads the scroll's surface data if absent (13 to 19 GB), grows 24 patches at random, keeps those that pass the texture gate, grows 24 more outward from the keepers, and runs reader-v3 in both directions. `scripts/scout-night.sh` repeats expansion rounds until a time limit.
- **Aimed scouting.** `scripts/scout-near.sh <scroll> <label> <per-round> <rounds> <workers> <patch> …` copies the named patches into a pool folder and lets the tool expand only from there, round after round, rendering, gating and reading each new patch as the ordinary scout does. Results land in the usual scout folders. A round of 24 takes about 15 to 20 minutes with 12 workers. The texture gate is known to let some streaky patches through, so kept patches are looked at before being relied on.
- **Combined picture.** `scripts/ensemble.sh` runs reader-v3, the two standard models and dense_native at five depths around the ink layer, with 0.75 tile overlap and mirror averaging, in the direction that showed ink (about 37 minutes per patch). The 20 pictures are contrast-stretched per model and averaged.
- **Inspection.** The Scroll Patch Viewer (`/Applications/Scroll Patch Viewer.app`, local only) shows each patch with a depth slider, pan and zoom, contrast controls, model overlays, a letter-size reference box and exportable marks. It is keyboard-accessible with labelled controls and visible focus. Training pages show real letters so the eye learns what ink looks like. A second local viewer covers the PHerc. 0125 patches. Since 2026-12-20 the viewer also holds PHerc. 0257 patches (every tested patch and the 30 strongest untested ones; `scripts/build_viewer_scout.py` adds more), with a scroll selector, a "Find patch number" box that accepts one or several full or partial numbers, an overlay for each model, a Mirror switch that turns forward-reading patches the right way round, and an ink-only view. It is opened the same way as before.

---

## 6. Results

### 6.1 Pipeline validation (positive control)

We downloaded the published mesh for PHerc. 0139 segment w035, rendered it ourselves from the raw scan, and ran each ink model. The known letters appear, in the reversed direction. The organisers' own render scores higher than ours for the standard model (97% against 79% on one measure) while Hecate scores the same on both, so our rendering loses some quality for a reason not yet found.

A caution learned here: w035 is in the models' training set. Its labels cover 1.3% of the segment. The bold letters in a model's output there are exactly the labelled strokes; outside them the model shows rows of soft blobs along the lines of writing. That is what unlabelled real writing looks like to these models.

**What verified letters look like (figures added in revision 1.7).** The two training pages in the viewer are segments w035 and w039 of PHerc. 0139, where the letters are known. The figures are composed from the viewer's own images, with the same colors: known ink in cyan, model output in amber, over the scan at the label depth.

![Figure 1. PHerc. 0139, segment w035, about 25.7 by 23.3 mm. Known ink in cyan over the scan.](figures/fig1-w035-known-ink.jpg)

*Figure 1. PHerc. 0139, segment w035 (training page), about 25.7 by 23.3 mm. Known ink is shown in cyan over the scan. Scale bar 5 mm.*

![Figure 2. Detail of w035, 8.4 mm across: scan only, known ink in cyan, ink model output in amber.](figures/fig2-w035-detail.jpg)

*Figure 2. Detail of w035, 8.4 mm across. Left: the scan alone, in which the letters cannot be seen. Middle: the known ink (cyan). Right: the standard ink model's output (amber) on the same spot. Letters here are 3 to 4 mm tall. Two things to note for our own candidates: the model's strokes are as thick and soft as the labels, and the sheet under real letters is full of gaps too, so a gap inside a shape does not by itself make the shape false. Scale bar 2 mm.*

![Figure 3. PHerc. 0139, segment w039, about 29.0 by 13.2 mm. Known ink in cyan over the scan.](figures/fig3-w039-known-ink.jpg)

*Figure 3. PHerc. 0139, segment w039 (training page), about 29.0 by 13.2 mm. Known ink in cyan. No model output is stored in the viewer for this page. Scale bar 5 mm.*

These pages are in the models' training data, so they show what a model reports where it was taught, not what it can find unaided.

### 6.2 Training our own model (learning exercise)

| Run | Outcome |
|---|---|
| 600 iterations on w035 | Learned only the average: output 0.417 on ink, 0.414 on blank papyrus |
| 6,000 iterations | Found 41% of labelled ink; by eye, blobs |
| Two 6,000-iteration models, one with two labelled regions hidden | On the hidden regions the second model was right 37% of the time against 31% by chance, while its training loss was slightly lower than the other's |
| 60,000 and 10,000 iterations on four segments | At chance on two held-out segments |

Conclusion: retraining the published recipe on a laptop does not beat the published checkpoints, and a model can memorise its labels while its loss falls. The exercise taught held-out validation, which a submission requires.

### 6.3 PHerc. 0800 (2026-11-27, revisited 12-07)

The only eligible scroll with published segments (six). The organisers had already run three models on them. Our sweep of six checkpoints in both directions gave speckle that moved between checkpoints, which is what noise does. Our later reader-v3 run showed blurred horizontal bands and no strokes. Set aside as probable fibre texture.

### 6.4 PHerc. 0813: searched in depth, negative

| Stage | Dates | Patches | Finding |
|---|---|---|---|
| First hand-made segment | Nov 27 to 28 | 1 | Blobs in a grid resembling the weave |
| v1, random seeds | to Dec 2 | 725 scored | **Invalid.** Most were crumpled, and the ranking favoured them |
| Explicit seeds | night of Dec 2 | 1,544 | Blank |
| v2, expansion and texture gate | Dec 3 to Dec 13 | about 1,150 confirmed | See below |

| Model | Coverage | Finding |
|---|---|---|
| Standard (`ink_9um`) | all confirmed patches | Grain only |
| reader-v3 | 581 patches, both directions | Highest high-confidence share 1.5% (known letters: 7.2%); blotches and weave |
| Hecate | 10 strongest patches | Speckle |
| Depth sweep | 8 patches, 12 windows, both directions | Letters at no depth |

The search was saturating the region it could reach, with yield falling from about 42 cm² of new sheet per hour to about 13. Closed.

### 6.5 Hecate and a self-inflicted checkerboard (2026-12-05 to 12-06)

Hecate's first output was a grid of bright and dark squares. The Mac GPU was suspected and cleared by an identical CPU run. The cause was our own speed setting, which placed tiles edge to edge with no overlap. With the default half-overlap Hecate scores 0.85 on our render of known letters and 0.53 in the wrong direction.

### 6.6 PHerc. 0125: weak candidate (writing later read by another team; see 6.11)

1,435 patches over two nights. One feature passed every test: a 12 mm cluster of marks including a ring about 1.7 mm across, confirmed by four models, in one direction only, in a layer about 0.1 mm thick, and reproduced in five separate tracings (correlation 0.79 to 0.93).

Limits: no letter can be named; a 37.8 cm² patch centred on it shows no lines of writing around it; other bright patches on this scroll turned out to run parallel to the fibres. It is an isolated cluster.

### 6.7 PHerc. 0257: candidate as it stood on 2026-12-22 (writing later read by another team; see 6.11)

Scan: 9.362 µm, the only scan published for this scroll. Scouting: 19 patches from the first scout, 816 by 2026-12-12, 2,487 by 2026-12-20 after five further runs (four nights and one day at half strength), and 2,966 by 2026-12-22 after two nights of aimed scouting.

**Count on 2026-12-22:** 36 tested, 34 confirmed. The five added since the paragraph below are all in the second area and are described under "Aimed scouting" further down.

**Tested patches (2026-12-20).** 31 patches have been taken through the four-model check and the depth sweep. Against the thresholds in section 5.5, 29 are confirmed and 2 are not. Across the 29, at the marks: `ink_9um` seed 42 reads 0.53 to 0.73 and seed 43 0.58 to 0.71; dense_native 0.63 to 0.74; Hecate 0.44 to 0.77; the depth profile peaks at 0.76 to 0.80 and falls to 0.28 to 0.44 at the outermost windows; the other direction never exceeds 0.40 at any depth. The two that fail: 094017500 (forward), where the three models are not clearly one-sided (0.44 to 0.49 in the other direction); and 014314422 (reversed), where one model reads 0.49 against a threshold of 0.50 and every other measure passes. Earlier chat reports counted 014314422 as a pass and had miscounted the earlier patches by one; their running totals (14, 21, 25, 29) are superseded by `tested.csv`.

**Three written areas.** The confirmed patches fall in three separate parts of the scan (coordinates in voxels; distances are straight lines in the scan, not along the sheet):

| Area | Approximate position (x, y, z) | Patches | Character |
|---|---|---|---|
| First ("rows") | 3,600 to 4,800; 3,300 to 5,000; z 12,200 to 15,500 | 22 | Rows of letter-sized strokes; the largest and best-covered area, about 31 mm long in z |
| Second | 4,100 to 4,700; 3,700 to 5,400; z 4,400 to 5,300 | 4 | The crispest shapes so far, about 8 cm from the first area |
| Third | 3,700 to 4,500; 2,600 to 3,400; z 9,900 to 10,700 | 3 | Compact arch-like and angular strokes; first seen 2026-12-17 |

The second area was first noticed on 2026-12-16, but patch 022550034, confirmed on 2026-12-11 with a T-shaped stroke, already lay in it; its position was not looked at then.

**Second area in detail.**
- *Patch 071514868 (forward).* Two crisp shapes in the mirrored close-up: a stepped angular stroke 2.9 by 1.2 mm and a closed, roughly triangular loop 1.4 by 1.7 mm. Fibre angle 21% within 15° (chance 17%). Repeats in two separately grown patches at 0.76 and 0.84. Fine crack lines run under the loop in the bare scan. In the combined picture (four models, five depths) both shapes survive on a much cleaner background.
- *Patch 221005325 (forward), 4 mm away.* **Corrected in revision 1.6: see "Close-range check" below; the sheet is not undamaged at this scale.** Three compact shapes on one line, just above a damaged band: an upright stroke with a bar across its top, about 2.7 mm tall; a short separate stroke; and a triangle about 2.4 mm tall with a closed centre. Fibre angle 21%. All three survive the combined picture, slightly softer than in the single-model picture; agreement between pairs of models there is 0.40 to 0.86. As a guess only, the first resembles tau or gamma and the triangle delta or alpha. This is Claude's reading of a blurred picture and is not a reading.
- *Patch 032642133 (reversed).* Passes, least cleanly: dense_native also responds in the other direction (0.58) and the layer fades more slowly (0.44 at the edge).

**Close-range check of Philip's marks (2026-12-20).** Philip marked four spots on patch 221005325 and two on the rows patch in the viewer. For each, the bare scan was cut out in a 2.8 mm window at layers 11, 14, 15, 16 and 19 of 28 and set beside the ink pictures (`crosscheck/marks-221005325.jpg`, `marks-215935698.jpg`, `marks-scan-layers.jpg`).

| Mark | What the models say there | What the scan shows there |
|---|---|---|
| 221005325 mark 1 (the upright with a bar) | All four respond (0.62 to 0.66; Hecate 0.50); thin layer (0.27, 0.68, 0.25); other direction 0.25 | Dark vertical gaps in the sheet at every depth, beside and below the bar. The dark space under the bar in the ink picture lines up with a gap |
| 221005325 mark 2 (the triangle) | Three respond (0.62 to 0.69); Hecate does not (0.09); the layer fades slowly on one side; other direction up to 0.48 | A dark, roughly triangular gap bounded by a crack, at every depth. The "closed centre" of the triangle lines up with it |
| 221005325 mark 3 | Three of four respond; seed 42 does not (0.36) | Mostly continuous sheet with a fine crack. The response is a round blob, not a stroke |
| 221005325 mark 4 | No model responds (0.28 to 0.39; Hecate 0.00) | Regular weave with bright specks, which are dense particles. Not ink by any test |
| Rows patch marks 1 and 2 (bottom edge) | reader-v3 strong; others mixed (Hecate 0.15 and 0.62) | Torn, crumpled sheet with a wide gap across the window. Outside the rows used in the candidate figure; unreliable ground |

Reading of this: the response on patch 221005325 is still one-sided and confined to a thin layer, and the other depth direction, which sees the same gaps, shows no shapes, so gaps alone do not produce it. But the *shapes*, the bar over an upright and the triangle with a closed centre, cannot be taken as letter forms, because their outlines coincide with where papyrus is missing. The coarse crack check of 2026-12-19 (9.5 mm windows, one averaged depth) had called this sheet clean; it was too coarse to see gaps of 0.3 to 1 mm. The same close-range check is owed on patch 071514868 (stepped stroke and loop) and on the rows of the first area before any shape there is described as a letter form.

**Close-range gap check on the main shapes (2026-12-20 and 12-22).** `scripts/gap_check.py` measures, for each large stroke, how much of the stroke and of a 0.3 mm band around it is gap (scan below 55% of the patch median over the middle layers), against the patch as a whole, and saves the windows for viewing.

| Shape | Gap on the stroke | Gap around it | Whole patch | Verdict |
|---|---|---|---|---|
| Stepped stroke, 071514868 | 1% | 2% | 3% | Passes; continuous sheet |
| Closed loop, 071514868 | 17% | 23% | 3% | Fails; heavily broken sheet |
| Triangle, 221005325 | 13% | 22% | 3.5% | Fails |
| Upright stem, 221005325 | 0% | 1% | 3.5% | Passes; the bar across its top was not measured separately |
| Rows patch 215935698, main stroke group (4.1 by 2.3 mm) | 9% | 7% | 9% | No worse than its surroundings |
| Rows patch, five other strokes in the rows | 1 to 8% | 6 to 15% | 9% | Mostly in line with the patch |
| Rows patch, two strokes at the bottom edge | 11 to 27% | 18 to 20% | 9% | Fail |

The rows sheet is damaged throughout, so its pass is weaker than the stepped stroke's. Figure 2 is a caution in the other direction: the sheet under known letters also shows many dark gaps, so failing this check makes an outline untrustworthy; it does not prove the response false.

**Aimed scouting (2026-12-20 to 12-22).** Three runs of `scout-near.sh`:

| Run | Pool at start | Rounds | Kept | Distance from the area's centre |
|---|---|---|---|---|
| Second area, night of 12-20 | 4 confirmed patches, then 3 from a day test | 20 | 157 in total | median 9 mm; 110 within 15 mm |
| Third area, evening of 12-21 | 3 confirmed patches | 20 | 214 | median 13 mm; 129 within 15 mm |
| Second area again, night of 12-21 | 161 | 15 | 264 in total (107 new) | median 9 mm |

Findings in the second area:
- The marks on patch 221005325 reappear in two separately grown patches, 230516031 and 220853198, at correlations of 0.89 and 0.87 after alignment (52% and 33% overlap). The stepped-stroke patch 071514868 overlaps 221005325 by 36% and matches at 0.83: they are one sheet. Forty-six patches now overlap it.
- Five new first looks were tested on 2026-12-21 and all meet the thresholds. By eye across four models and nine depths: 221003330670 shows several separate strokes (two parallel uprights, a bar, an L-like form) in every model including Hecate, and its largest stroke is on continuous sheet (3% gap against 9%); 221002145921 shows an angular zig-zag, fainter in three of the models; 221003423972 and 220230343862 each show a single curved stroke and pass only marginally (the other depth direction reads 0.45 to 0.60), the second with a hole at the foot of the stroke; 221003451899 passes the numbers and shows no shaped stroke at all, only a field of blobs. That last patch shows the thresholds can be met by texture alone.

Findings in the third area (first looks, reader-v3 only, not yet tested by the other models or the depth sweep):
- Sixteen of the 214 patches exceed 1% high-confidence area, all in one depth direction. By eye the sheet there is woven and largely intact, better than in the second area.
- Several patches show compact shapes about 1 to 2.5 mm across arranged in columns or short runs: 192545897 (a column of four or five), 210808528 (two columns), 002408012, 220123506 (two T-like forms), 210713216 (a run of four marks on one line), 234138566.
- Gap check by the numbers: on 192545897, 210808528, 002408012 and 234138566 the large strokes carry 0 to 4% gap against 4 to 8.5% for their patches, the cleanest result of any patch so far. On 192530549 every stroke is gappier than its patch (13 to 29% against 5%); 005802815 and 210713216 are mixed.
- These are the most promising first looks of the project, and they are first looks. No letter is read.

**Third area.** Patch 055646203 (reversed): three arch-like shapes in a row, mostly on clean sheet with fine cracks nearby; fibre angle 22%; repeats in one neighbour at 0.56 on a 13% overlap, a weaker repeat than in the first area. Patches 122817720 and 155127042, confirmed 2026-12-20, lie 10 mm away.

**Checks still owed on the newer patches.** The fibre-angle test has been run on the seven patches tested on 2026-12-18 (20% to 23% within 15°, all pass) and a coarse crack check by eye: four have their marks on clean sheet; on 042214666, 051942816 and 221109671 some marks sit on or beside a crack and are discounted. The repeat test has been run on only one of those seven. None of the eight patches confirmed on 2026-12-19 and 12-20 has had the fibre, crack or repeat test.

**First area: the patches described in revision 1.4.**

| Patch (last 9 digits) | What it shows | Extra tests |
|---|---|---|
| 215935698, reversed | Four rows about 5 mm apart; stroke groups 2 to 2.3 mm tall: an S-shaped hook, a ring-like form, an arch, a Y-shaped stroke and two parallel uprights | Fibre angle 20% within 15° (chance 17%); repeats in six same-sheet patches, correlation 0.65 to 0.78; reappears in the wide patch, 0.75 |
| 095304077, reversed | Curved, connected strokes 4 to 5 mm across; same sheet as the rows | Fibre angle 18%; repeats, 0.73 to 0.77. One horizontal stroke lies on a crack and is discounted |
| 095047034, reversed | Short scattered strokes | Repeats, 0.79 to 0.80 |
| 094915317, forward | Hooks and curved strokes | Depth only |
| 211540273, 042639213, 022550034, reversed | Chain of curved strokes; wavy stroke with dots; T-shaped stroke | Four models and depth |
| 005755047, 231038691, reversed | Dense short strokes; a few hooks | Four models and depth |
| 045027107, forward | The rows patch seen again from a separate tracing | Correlation 0.88 with the rows patch |
| 052934987, forward | A neighbouring layer under 1 mm from the rows | Repeats in three patches, 0.73 to 0.84. Two strokes cross a crack and are discounted |

(Patch 022550034 in the row above lies in the second area, not the first.)

Further findings:
- **Same face.** Across six patches on the sheet, those reading forward face the opposite way from those reading in reverse (surface normals agree at −0.96 to −1.00 and +0.99 to +1.00). The ink is on one physical face.
- **Comparison with known letters.** Beside reader-v3 output on PHerc. 0139 w035, the rows patch has the same stroke width and row spacing. Real letters there also appear as thick soft strokes, only some crisp enough to read.
- **Combined picture.** Cleaner background, same strokes, no finer. Pairwise agreement between the four models' pictures is 0.59 to 0.91 on the rows patch.
- **Candidate figure.** `scout/PHerc0257/ensemble/auto_grown_20261210215935698/candidate-figure.png`, generated by script with scale bar and row marks; 11.8 by 19.1 mm (2.3 cm²).

Limits:
- No letter can be named. Shape descriptions are Claude's reading of blurred pictures, not a papyrologist's.
- The flat region is small. In a 39.4 cm² patch centred on the rows, only about 20 by 25 mm is woven sheet; the rest is torn and swirled layers with no response.
- Repeats across tracings read the same scan data twice. They rule out a tracing artefact, not a scan artefact.
- All four models share training data, so they can share a blind spot.
- More confirmed patches have not made anything more readable. From 8 to 29 confirmed patches the pictures stayed equally soft.
- Scouting is not aimed. Of the 18 strongest patches from the night of 2026-12-19, all were near the first area and none near the second, where the best shapes are.

### 6.8 Methods that did not help

- **Wide patch.** A 39.4 cm² patch grown in 17 minutes confirmed the rows and showed no lines of writing: the tracer leaves the sheet where the papyrus is disturbed. The same happened on PHerc. 0125. A second wide patch, grown on 2026-12-17 from a point on the surface of patch 071514868 in the second area (41.7 cm²), failed outright: both models show a starburst of radial streaks, the sign that the tracer cut across layers, and neither shape from the small patch is visible. Wide growth is withdrawn.
- **Local best depth (2026-12-20).** For each neighbourhood of about 1 mm the picture was built from whichever of the nine depth windows responds most (`scripts/best_depth.py`), on patches 221005325 and 071514868. At the existing strokes nothing changed (0.79 before and after; edge sharpness the same). The bright area grew by about 70%, but it doubled in the other depth direction, which holds no ink: the method was selecting noise. The strokes already sit at the best depth, so the traced surface is not wandering through the ink layer there. Rejected, and the re-rendering step that depended on it is dropped.
- **Stitched map.** Forty-six small patches were placed in one frame by 3D position. The map shows response filling the flat region and little outside it, but strokes are smeared to about twice their width. Placement is good to roughly 0.5 mm, too coarse to align letter strokes. Single patches remain the sharpest pictures.

### 6.9 First look at every other scroll

Each scroll had one scout of up to 48 patches. A first scout is a small sample: it shows where not to spend the next night, and does not rule a scroll out the way 1,150 patches did for PHerc. 0813.

| Scroll | Patches kept | Reader output, top patches by eye | Verdict |
|---|---|---|---|
| 0175A | 32 | Haze and large blotches following cracks; two patches bright in both directions | Set aside |
| 0175B | 8 | Hazy bands, blobs | Set aside |
| 0191 | 16 | Faint blotches on a rough sheet | Set aside |
| 0268 | 0 | None: the renders show a starburst, so the tracer cuts across layers | Not traceable with our method |
| 0358 | 30 | Broad haze, a few blobs | Set aside |
| 0483A | 23 | Diagonal bands; one patch with small separate marks | Weak candidate |
| 0483B | 25 | Two-sided haze; one patch with bright blobs | Set aside |
| 0490A | 3 | Almost no response | Set aside |
| 0490B | 10 | Almost no response | Set aside |
| 0826 | 21 | Haze, blobs | Set aside |
| 1203 | 18 | Regular grid, one-sided | Weave; set aside. Its 2.4 µm scan is untried |
| 1218 | 19 | Faint grid, blobs | Set aside |
| 1545 | 12 | Haze | Set aside |

Scan resolution of the volume each scout used, from the listing of 2026-12-07: 9.362 µm for PHerc. 0191, 0358, 0826, 1203 and 1545 (and for 0125, 0257 and 0813); 8.640 µm for PHerc. 0175A, 0175B, 0268, 0483A, 0483B, 0490A, 0490B and 1218 (and for 0800). PHerc. 1203 is the only eligible scroll with a second, finer scan (2.403 µm).

Two patches were taken through the four-model check and the depth sweep:
- **PHerc. 0483A, patch 222851179, forward.** Three models agree clearly and a fourth weakly; one direction only. The depth profile rises sharply at the surface (0.27 to 0.78) but fades slowly on the deep side, so the layer is not thin as on PHerc. 0257. A cross-shaped mark shows in reader-v3 only. Weak candidate.
- **PHerc. 0483B, patch 230315770, forward.** Fails: Hecate barely responds, the reverse direction is also raised, and the bright blobs persist through every depth window, which points to dense particles.

### 6.10 An idea withdrawn: fine-tuning on the target scroll (2026-12-09)

We considered training a model on its own confident marks from the candidate scroll. Reading the winners' published material first showed that they had not done this and that the idea had been tested and reported as a failure. Withdrawn before any compute was spent.

---

### 6.11 The last eight days and the outcome (2026-12-22 to 12-30)

**Third area of PHerc. 0257.** Six patches from the aimed scout of 2026-12-21 were taken through the full tests on 12-22 and all six met every threshold. Three more aimed scouts followed (226, 227 and 237 patches kept). Eight further patches were tested by 12-28. Totals: 50 patches tested, 48 meeting the thresholds. The best single result was a run of five compact shapes, 1 to 2.5 mm each, on patch 20261223015639792: four-model agreement on 84% of the marked area against 2.4% elsewhere, every shape passing the gap check, and the same sheet seen in four other tracings at 0.73 to 0.90 agreement. A neighbouring patch (20261224000132603) reached 92% agreement.

**Patch rotation.** Auto-grown patches are not all turned the same way. The direction of the scroll's axis in each picture was measured from the grid's z coordinate. On several third-area patches a run that looked vertical on screen lay around the scroll, the direction a line of writing takes. Any reading of shapes must begin with this measurement.

**Fibre angle.** At stroke pixels, 21 to 25% of strokes lay within 15 degrees of the local fibre and 14 to 18% at right angles to it; chance is 17% for each. The strokes were not generally following the weave.

**Two imaging tests, both negative.**

| Test | Result |
|---|---|
| Tile overlap raised from 0.75 to 0.875 (reader-v3, three depths, one patch) | Pictures agree with the originals at 0.999 to 1.000; fine detail unchanged; 522 s per picture against about 110 s |
| Reading at 13 depths instead of 5 | Not run: it averages the same output and was dropped after the overlap result |

**A claim made and withdrawn (2026-12-29).** A comparison of edge steepness reported that the model draws known ink about six times more sharply than anything on PHerc. 0257, and the 8 am report concluded that the response on this scroll was faint everywhere. The comparison was unfair: the known-ink picture was the viewer's copy, stored at half size, which doubles edge steepness per pixel. Three hours later the same measure was applied to a proper benchmark, page w035 traced and rendered through our own pipeline on 2026-12-04 and read by the same model at the same pixel size:

| Picture | Sharpest-edge score (99.9th percentile of gradient at half resolution) |
|---|---|
| Known ink through our pipeline (w035) | 0.082 |
| Best of 7,312 pictures on PHerc. 0257 | 0.066 |
| Typical PHerc. 0257 picture | 0.028 |

The softness of our pictures is normal for this model. The earlier statement is withdrawn. Lesson: compare pictures only at equal pixel size, and find the benchmark before drawing the conclusion.

**The page test.** Side by side at the same scale, known ink shows lines of writing across the full width of a patch, about 4.8 mm apart, with strong ink on 3 to 6% of the area. Our best third-area run is a single run with nothing beside it and 1.4% strong ink. A line-spacing score (autocorrelation of the ink profile across 18 directions) gave 0.47 to 0.61 on dense known text, 0.45 on the first-area patch 20261210215935698, and 0.16 to 0.21 on the third-area patches. The score is rough and sparse patches can score high by chance, so the pictures were inspected as well. A final aimed scout of the first area (169 patches) and an averaged mosaic of 13 tracings, about 48 by 38 mm, showed the four stacked marks persisting in a strip about 6 mm wide and nothing extending sideways into lines.

**Other scrolls by the same measures.** No scroll sampled showed a page-like patch. The samples other than PHerc. 0125 (about 1,360 patches) were 3 to 32 patches each, too few to rule anything out.

**Outcome.** On 2026-12-17 the organisers awarded PHerc. 358, a scroll on our list, and said four First Letters prizes remained. On 2026-12-28 they announced the last four: PHerc. 125, 257, 1218 and 1545. This project learned of both announcements on 12-28 and 12-30; the organisers' pages had not been checked since before 12-17.

**How the winning entries differed from ours.**

| | This project | Winning entries (from the organisers' announcements) |
|---|---|---|
| Ink model | reader-v3, with four others as cross-checks | The public Studio model, alone or combined with reader-v3; on PHerc. 257, Studio models without extra training |
| Surface | Auto-grown patches about 19 mm across | Large continuous surfaces: a spiral fitted to the scroll's full height (PHerc. 125); surfaces grown and repaired in an iterative loop and checked against the raw scan (PHerc. 257) |
| False-positive check | Layer-direction test, depth test, model agreement, gap check, repeat across tracings | The layer-direction test is reported for PHerc. 358 |

**What this does and does not show.** There is legible writing in PHerc. 0257 and PHerc. 0125. Our method did not find it. We do not know whether our candidate areas coincide with the regions the winners read; that comparison has not been made. Passing every test in section 5.5 was not sufficient for legibility, and section 5.5 should be read with that in mind.

---

## 7. Open questions and plan

*Revision 1.8: this section is kept as written on 2026-12-22. The First Letters prize it plans for closed on 2026-12-28. Current direction: publish this record and the repository, submit the macOS fixes, the laptop scout and the checks to the organisers' monthly Progress Prizes, and scope an Apple Silicon run of the Studio model with side-by-side comparisons.*

### 7.1 Open questions

1. **Is the PHerc. 0257 candidate readable by an expert?** We can show rows of letter-sized strokes; we cannot name letters. Whether and when to seek the organisers' view is Philip's decision.
2. **Can the strokes be made finer?** This is now the main question. Combining four models at five depths cleans the background only, on three patches in two areas. Untried: Hecate inside the combined picture, more depths (the winners used 31), and a surface fitted more closely to the sheet. There is no finer scan of this scroll to turn to.
3. **Can we follow one sheet further than 20 mm?** Three wide patches left the sheet or cut across layers. The winners used a different tool for whole windings. Our route is now many ordinary patches placed side by side (section 7.2, part A).
4. **Why is our render weaker than the organisers' for the standard model?**
5. **Would the 2.4 µm scan of PHerc. 1203 change the picture there?** Not tried; our models are built for about 9 µm.
6. **What would count as a control?** The swirled regions around the flat sheet give no response, which is a start, not a control.

### 7.2 Plan

**Status on 2026-12-22.** Part A is done in a different form from the one planned below: exact starting points failed (A2 as written), aimed expansion from a pool passed its test the same evening, and both the second and third areas have had a night (A3, A4). In part B, B1 was tried and rejected and B4 is dropped; B2 and B3 are untried. Next, in order: (1) four-model check and depth sweep on the best third-area patches, viewed with the gap windows; (2) repeat test on those that pass, now that neighbours exist; (3) B2 and B3 on the best patch that survives; (4) the false-positive control, which matters more now that a shapeless patch has met the thresholds.

Revised 2026-12-20. Broad scout nights on PHerc. 0257 stop: they add confirmed patches of the same softness, mostly in the first area. Effort moves to the second area, in two parts. Each step is tested small by day and looked at before it is used at night.

**Part A. Aim the scout at the second area.**

How the scout chooses places now: the growing tool picks its own starting points, at random or on the edge of any existing patch, so we cannot steer it. It can, though, be given an exact starting point, which is how single patches have been placed. The plan uses that.

| Step | What | Load | Passes if |
|---|---|---|---|
| A1 | New script `scout-near.sh <scroll> <patch> …`: take points near the rim of the named patches (read from their own surface grids, so they lie on the sheet), grow an ordinary 50-generation patch from each, render, apply the texture gate, run reader-v3 both ways, all into the usual scout folders | None to write | Reviewed before running |
| A2 | Day test: 8 starting points around patches 071514868 and 221005325 | 6 CPU workers and GPU, about 20 minutes | At least half the patches pass the texture gate and overlap their parent; pictures looked at |
| A3 | If A2 passes: one night aimed at the second area, growing outward ring by ring from each new keeper | 12 CPU workers and GPU, overnight | More than the present 4 confirmed patches there; the shapes on 221005325 seen again in a separate tracing |
| A4 | Same for the third area | As A3 | As A3 |

Risk: explicit starting points failed once before (1,544 blank patches on 2026-12-02), because those points were not on a sheet. Here every point is read from a patch that passed the gate, and A2 exists to catch a repeat.

**Part B. Sharper pictures of the second area.** Three changes, cheapest first, each judged on patch 221005325 and on the known letters of the control (PHerc. 0139 w035) run the same way. A change is kept only if the control's letters get sharper too; a change that sharpens our candidate but not the control is treated as an artefact.

| Step | What | Load | Why it might help |
|---|---|---|---|
| B1 | Local best depth: from the nine depth pictures we already have, find for each 1 mm neighbourhood the depth where the response peaks, and build the picture from that depth instead of one depth for the whole patch | None on the Mac; computed from existing files | If the traced surface wanders in and out of the 0.1 mm ink layer, a single depth blurs or misses strokes |
| B2 | Finer depth steps: the combined picture at every layer within ±6 of the peak (13 depths, not 5), still four models | GPU, about 1.5 to 2 hours per patch | The ink layer is thinner than our present step of 3 layers |
| B3 | Hecate in the combined picture at the same depths | GPU, about 2 to 3 hours per patch | Hecate is the strictest model and has the cleanest background (0.02 to 0.05) |
| B4 | A better-fitted surface: re-render the patch along the local best depth found in B1, then rerun the models | 4 CPU cores and GPU, about 1 hour | Removes the blur at its source; only worth doing if B1 shows the surface wanders |

Caution on B1: picking the best depth at each place also picks the best noise. It is judged against the other depth direction, which holds no ink and must stay dark under the same treatment.

**Standing items.**

| Step | Purpose | Load |
|---|---|---|
| Close-range gap check on every described shape | Patch 071514868, the rows of the first area, the third area; decides which shapes are worth sharpening at all, so it comes before part B | Claude's side, none on the Mac |
| Finish the owed checks | Fibre, crack and repeat tests on the 15 patches tested since 2026-12-18 | Claude's side, none on the Mac |
| False-positive control | Run the identical pipeline on a region known to be blank and on a mirrored or shuffled input | GPU, about an hour |
| Held-out validation | Show the method recovers known letters it was not tuned on | GPU, about an hour |
| Package the method | Written instructions and a recording, as the prize requires | No compute |
| Decision: approach the organisers | Their papyrologists judge legibility; only they can say whether this is a reading | Philip's decision |

---

## 8. History

Dated entries, oldest first. Each ends with what was learned where there was a lesson. This section is the source material for the planned article series.

**2026-11-27. Choosing the challenge.** Philip chose the Vesuvius Challenge as his next project and asked for an entry survey. The survey read the prize rules and three months of winners. Small awards went to people who hit real problems while running the tools. The first plan was modest: follow the published ink-detection tutorial on a Mac, log every failure, and offer the fixes as a progress-prize entry. Philip joined the Discord and introduced himself in his own words. *Learned: read the community's rules before writing a line.*

**2026-11-27. Four attempts to build.** The tutorial's one-line setup failed on a missing JSON library, then on OpenMP, then at link time. Each failure was traced to its cause in the project's own build files, and the fourth attempt succeeded. About one hour from first attempt to a working environment.

**2026-11-27. First ink on the Mac.** The published model ran on the Apple GPU on the first try and showed clear letters on a known segment in 1 min 9 s; the whole segment took 1 min 38 s, against an estimate of 10 to 30 minutes. Then the discovery that someone else had reported the same build fixes two days earlier. *Learned: check who got there first before claiming anything.*

**2026-11-27. A change of goal.** With inference at two minutes per segment, the laptop could do real searching, not only a tutorial walkthrough. A listing of the open data showed 17 eligible scrolls, only one with published segments, and that the organisers had already run three models on those. The goal became First Letters.

**2026-11-27, late. VC3D and the first segment.** The released desktop application crashed on launch; a source build ran. Working through the application with Philip's permission to control the screen, the first surface patch was grown on PHerc. 0813, a scroll with no submissions listed: 1.58 cm² in under two minutes, with clear papyrus fibres.

**2026-11-28. First reading of our own segment, and a search.** Six checkpoints in both directions on that patch gave blobs in a grid, no letters. A script was built to grow, render and score patches automatically; the first four showed the model responding to creases and cracks. A comparison with known letters showed the score could not separate writing from creases without looking.

**2026-11-28. What the labels are.** The known segment's labels cover 1.3% of it. The bold letters in the model's output are exactly the labelled strokes. *Learned: a model reading its own training data shows what it was told, not what it can find.*

**2026-11-30. First pull request.** Philip opened ScrollPrize/villa #2813, a macOS note for the ink tutorial, after the author of the earlier issue asked him to. His first save had reworded the whole tutorial; only the note was submitted. An automated reviewer edited it, recommended merging and assigned a maintainer.

**2026-11-30 to 12-01. Training lessons.** Three short training runs and one overnight run. Loss fell steadily; on regions hidden from the model it scored barely above chance while its loss was the lowest of all. *Learned: a falling training loss proves nothing; only unseen data counts.*

**2026-12-02. The first search was invalid.** Looking at the raw scan under the top-ranked patches showed crumpled surfaces crossing several sheets. The ranking had been rewarding the worst patches, and the 725-patch negative result meant nothing. *Learned: look at the raw data under every score.*

**2026-12-02, night. 1,544 blank patches.** A new seeding method was reported as "98% smooth" without anyone opening a patch, and its share of the run was raised. Every patch was blank. *Learned: smooth and empty look the same to a number. Open the files.*

**2026-12-02 to 12-03. The viewer.** Philip asked whether shapes in a screenshot could be letters. A viewer was built so he could judge for himself, then made into a Mac application with training pages of real letters. *Learned: the human eye is an instrument here, and it needs calibrating on known ink.*

**2026-12-03. Texture gate and search v2.** The bend measure was replaced by a test of whether the image looks like papyrus fibre; seeding moved to expansion from known-good patches.

**2026-12-03, night. An unnecessary intervention.** A healthy run was stopped at 21:33 to add an untested filter; yield fell. Reverted the next day, and the night rule was agreed. *Learned: do not change an unattended experiment on a hunch.*

**2026-12-04. Controls.** Our own render of known letters was readable by the model, which cleared the pipeline of blame and revealed that our layer order is reversed. The depth sweep was redone properly and came back negative. The winners' write-ups showed methods well beyond ours. reader-v3 was installed and verified.

**2026-12-05 to 12-06. Hecate, and a self-inflicted checkerboard.** *Learned: measure before theorising, and distrust your own shortcuts first.*

**2026-12-06 to 12-07. Three blank readings.** reader-v3 over 581 patches, then Hecate on the best ten: nothing on PHerc. 0813. *Learned: a clean negative is a result. Stop digging where three instruments agree there is nothing.*

**2026-12-07. Breadth instead of depth.** Philip asked whether we could look on sheet nobody has segmented. On PHerc. 0813 we already were; the better question was which scroll. A listing showed all 17 eligible scrolls could be scouted the same way. The first scout, of PHerc. 0125, took an hour and showed a row of separate marks with a ring among them.

**2026-12-07 to 12-08. Trying to break the candidate.** Two more models lit the same marks. A depth sweep showed the response switching on at the surface and off 0.1 mm either side. The same row appeared in four separately grown patches. Philip marked spots in the viewer, and checking his marks against the bare scan exposed that one "stroke" patch ran parallel to the fibres. *Learned: the tests that matter are the ones that could have failed.*

**2026-12-09. A plan withdrawn.** *Learned: read what the people ahead of you wrote down.*

**2026-12-09 to 12-10. Two corrections.** A large patch was grown at the ring. The evening report said the row was missing from it. It was not: the two patches faced opposite ways and had been compared by eye without alignment. Mapped properly, they matched at 0.87. *Learned: align before comparing; check both directions; a wrong negative is as costly as a wrong positive.* The wide view did show something true and less welcome: the row is a short isolated cluster.

**2026-12-10. A second candidate scroll.** PHerc. 0191 gave faint blotches and was set aside within the hour. PHerc. 0257 gave short curved strokes that four models agreed on, in a thin layer, on one side, across the fibres, and again in separately grown patches.

**2026-12-11. Rows.** A night of scouting took PHerc. 0257 from 19 patches to 637. One showed four groups of strokes stacked about 5 mm apart, and it survived every test. A wide patch confirmed the rows and showed nothing more. A stitched map came out blurrier than any single patch. *Learned: wider and more are not sharper.*

**2026-12-11, afternoon. A closed lid.** A scout stalled for eight hours. The log looked like a network failure; Philip said the lid had been shut. *Learned: ask what happened to the machine before diagnosing the software.*

**2026-12-12. What real letters look like to this pipeline.** Twenty pictures per patch made the background cleaner and the strokes no thinner. Set beside the same model's output on known letters, our rows have the same stroke width and spacing. Patches reading in opposite directions turned out to face opposite ways, so the ink is on one face of the sheet. A candidate figure shows about five nameable shapes in 2.3 cm². *Learned: compare with the control before judging a picture as too blurred to be writing; and count honestly against the target.*

**2026-12-12, night. The job that came back.** The PHerc. 0813 search, switched off two days earlier, ran again at 22:15. The command used to stop it lasts only until the next login, and the 22:00 check-in ran fifteen minutes too early to see it start. *Learned: "off" has to survive a restart; and a check that runs before the thing it checks proves nothing.*

**2026-12-13 to 12-14. The whole field in a night.** One scout by day, then eleven scrolls overnight in under seven hours. None showed strokes like PHerc. 0257; one could not be traced; one patch on PHerc. 0483A partly passed the tests and one on 0483B failed. *Learned: breadth is cheap once the method is a script. The answer was the scroll we already had, and now we know that instead of hoping it.*

**2026-12-15. Record rewritten** as revision 1.4, limited to this project.

**2026-12-15 to 12-16. A second place.** Three more patches near the rows passed every test; one was the rows patch itself, found again by a separate tracing. Then a patch with two crisp shapes, a stepped stroke and a closed loop, turned out to lie about 8 cm from the rows. The scroll has writing-like marks in more than one place. Philip asked whether the next job could be started for him overnight; it cannot, so he pasted a one-line wait loop that started it when the running job ended. *Learned: look at where a patch is, not only at what it shows.*

**2026-12-17. A wide patch that failed, and nine new leads.** The link to the Mac was down at the morning check, so the wide-patch command was held back until a starting point could be read from the patch's own files. Grown that evening, the wide patch was a starburst: the tracer cut across layers. The night's scout gave nine one-sided first looks. Seven were tested; six pass the thresholds written down three days later and one misses by 0.01. One of the six is in a third place.

**2026-12-18, night. A decimal point.** The overnight chain was given 6.5 hours for the scout. The script accepts whole numbers only, and the Mac sat idle from 12:56 am. The risk had been flagged in the same message that contained the mistake. *Learned: a risk worth mentioning is a risk worth removing.*

**2026-12-19. Three shapes on clean sheet.** The crack check, promised twice and delayed, showed that one second-area patch carries three letter-sized shapes side by side on undamaged papyrus. A day scout at half strength recovered the lost night and added support for the third area.

**2026-12-20. Counting properly, and a change of plan.** The combined picture kept all three shapes. Written thresholds replaced case-by-case judgment: 31 tested, 29 confirmed, and the running totals reported in chat had been one too low. A patch confirmed nine days earlier turned out to lie in the second area unnoticed. All 18 of the night's strongest patches were near the rows, none near the better shapes. Philip agreed to stop broad scouting and aim at the second area and at sharper pictures. He asked to look at the patches himself by number; the viewer had held only PHerc. 0813 since 3 December and was extended the same day. *Learned: when the count of findings rises and the quality does not, the search has stopped being the constraint.*

**2026-12-20, afternoon. Philip's marks, and a withdrawn claim.** Within minutes of the viewer update Philip marked spots on the best second-area patch and pasted them. Cutting the bare scan out at close range under each mark showed gaps in the papyrus inside the two shapes just described as sitting on undamaged sheet: the triangle's closed centre is a hole. The response is still one-sided and thin, but the shapes are not evidence of letters. Revision 1.5 was corrected the same day. *Learned: a check done at the wrong scale is not a check. Look at a stroke at the size of a stroke. Philip's marks prompted in minutes a question that four models and six tests had not been asked.*

**2026-12-20, evening. Two methods fail and one is rebuilt.** The gap check, applied to the other shapes, passed the stepped stroke and the rows and failed the loop. The best-depth picture added noise and nothing else. The aimed scout's first version started the tracer from exact points on good patches; all eight test patches cut across layers, as the wide patches had. It was rewritten the same evening to let the tool expand from a folder holding only the named patches, tested (3 of 8 kept, all three real sheet) and run overnight. *Learned: when a tool works one way and fails another, change what you feed it, not how you drive it.*

**2026-12-21. The aimed scout works; a pull request ends quietly.** 157 patches around the second area by morning. The best shapes there were seen again in two separate tracings, and two patches thought to be neighbours turned out to be one sheet. At 3:15 am a bot closed pull request #2813 for 14 days without activity; no person had reviewed it. Philip decided to let it go. He also asked that the record show the two training pages in color.

**2026-12-22. The third area.** Pointed at the third area from a pool of three patches, the scout kept 214 in one evening. Sixteen exceed 1% and several show columns of compact shapes on sheet that measures as intact, the best first looks so far. Five second-area patches passed the tests, one of them a shapeless field of blobs. *Learned: a threshold that a blank-looking patch can pass is a floor, not a verdict.*

**2026-12-22 to 12-24. Tests pass; the pictures stay soft.** Six third-area patches met every threshold, then four more. Patch rotation was measured for the first time and several runs of shapes proved to lie in the line direction. An upright view of the best run showed five rounded shapes and no strokes.

**2026-12-25 to 12-27. A pause.** The Mac was unreachable for two days over Christmas and no job ran for three nights. On 12-27 a test of finer tile overlap changed nothing at five times the cost.

**2026-12-28. Reading what others did.** A measurement suggested the model was responding only faintly. The organisers' pages showed PHerc. 358 awarded on 12-17 to a team using a model we had not tried.

**2026-12-29. A wrong claim and its correction.** The morning report said known ink was six times sharper than anything on PHerc. 0257. By 11 am a fair benchmark showed the two were about equal, and the claim was withdrawn. The real difference was layout: known ink comes as several evenly spaced lines.

**2026-12-30. The prize closes.** The organisers had announced the last four First Letters prizes on 12-28, PHerc. 0257 and 0125 among them. Philip chose to publish the record and to aim a contribution at the Progress Prizes.

---

## 9. Standing rules

**Evidence**
- Open and look at outputs before reporting on their quality. State what was tested and what was not.
- Every claim about ink needs a control: known letters through the same pipeline, both directions, held-out data.
- Before comparing two patches, align them by their 3D positions and check both depth directions.
- Check a stroke's angle against the fibre directions in the bare scan before calling it letter-like.
- Read the project log before calling something new ground.
- Read what winners published before designing a new method.

**Operations**
- Every command is labelled with its load and duration, and comes with a way to pause or stop.
- Pause: `bash ~/Projects/vesuvius-mac/scripts/pause.sh`; resume: `resume.sh`. Stop a scout before its next round: `touch ~/Projects/vesuvius-mac/search/SUSPEND`.
- Night rule (agreed 2026-12-04): overnight, intervene only to stop something broken. Efficiency ideas are tested small, by day, and checked by eye first. Never edit a script while it runs.
- The Mac is also Philip's working machine. Daytime jobs leave capacity for his other work.
- Downloads are stated with name, source and size and run by Philip. No secrets in chat.
- Claude reads GitHub notification emails directly and does not ask for them to be pasted.

**Community**
- Discord forbids AI-written posts (except the `robots` channel). Pull requests need human-written commentary. Claude does not post, comment or push for Philip.

---

## 10. Confidentiality

Until 2026-12-28 the prize rules required that a discovery was not made public before the organisers announced it, and this record named candidate scrolls that could not be shared. On 2026-12-28 the organisers announced the last First Letters prizes, including those for PHerc. 0257 and PHerc. 0125. No discovery of ours is pending, so the restriction no longer applies. Philip cleared the record and the repository for publication on 2026-12-30.

The organisers' other rules still apply: their Discord does not accept AI-generated posts outside its designated channel, and pull-request commentary must be written by a person.

---

## 11. Planned article series

Philip intends to write a LinkedIn series about this work, focused on the Vesuvius Challenge (stated 2026-12-05). Section 8 is kept in dated, lesson-per-entry form so it can serve as the outline. A separate drafting file becomes worthwhile when writing starts.

Constraints: section 10 applies in full; the articles are Philip's own writing; upstream tools and community models are credited.

Candidate themes: a command-line newcomer building scientific software on a Mac; the invalid first search and what "look at the data" means; training loss against held-out truth; building an accessible viewer; working with an AI assistant, including its mistakes and the rules that followed; why a clean negative result is worth having; how to test a finding you want to be true.

---

## 12. Command reference

| Purpose | Command |
|---|---|
| Scout a scroll (under an hour) | `bash ~/Projects/vesuvius-mac/scripts/scout.sh <scroll> [random] [expansion] [workers]` |
| Overnight scout of one scroll | `bash ~/Projects/vesuvius-mac/scripts/scout-night.sh <scroll> <hours> [per-round] [workers]` (whole hours only; by day use `8 24 6`) |
| Start a job when the running one ends | `while pgrep -f "scripts/<running-script>" >/dev/null; do sleep 30; done; <next command>` |
| Scout several scrolls in turn | `for s in <scroll> <scroll> …; do [ -e ~/Projects/vesuvius-mac/search/SUSPEND ] && break; bash ~/Projects/vesuvius-mac/scripts/scout.sh $s 24 24 12; done` |
| Aimed scout around named patches | `bash ~/Projects/vesuvius-mac/scripts/scout-near.sh <scroll> <label> <per-round> <rounds> <workers> <patch> …` (test `8 1 6`; night `24 20 12`) |
| Close-range gap check (Claude's side) | `python scripts/gap_check.py <scroll> <17-digit name> <fwd-or-rev> [strokes]` |
| Cross-check with the other three models | `bash ~/Projects/vesuvius-mac/scripts/crosscheck.sh <scroll> <suffix>:<fwd-or-rev> …` |
| Depth sweep | `bash ~/Projects/vesuvius-mac/scripts/depth.sh <scroll> <suffix> …` |
| Combined picture (needs the depth stack) | `bash ~/Projects/vesuvius-mac/scripts/ensemble.sh <scroll> <suffix>:<fwd-or-rev>:<peak-start> …` |
| One large patch at a known point | `bash ~/Projects/vesuvius-mac/scripts/big-patch-any.sh <scroll> <label> <x> <y> <z> [generations]` |
| Recheck patches set aside by a failed gate | `bash ~/Projects/vesuvius-mac/scripts/recheck-rejected.sh <scroll> <name-prefix>` |
| Positive control (w035) | `bash ~/Projects/vesuvius-mac/scripts/control-render-test.sh` |
| List predictions for all eligible scrolls | `bash ~/Projects/vesuvius-mac/scripts/list-predictions.sh` |
| Build the Python tools on a Mac | `bash ~/Projects/vesuvius-mac/scripts/mac-uv-sync.sh` |
| PHerc. 0813 search (closed) | `bash ~/Projects/vesuvius-mac/scripts/search-expand.sh 5000 9.5 12 4` |
| Keep the old nightly job off | `launchctl bootout "gui/$(id -u)/com.cognexsys.vesuvius-search"; launchctl disable "gui/$(id -u)/com.cognexsys.vesuvius-search"` |
| Install the viewer app | `bash ~/Projects/vesuvius-mac/scripts/install-viewer-app.sh` |
| Open the viewer | Scroll Patch Viewer in Applications, or `open ~/Projects/vesuvius-data/viewer/index.html` |
| Add tested and listed scout patches to the viewer (Claude's side) | `python scripts/build_viewer_scout.py <scout-root> <viewer-dir>` |
| Recount tested patches against the thresholds (Claude's side) | `python scripts/confirm_tested.py <scroll>` → `scout/<scroll>/tested.csv` |

Data layout for scouting: `~/Projects/vesuvius-data/scout/<scroll>/{segments,volumes,ink-reader3,rejected-segments,depth,crosscheck,ensemble,big}`; control files in `~/Projects/vesuvius-mac/search/scout/<scroll>/`.

Data layout for the PHerc. 0813 search: `~/Projects/vesuvius-data/search/PHerc0813/v2/`; control files in `~/Projects/vesuvius-mac/search/v2/`.

---

## 13. Glossary

| Term | Meaning |
|---|---|
| PHerc. | Catalogue prefix for a Herculaneum papyrus |
| Segment, patch | A traced piece of sheet surface. Ours are about 19 mm square |
| tifxyz | The mesh format the challenge uses: three image files giving the x, y and z of each surface point |
| Render | The flat image stack sampled from the scan along a surface |
| Surface prediction | The organisers' machine estimate of where sheet surfaces lie in a scan |
| Forward, reversed | The two orders in which a model can read a render's layers |
| High-confidence share | Fraction of a picture where a model's output exceeds 0.75 |
| MPS | The Apple GPU backend for PyTorch |

---

## 14. Related records and sources

- Repository `PJCogs/vesuvius-mac`: `LOG.md` (detailed entries for 27 to 30 November), `scripts/`, `training/`, `search/`, `viewer/`, `docs/`.
- Earlier project notes, now historical: `vesuvius-challenge-survey.md`, `vesuvius-mac-setup-notes.md`, `vesuvius-mac-status-2026-11-27.md`.
- Upstream: ScrollPrize/villa pull request #2813 (closed automatically 2026-12-21, not merged); issue #2728.
- Figures: `docs/figures/` in the repository (three files, section 6.1).
- Challenge pages: `scrollprize.org/prizes`, `scrollprize.org/winners`, `scrollprize.org/firstletters`, `scrollprize.org/grandprize` (background in section 2.2 checked against the last two on 2026-12-15).
- Community material read 2026-12-04 and 12-09: `ArcheyChen/vesuvius-eligible-scouting`; `Nieuwlaar/pherc343-first-letters`; `Nieuwlaar/ink9um-dense-native`; `LimeGS/ink-sdk`.
