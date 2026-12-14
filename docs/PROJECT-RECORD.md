# Reading a Herculaneum scroll on a MacBook: project record

**Project:** Solving the World's Mysteries (CogNexSys LLC)
**Investigator:** Philip Cognetta, working with Claude (Anthropic) as research assistant
**Repository:** `PJCogs/vesuvius-mac` (private) · local folder `~/Projects/vesuvius-mac`
**Status of this document:** living record; update it whenever a result, method or rule changes

## Revision history

| Rev | Date | Change |
|---|---|---|
| 1.3 | 2026-12-14 | Adds the first-look survey of every remaining eligible scroll (section 5.14): none rivals PHerc. 0257. Records the lasting way to switch off the nightly job after it restarted itself (sections 1.4, 3.1, 5.14, 6, 8, 9). |
| 1.2 | 2026-12-12 | Adds the PHerc. 0191 scout (set aside) and the PHerc. 0257 candidate: rows of letter-sized strokes that pass every test, a comparison with known letters, the same-face check, the combined-model picture and a candidate figure. Records two things that did not work (wide patch, stitched map), the closed-lid sleep finding, and five new scripts (sections 1.4, 3, 3.1, 4.5, 4.7, 5.11 to 5.13, 6, 8, 9, 10, 11). |
| 1.1 | 2026-12-10 | Adds scouting across scrolls, the four-model check, the PHerc. 0125 candidate, the PHerc. 0813 negative result, the withdrawn fine-tuning idea, and two corrections (sections 1.4, 4.5, 5.6 to 5.10, 6, 7, 8, 9, 10). |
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

**Our goal: a First Letters prize.** $50,000 for the first 10 legible letters within a 4 cm² area of an eligible, previously unread scroll. Deadline 2027-06-25. As read on scrollprize.org on 2026-12-04, five such prizes had been awarded in October and November 2026 (PHerc. 343, 306B, 211, 846A, 846B). Our first target was **PHerc. 0813**; since 2026-12-07 the work has moved to scouting other eligible scrolls, with candidates on **PHerc. 0125** (section 5.9) and, the stronger of the two, **PHerc. 0257** (section 5.12). The prize page, re-read on 2026-12-08, still lists 17 eligible volumes including PHerc. 0125, with up to five more awards.

A submission needs: our own surface mesh (tifxyz format), a programmatically generated image, no overlap with model training data, false-positive controls, held-out validation, and a reproducible method. **A discovery must not be made public before the organisers announce it.**

### 1.3 The secondary goal

Show that this work can be done on one Apple Silicon laptop by a newcomer to the command line, and record how. This produced the project's first open-source contribution (section 9, 2026-11-30).

### 1.4 Where things stand (2026-12-14)

**No legible letters have been found.** What we have:

- A verified pipeline, and four working ink models that all read known letters on our own render.
- A negative result on PHerc. 0813, and PHerc. 0800 and 0191 set aside after scouting.
- A candidate on PHerc. 0125: an isolated 12 mm cluster of ink-like marks that passes every test but shows no lines of writing around it.
- **A stronger candidate on PHerc. 0257** (section 5.12): eight patches confirmed by four models, in one depth direction, in a layer about 0.1 mm thick. The best shows four rows about 5 mm apart with stroke groups 2 to 2.3 mm tall, on a flat region of sheet roughly 20 by 25 mm. The same pipeline gives pictures of the same character on known letters. About five distinct stroke shapes can be pointed to in 2.3 cm²; the prize asks for ten legible letters in 4 cm².
- A first look at every eligible scroll (section 5.14). None of the others shows strokes like PHerc. 0257; one patch on PHerc. 0483A is a weak candidate. PHerc. 0257 is the scroll to work on.

**Both candidates are confidential** under the prize rules (section 7).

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
| Machine | MacBook Pro M5, 18 cores, 128 GB RAM, macOS 27, about 2.0 TB free (2026-12-12) |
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
- A LaunchAgent (`com.cognexsys.vesuvius-search`) used to start the PHerc. 0813 search at 22:15. Philip switched it off on 2026-12-10 with `launchctl bootout`, which lasts only until the next login: the job ran again on the night of 2026-12-12. It was switched off for good on 2026-12-13 with `launchctl disable`. Nothing now runs overnight unless started by hand.
- Closing the lid sleeps the Mac even while a script holds a stay-awake request (`caffeinate -i`), unless it is on power with an external display. On 2026-12-11 a closed lid stretched an eight-minute step to four hours and left 45 patches with empty renders. Overnight runs need the lid open and the charger connected.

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
| Hecate | `scrollprize/hecate` (498 MB) | Third opinion; strictest of the models | 0.85 separation score with half-overlapping tiles (section 5.6) |
| dense_native | `Nieuwlaar/ink9um-dense-native` (273 MB, safetensors, checksum verified) | Fourth opinion; part of a winning ensemble | 0.92 separation score (reader-v3 0.92, standard 0.91) |
| Our own retrained models | this Mac | Learning exercise | Did not generalise (section 5.2) |

Third-party model files are checked with a restricted load (`torch.load(…, weights_only=True)`) before use, because the standard loader would otherwise execute whatever the file contains.

**Depth direction.** Our renders stack layers in the opposite order to the organisers'. The models read the known letters only in the "reversed" direction on our renders, so both directions are always run.

### 4.4 Scouting a new scroll

`scripts/scout.sh <scroll>` reads the volume and surface-prediction names from a saved bucket listing, downloads the scroll's normal grids if absent (15 to 19 GB), grows 24 patches at random places, keeps those that pass the texture gate, grows 24 more outward from the keepers, and runs reader-v3 in both directions. `scripts/scout-night.sh <scroll> <hours>` repeats expansion rounds until a time limit and holds the "search running" marker so no other search starts. All 17 eligible scrolls have a surface prediction and normal grids; 15 have no published segments.

### 4.5 Tests applied to a candidate mark

A mark is treated as ink-like only if it passes all of these. Each was added after a specific false alarm.

| Test | What it rules out |
|---|---|
| Several independent models respond at the same place | An artefact of one model |
| One depth direction only | Structure running through the sheet (weave, grains) |
| Response peaks at the traced surface and vanishes about 0.1 mm either side (64-layer depth sweep) | Cracks, dense particles, a misplaced surface |
| Same mark in separately grown patches, compared after aligning them by 3D position | An artefact of one tracing |
| Not parallel to the fibre directions in the bare scan (measured: share of stroke pixels within 15° of the local fibre, against 17% by chance) | Papyrus weave |
| Ink on the same physical face in every patch of a sheet: patches that read in opposite depth directions must face opposite ways (added 2026-12-12) | A response unrelated to the written surface |

Ranking by bright area alone favours weave and blotches; shape and the tests above are needed.

### 4.6 Ranking and inspection

`scripts/search_report.py` ranks confirmed patches by agreement between the two model seeds, counted only inside the fibre map. The **Scroll Patch Viewer** (`/Applications/Scroll Patch Viewer.app`, local only) shows each patch with a depth slider, drag-pan, wheel and click zoom, contrast controls, model and known-ink overlays, a letter-size reference box and exportable marks. It was built keyboard-accessible with labelled controls and visible focus. Training pages show real letters from PHerc. 0139 so the eye learns what ink looks like. As of this revision it still shows the 162 v1 patches, not the v2 set.

### 4.7 Combined picture and orientation (2026-12-12)

`scripts/ensemble.sh` runs reader-v3, the two standard models and dense_native at five depths around the ink layer, with 0.75 tile overlap and mirror averaging, in the one direction that showed ink (about 37 minutes per patch on the Apple GPU). The 20 pictures are contrast-stretched per model and averaged. On PHerc. 0257 this removed the haze between strokes and kept every shape, but did not make strokes thinner: the softness is in the models or the scan, not in noise.

Orientation: on our renders the known-letters control reads in the reversed direction and matches its labels unmirrored. Patches that read in reverse therefore need no flip; patches that read forward face the other way and need flipping left to right.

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

### 5.6 Hecate (2026-12-05 to 12-06)

The checkerboard output was caused by our own setting: tiles placed edge to edge (`--stride 64`) with no overlap. With the script's default half-overlap, Hecate scores 0.85 on our render of known letters and 0.84 on the organisers' render, and 0.53 in the wrong direction. The Mac GPU and our rendering were not at fault. Cost on this Mac: about 15 minutes per 19 mm patch per direction.

### 5.7 PHerc. 0813: negative (2026-12-05 to 12-10)

| Model | Coverage | Finding |
|---|---|---|
| Standard (`ink_9um`) | about 1,030 confirmed patches | Grain only |
| reader-v3 | 581 patches, both directions | Highest high-confidence share 1.5% (known letters: 7.2%); blotches and weave |
| Hecate | 10 strongest patches, both directions | Speckle |

The nightly search on this scroll was switched off on 2026-12-10.

### 5.8 PHerc. 0800 (2026-12-07)

The six published segments show blurred horizontal bands under the organisers' reader-v3 and argus-v3 outputs. Our own reader-v3 run with half-overlapping tiles did not resolve them into strokes. Set aside as probable fibre texture.

### 5.9 PHerc. 0125: candidate, confidential (2026-12-07 to 12-10)

Scouting: 1,435 patches kept over two nights, keeping 40 to 45 of every 48 grown. Of 1,472 reader-v3 pictures after the first night, 95 exceeded 0.5% high-confidence area.

| Feature | Models agreeing | One direction | Thin layer | Repeats across tracings | Status |
|---|---|---|---|---|---|
| Row with ring (12 mm cluster: blob pair, ring about 1.7 mm across, dot, blob) | 4 of 4 | Yes | Yes | 5 of 5, correlation 0.79 to 0.93 | Best candidate |
| Two-row patch | reader-v3 and dense_native | Yes | Not tested | Not tested | Candidate |
| Long stroke | 3; dense_native weaker | Mostly | Yes | Not tested | Uncertain |
| Zigzag strokes | Partial | No | Yes | Not tested | Probably weave: parallel to the fibres |
| Branching figure | Partial | No | Yes | Seen in 2 patches | Probably structural |
| Lattice and banded patches | n/a | n/a | Peak off-surface | n/a | Weave |

Depth profile typical of the row (high-confidence response at nine depths): 0.25, 0.25, 0.25, 0.47, 0.69, 0.66, 0.26, 0.26, 0.26.

Limits of this finding:
- No letter can be named. Mark size (ring 1.7 mm, spacing about 3 mm) is consistent with letters on the known-letters control, which is suggestive only.
- Averaging overlapping tracings and averaging the models did not sharpen the marks. The softness is how these models render ink on a scroll they were not trained on, not noise.
- A 37.8 cm² continuous patch centred on the ring shows the row but no lines of writing around it. Only the central third of that patch stays on one sheet.
- All four models share training data, so they can share a blind spot.

### 5.10 Fine-tuning on the target scroll: withdrawn (2026-12-09)

We considered fine-tuning a reader on its own confident marks from PHerc. 0125. Two findings ended that: the public write-up of the PHerc. 343 submission states that none of its four models was trained on the target scroll, and the dense_native repository reports single-scroll fine-tuning as a negative result (held-out scores falling from 0.84 to 0.80 and from 0.89 to 0.82 as training continued). The same sources describe what did work: an ensemble of dense_native, the two standard models and Hecate, each run at 31 depths and averaged, on a continuous surface spanning whole windings.

### 5.11 PHerc. 0191: set aside (2026-12-10)

First scout: 16 of 48 patches kept; highest high-confidence share 0.13%; faint blotches on a rougher sheet. No further work.

### 5.12 PHerc. 0257: candidate, confidential (2026-12-10 to 12-12)

Scouting: 19 patches from the first scout, then 816 after two nights. Twenty patches exceed 1% high-confidence area; apart from one blotch, none is bright in both depth directions.

Eight patches have passed the four-model check and the depth sweep. Typical figures at the marks: standard models 0.55 to 0.73 against a background of 0.32 to 0.37; dense_native 0.67 to 0.73 against 0.38 to 0.41; Hecate 0.49 to 0.74 against 0.04 to 0.05; depth profile 0.30, rising to 0.77 to 0.80 at the surface, back to 0.30 to 0.34.

| Patch (last 9 digits) | What it shows | Extra tests |
|---|---|---|
| 215935698, reversed | Four rows about 5 mm apart; stroke groups 2 to 2.3 mm tall: an S-shaped hook, a ring-like form, an arch, a Y-shaped stroke and two parallel uprights | Fibre angle 20% within 15° (chance 17%); repeats in six same-sheet patches, correlation 0.65 to 0.78; reappears in the wide patch, 0.75 |
| 095304077, reversed | Curved, connected strokes 4 to 5 mm across; same sheet as the rows | Fibre angle 18%; repeats, 0.73 to 0.77. One horizontal stroke lies on a crack and is discounted |
| 095047034, reversed | Short scattered strokes | Repeats, 0.79 to 0.80 |
| 094915317, forward | Hooks and curved strokes | Depth only |
| 211540273, 042639213, 022550034, reversed | Chain of curved strokes; wavy stroke with dots; T-shaped stroke | Four models and depth |
| 005755047, 231038691, reversed | Dense short strokes; a few hooks | Four models and depth |

Further findings:
- **Same face.** Across six patches on the sheet, those reading forward face the opposite way from those reading in reverse (surface normals agree at −0.96 to −1.00 and +0.99 to +1.00). The ink is on one physical face.
- **Comparison with known letters.** Beside reader-v3 output on PHerc. 0139 w035, the rows patch has the same stroke width and row spacing. Real letters there also appear as thick soft strokes, only some crisp enough to read.
- **Combined picture** (section 4.7): cleaner, not finer. Pairwise agreement between the four models' pictures 0.59 to 0.91 on the rows patch.
- **Candidate figure**: `scout/PHerc0257/ensemble/auto_grown_20261210215935698/candidate-figure.png`, generated by script with scale bar and row marks; 11.8 by 19.1 mm (2.3 cm²).

Limits of this finding:
- No letter can be named. Shape descriptions are Claude's reading of blurred pictures, not a papyrologist's.
- The flat region is small. In a 39.4 cm² patch centred on the rows, only about 20 by 25 mm is woven sheet; the rest is torn and swirled layers with no response.
- Repeats across tracings read the same scan data twice. They rule out a tracing artefact, not a scan artefact.
- All four models share training data.

### 5.13 Two methods that did not help (2026-12-11)

- **Wide patch.** `big-patch-any.sh` grew 39.4 cm² in 17 minutes. It confirmed the rows but showed no lines of writing: the tracer leaves the sheet where the papyrus is disturbed. Same outcome as on PHerc. 0125.
- **Stitched map.** Forty-six small patches were placed in the wide patch's frame by 3D position. The map shows response filling the flat region and little outside it, but strokes are smeared to about twice their width: the placement is good to roughly 0.5 mm, too coarse to align letter strokes. Single patches remain the sharpest pictures.

### 5.14 First look at every remaining scroll (2026-12-13 to 12-14)

Each scroll had one scout: 24 random patches, then 24 grown outward from those that passed the fibre gate, read by reader-v3 in both directions. The eleven scrolls in the second group ran in one night (under seven hours). A first scout is a small sample: it shows where not to spend the next night, and does not rule a scroll out the way 1,150 patches did for PHerc. 0813.

| Scroll | Scan | Patches kept | Reader output, top patches by eye | Verdict |
|---|---|---|---|---|
| 0175A | 8.64 µm | 32 | Haze and large blotches following cracks; two patches bright in both directions | Set aside |
| 0175B | | 8 | Hazy bands, blobs | Set aside |
| 0268 | | 0 | None. The set-aside renders show a starburst: the tracer cuts across layers | Not traceable with our method |
| 0358 | | 30 | Broad haze, a few blobs | Set aside |
| 0483A | | 23 | Diagonal bands; one patch with small separate marks | Weak candidate (below) |
| 0483B | | 25 | Two-sided haze; one patch with bright blobs | Set aside (below) |
| 0490A | | 3 | Almost no response | Set aside |
| 0490B | | 10 | Almost no response | Set aside |
| 0826 | | 21 | Haze, blobs | Set aside |
| 1203 | | 18 | Regular grid, one-sided | Weave; set aside. Its 2.4 µm scan is untried |
| 1218 | | 19 | Faint grid, blobs | Set aside |
| 1545 | | 12 | Haze | Set aside |

Two patches were taken through the four-model check and the depth sweep:
- **PHerc. 0483A, patch 222851179, forward.** reader-v3, dense_native (0.66 at the marks against 0.35) and Hecate (0.59 against 0.04) agree; standard seed 42 agrees (0.60 against 0.31), seed 43 weakly (0.53 against 0.33). One direction only. The depth profile rises sharply at the surface (0.27 to 0.78) but fades slowly on the deep side (0.72, 0.58, 0.45, 0.38), so the layer is not as thin as on PHerc. 0257. By eye a cross-shaped mark shows in reader-v3 only; the other models give scattered specks. Weak candidate, comparable to PHerc. 0125.
- **PHerc. 0483B, patch 230315770, forward.** Fails. Hecate barely responds (0.17), seed 42 does not separate marks from background (0.45 against 0.36), the reverse direction is also raised (0.45), and the bright blobs persist through every depth window, which points to dense particles in the sheet.

---

## 6. Open questions

1. **Is the PHerc. 0257 candidate readable by an expert?** We can show rows of letter-sized strokes; we cannot name letters. Whether and when to seek the organisers' view is Philip's decision.
2. **Can the strokes be made finer?** Combining models and depths cleans the background only. Untried: Hecate inside the combined picture, more depths, and a better-fitted surface.
3. **Does another eligible scroll have a larger flat area or clearer writing?** Answered for a first look (section 5.14): no. A deeper look at PHerc. 0483A remains possible.
4. **Can we build whole-winding surfaces on a Mac?** Two 150-generation patches left the sheet outside a central region about 20 mm across.
5. **Why is our render weaker than the organisers' for the standard model** (79% against 97%) when Hecate scores the same on both?
6. **PHerc. 1203 has a 2.4 µm scan.** Not tried; our Hecate weights are the 9.6 µm version.
7. **Held-out validation and false-positive controls** for a submission are not started. The swirled regions around the flat sheet give no response, which is a start, not a control.

---

## 7. Standing rules

**Evidence**
- Open and look at outputs before reporting on their quality. State what was tested and what was not.
- Every claim about ink needs a control: known letters through the same pipeline, both directions, held-out data.
- Before comparing two patches, align them by their 3D positions and check both depth directions. Separately grown patches can face opposite ways.
- Check a stroke's angle against the fibre directions in the bare scan before calling it letter-like.
- Read the project log before calling something new ground.
- Read what winners published before designing a new method.

**Operations**
- Every command is labelled with its load and duration, and comes with a way to pause or stop.
- Pause: `bash ~/Projects/vesuvius-mac/scripts/pause.sh`; resume: `resume.sh`. Skip a night: `touch ~/Projects/vesuvius-mac/search/SUSPEND`.
- Night rule (agreed 2026-12-04): overnight, intervene only to stop something broken. Efficiency ideas are tested small, by day, and checked by eye first. Never edit `search-expand.sh` while it runs.
- Downloads are stated with name, source and size and run by Philip. No secrets in chat.
- Claude reads GitHub notification emails directly in Outlook and does not ask for them to be pasted.

**Community and confidentiality**
- Discoveries stay private until announced: private repository, nothing in Discord, viewer local only.
- Discord forbids AI-written posts (except the `robots` channel). Pull requests need human-written commentary. Claude does not post, comment or push for Philip.

---

## 8. Command reference

| Purpose | Command |
|---|---|
| PHerc. 0813 search (was automatic at 22:15; off since 2026-12-10) | `bash ~/Projects/vesuvius-mac/scripts/search-expand.sh 5000 9.5 12 4` |
| reader-v3 over all confirmed patches | `bash ~/Projects/vesuvius-mac/scripts/reader-all.sh [workers] [hours]` |
| Positive control (w035) | `bash ~/Projects/vesuvius-mac/scripts/control-render-test.sh` |
| Depth sweep on confirmed patches | `bash ~/Projects/vesuvius-mac/scripts/depth-sweep2.sh [workers]` |
| Hecate CPU check | `bash ~/Projects/vesuvius-mac/scripts/hecate-cpu-check.sh` |
| Overnight training | `bash ~/Projects/vesuvius-mac/training/train-overnight.sh [iters] [batch] [name]` |
| Scout a scroll (about 1.5 h) | `bash ~/Projects/vesuvius-mac/scripts/scout.sh <scroll> [random] [expansion] [workers]` |
| Overnight scout of one scroll | `bash ~/Projects/vesuvius-mac/scripts/scout-night.sh <scroll> <hours>` |
| One large continuous patch | `bash ~/Projects/vesuvius-mac/scripts/big-patch.sh <label> <x> <y> <z> [generations]` |
| Cross-check with standard model and Hecate | `bash ~/Projects/vesuvius-mac/scripts/crosscheck-0125.sh` |
| Depth sweep, 64 layers, reader-v3 | `bash ~/Projects/vesuvius-mac/scripts/depth-0125.sh` |
| Cross-check, any scroll | `bash ~/Projects/vesuvius-mac/scripts/crosscheck.sh <scroll> <suffix>:<fwd-or-rev> …` |
| Depth sweep, any scroll | `bash ~/Projects/vesuvius-mac/scripts/depth.sh <scroll> <suffix> …` |
| One large patch, any scroll | `bash ~/Projects/vesuvius-mac/scripts/big-patch-any.sh <scroll> <label> <x> <y> <z> [generations]` |
| Combined picture (needs the depth stack) | `bash ~/Projects/vesuvius-mac/scripts/ensemble.sh <scroll> <suffix>:<fwd-or-rev>:<peak-start> …` |
| Recheck patches set aside by a failed gate | `bash ~/Projects/vesuvius-mac/scripts/recheck-rejected.sh <scroll> <name-prefix>` |
| dense_native download, check and test | `bash ~/Projects/vesuvius-mac/scripts/dense-native-test.sh` |
| List predictions for all eligible scrolls | `bash ~/Projects/vesuvius-mac/scripts/list-predictions.sh` |
| Turn the nightly 0813 job off for good | `launchctl bootout "gui/$(id -u)/com.cognexsys.vesuvius-search"; launchctl disable "gui/$(id -u)/com.cognexsys.vesuvius-search"` |
| Scout several scrolls in turn | `for s in <scroll> <scroll> …; do [ -e ~/Projects/vesuvius-mac/search/SUSPEND ] && break; bash ~/Projects/vesuvius-mac/scripts/scout.sh $s 24 24 12; done` |
| Install nightly job | `bash ~/Projects/vesuvius-mac/scripts/install-nightly.sh` |
| Install viewer app | `bash ~/Projects/vesuvius-mac/scripts/install-viewer-app.sh` |

Data layout for scouting: `~/Projects/vesuvius-data/scout/<scroll>/{segments,volumes,ink-reader3,rejected-segments,depth,crosscheck,dense-native,big}`; control files in `~/Projects/vesuvius-mac/search/scout/<scroll>/`. Local viewer for PHerc. 0125: `open ~/Projects/vesuvius-data/viewer-0125/go/<last nine digits>.html`.

Data layout for the PHerc. 0813 search: `~/Projects/vesuvius-data/search/PHerc0813/v2/{segments,volumes,ink,ink-reader3,logs,rejected-segments}`; control files in `~/Projects/vesuvius-mac/search/v2/` (`texture.csv`, `quality.csv`, `report.csv`, `maps/`).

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

**2026-12-05 to 12-06. Hecate, and a self-inflicted checkerboard.** Hecate's output was a grid of bright and dark squares. The Mac GPU was suspected and cleared by an identical CPU run. Scoring the picture against known letters showed the model was finding the ink; the squares came from a speed shortcut that removed the overlap between tiles. *Learned: measure before theorising, and distrust your own shortcuts first.*

**2026-12-06 to 12-07. Three blank readings.** reader-v3 over all 581 patches, then Hecate on the best ten: nothing on PHerc. 0813. *Learned: a clean negative is a result. Stop digging where three instruments agree there is nothing.*

**2026-12-07. Breadth instead of depth.** Philip asked whether we could look on sheet nobody has segmented. On PHerc. 0813 we already were; the better question was which scroll. A listing showed all 17 eligible scrolls could be scouted the same way. The first scout, of PHerc. 0125, took an hour and showed a row of separate marks with a ring among them.

**2026-12-07 to 12-08. Trying to break the candidate.** Two more models lit the same marks. A depth sweep showed the response switching on at the surface and off 0.1 mm either side. The same row appeared in four separately grown patches. Philip marked spots in the viewer, and checking his marks against the bare scan exposed that one "stroke" patch ran parallel to the fibres. *Learned: the tests that matter are the ones that could have failed.*

**2026-12-09. A plan withdrawn.** We were about to fine-tune a model on this scroll. Reading a winner's public write-up first showed they had not, and that someone had tested the idea and published its failure. *Learned: read what the people ahead of you wrote down.*

**2026-12-09 to 12-10. Two corrections.** A large continuous patch was grown at the ring. The evening report said the row was missing from it. It was not: the two patches faced opposite ways and had been compared by eye without alignment. Mapped properly, they matched at 0.87. *Learned: align before comparing; check both directions; a wrong negative is as costly as a wrong positive.* The wide view did show something true and less welcome: the row is a short isolated cluster, not a line in a column of text.

**2026-12-10. Scouting on.** The nightly PHerc. 0813 job was switched off. PHerc. 0191 gave faint blotches and was set aside within the hour. PHerc. 0257 gave short curved strokes that four models agreed on, in a thin layer, on one side, across the fibres, and again in separately grown patches.

**2026-12-11. Rows.** A night of scouting took PHerc. 0257 from 19 patches to 637. One showed four groups of strokes stacked about 5 mm apart, and it survived every test we had. A wide patch grown at the rows confirmed them and showed nothing more: only a region about 20 mm across is flat sheet. A stitched map of 46 patches came out blurrier than any single patch. *Learned: wider and more are not sharper; our placement between patches is good to half a millimetre, and a letter stroke is not much wider.*

**2026-12-11, afternoon. A closed lid.** A scout started at midday stalled for eight hours. The log looked like a network failure; Philip said the lid had been shut. *Learned: ask what happened to the machine before diagnosing the software.*

**2026-12-12. What real letters look like to this pipeline.** Twenty pictures per patch, four models at five depths, made the background cleaner and the strokes no thinner. Set beside the same model's output on known letters, our rows have the same stroke width and spacing; real letters there are soft too. Patches reading in opposite directions turned out to face opposite ways, so the ink is on one face of the sheet. A candidate figure with a scale bar shows about five nameable shapes in 2.3 cm². *Learned: compare with the control before judging a picture as too blurred to be writing; and count honestly against the target.*

**2026-12-12, night. The job that came back.** The PHerc. 0813 search, switched off two days earlier, ran again at 22:15 and spent a night on a scroll already ruled out. The command used to stop it lasts only until the next login, and the 22:00 check-in ran fifteen minutes too early to see it start. *Learned: "off" has to survive a restart; and a check that runs before the thing it checks proves nothing.*

**2026-12-13 to 12-14. The whole field in a night.** One scout of PHerc. 0175A by day, then the eleven remaining scrolls overnight in under seven hours. None showed strokes like PHerc. 0257; one scroll could not be traced at all; one patch on PHerc. 0483A partly passed the tests and one on 0483B failed them. *Learned: breadth is cheap once the method is a script. The answer was the scroll we already had, and now we know that instead of hoping it.*

---

## 10. Planned article series (backlog)

Philip intends to write a LinkedIn series about this work, focused on the Vesuvius Challenge (stated 2026-12-05); the earlier mathematics work is background at most. **Decision: no separate log for now.** Section 9 is kept in dated, lesson-per-entry form so it can serve as the outline, and one record is easier to keep accurate than two. A separate drafting file becomes worthwhile when writing starts.

Constraints on anything published:
- Nothing about an unannounced discovery, including which scroll, patches or regions look promising. As of revision 1.3 that covers everything in sections 5.9, 5.12, 5.13 and 5.14: no scroll's standing (PHerc. 0125, 0257, 0483A or any set aside) may be given in any article until the organisers have announced a result or the candidate has been abandoned.
- Articles are Philip's own writing; the Vesuvius community's rules on AI-written posts apply in its spaces.
- Credit upstream tools and the community models used.

Candidate themes: a command-line newcomer building scientific software on a Mac; the invalid first search and what "look at the data" means; training loss versus held-out truth; building an accessible viewer; working with an AI assistant, including its mistakes and the rules that followed; why a clean negative result is worth having; how to test a finding you want to be true.

---

## 11. Related records

- Repository `PJCogs/vesuvius-mac`: `LOG.md`, `scripts/`, `training/`, `search/`, `viewer/`. Scripts are committed through `3dae53d` (2026-12-12); the record through this revision.
- Project docs: `vesuvius-challenge-survey.md`, `vesuvius-mac-setup-notes.md`, `vesuvius-mac-status-2026-11-27.md` (historical); `erdos-64-*.md`.
- Upstream: ScrollPrize/villa pull request #2813; issue #2728.
- External sources read 2026-12-04: scrollprize.org prize and winners pages; `ArcheyChen/vesuvius-eligible-scouting`; `Nieuwlaar/pherc343-first-letters`; `LimeGS/ink-sdk`.
