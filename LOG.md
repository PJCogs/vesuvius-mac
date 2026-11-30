# Log

## 2026-11-27 — first setup attempt (drafted by Claude)

Machine: MacBook Pro M5, macOS 27, Homebrew present, `uv` present.
Repository: ScrollPrize/villa cloned to `~/Projects/villa`.

**Step:** the ink-detection tutorial's setup command, `uv sync --extra models`, in `villa/vesuvius`.

**Result:** failed while building `vc-reader` (a C++ package in the same repository). CMake stopped at `find_package(nlohmann_json)`: the JSON library is not installed. Full text in `errors/001-vc-reader-nlohmann-json.txt`.

**Cause:** `uv` installs Python packages only. The `models` extra builds two C++ packages from source (`vc-reader` and `volume-cartographer`), which need system libraries from Homebrew. `volume-cartographer/README.md` says so, and `volume-cartographer/scripts/build_macos.sh` holds the list of Homebrew packages. The tutorial page does not mention any of this for macOS.

**Assessment:** not a defect in the code. It is a gap in the tutorial for Mac users. Worth recording for the walkthrough; not a pull request on its own.

**Next:** install the Homebrew packages, rerun, and screenshot the result.

## 2026-11-27 — second attempt, after installing Homebrew packages (drafted by Claude)

**Step:** `brew install` of the package list in `volume-cartographer/scripts/build_macos.sh` (30 packages, all installed), then `uv sync --extra models` again.

**Result:** `vc-reader` now builds. `volume-cartographer` fails at configure: `Could NOT find OpenMP_C`. Full text in `errors/002-volume-cartographer-openmp.txt`. This matches the title of upstream issue #2728.

**Cause (read from `volume-cartographer/CMakeLists.txt`, lines 584–597):** the build uses a built-in no-op OpenMP substitute when the compiler identifies as `Clang`, and otherwise requires a real OpenMP installation. Apple's compiler identifies as `AppleClang`, not `Clang`, so it takes the second path, and Apple's compiler ships no OpenMP. `uv sync` uses Apple's compiler by default. The project's own Mac build script avoids this by using Homebrew's LLVM compiler, which identifies as `Clang`.

**Assessment:** a real obstacle for anyone following the tutorial on a Mac. Already reported upstream (#2728), so not ours to claim. Possible contributions: confirm the report with our details, and document the working command.

**Next:** rerun with Homebrew's LLVM compiler selected for that one command.

## 2026-11-27 — third attempt, Homebrew compiler selected (drafted by Claude)

**Step:** the same setup command with `CC`/`CXX` pointing at Homebrew's LLVM clang 23.1.6.

**Result:** the OpenMP error is gone and 194 of 355 build steps complete. The build then fails linking `libvc_reader_native.dylib` with dozens of "Undefined symbols". Condensed text in `errors/003-volume-cartographer-link.txt`. (No screenshot was taken of error 002; it can be reproduced at any time by running the plain tutorial command.)

**Cause:** the compiler builds with `-flto=thin`, which writes LLVM 23 bitcode into the object files. The static libraries were then indexed by Apple's `ranlib`, which cannot read that bitcode (the repeated warning "could not get target triple from bitcode file"). The libraries end up with no usable symbol table, so the linker cannot find anything defined in them. The project's own Mac preset (`volume-cartographer/CMakePresets.json`, `macos-homebrew-llvm`) sets `CMAKE_AR` and `CMAKE_RANLIB` to LLVM's tools for this reason; `uv sync` does not use that preset.

**Assessment:** on a Mac, the tutorial's `uv sync --extra models` needs three things the tutorial does not mention: the Homebrew packages, Homebrew's compiler, and LLVM's archive tools. All three are already known to the project's VC3D Mac build but are not applied to the Python build.

**Next:** `scripts/mac-uv-sync.sh` in this repository applies those settings and runs the setup.

## 2026-11-27 — fourth attempt: setup completes (drafted by Claude)

**Step:** `bash scripts/mac-uv-sync.sh` (Homebrew compiler, LLVM `ar`/`ranlib`, Homebrew sqlite and openssl on the search path).

**Result:** success. `volume-cartographer` built in 2 min 45 s; 113 packages installed, including `torch 2.12.1`, `vc-reader`, `vc-object-store`, `volume-cartographer 3.0.3` and `vesuvius 0.2.4`.

**Summary so far:** on macOS 27 / Apple Silicon, the tutorial's one-line setup needed (1) about 30 Homebrew packages, (2) Homebrew's LLVM compiler instead of Apple's, and (3) LLVM's archive tools. Time from first attempt to working environment: about one hour.

**Next:** confirm PyTorch can use the Mac's GPU (MPS), then download a pretrained model and a scroll segment.

## 2026-11-27 — first ink prediction on the Mac (drafted by Claude)

**Checks:** `torch 2.12.1`, `cuda: False`, `mps: True`; `import vesuvius, vc_reader` works; 2.6 TB free.

**Data** (kept outside git in `~/Projects/vesuvius-data`):
- Pretrained model `scrollprize/ink_9um`, `hybrid_3d2d-seed42/step-075000.pth` (138 MB, Hugging Face).
- Segment w035 of PHerc. 0139, published surface volume `9.362um-1.2m-113keV-volume-20250728140407.zarr` (969 MB, open-data S3 bucket). Shape: 28 slices of 5820 x 5240.

**Step:** the tutorial's flat inference command with `--device mps --batch-size 4 --roi 2000 3000 2000 3000`.

**Result:** success on the first try, no errors. 289 patches, 1000 x 1000 output, 1 min 9 s wall time in total including model load and compilation. One warning from PyTorch ("Not enough SMs to use max_autotune_gemm mode"), harmless. Output saved as `results/w035_roi_mps.tif`; screenshot `screenshots/005-first-ink-roi.png` shows clear letter-shaped strokes.

**Assessment:** inference with the pretrained 9 um model works on Apple Silicon as written once the environment is built. No defect found at this step.

**Next:** run the whole segment on MPS and time it; compare against the tutorial's published result for w035.

## 2026-11-27 — whole segment on the Mac's GPU (drafted by Claude)

**Step:** the same inference command without `--roi` (whole of w035, `--device mps --batch-size 4`).

**Result:** success. 6,458 patches, output 5820 x 5240, **1 min 38 s wall time in total** (model load at 19:46:20, finished about 19:47:58). Screenshot `screenshots/006-full-segment-mps.png`.

**What the image shows:** a few bold, clean letters and, across the rest of the sheet, rows of fainter blobs that follow the lines of writing. w035 is one of the segments this model was trained on, so the bold letters are most likely the strokes it was given as labels. This run shows the pipeline works on a Mac; it is not a new reading.

**Note:** Claude's estimate before the run was 10 to 30 minutes. The actual time was under 2 minutes. The tutorial's "about an hour on one GPU" refers to a much larger segment and a different model.

**Next:** time the same run on CPU only for comparison; then write the walkthrough.

## 2026-11-27 — CPU comparison and upstream issue #2728 (drafted by Claude)

**CPU run:** same whole-segment command with `--device cpu`: 6,458 patches in **7 min 4 s** wall time (903 s of CPU time across cores). The Mac's GPU (MPS) took 1 min 38 s, so about 4.3 times faster.

| Device | Wall time, whole w035 segment (5820 x 5240, 6,458 patches) |
|---|---|
| MPS (M5 GPU) | 1 min 38 s |
| CPU only | 7 min 4 s |

**Issue #2728** (read by Philip in the browser; opened 2026-11-25 by contributor campbelltron1, status Backlog, no pull request linked):
- Reports the same OpenMP configure error with Apple's clang and gives the same cause (`CMakeLists.txt:584` tests for compiler ID `Clang`; Apple's reports `AppleClang`).
- Reports that setting only `CC`/`CXX` then fails at `ranlib`, and gives a working command using LLVM's `ar`/`ranlib`/`nm`/`install_name_tool` through `CMAKE_ARGS`. Our `scripts/mac-uv-sync.sh` is equivalent (ours lacks `CMAKE_INSTALL_NAME_TOOL`, and adds the sqlite and openssl search paths).
- Tested on M4 Pro, macOS 15, CMake 4.4.5, clang 23.1.6; built in 16 min with 2 jobs.
- Reports a further problem we have not tested: importing `vc.volume` and `torch` in the same process aborts with `OMP: Error #15` because two copies of the OpenMP runtime get loaded. Workaround given: `DYLD_LIBRARY_PATH=/opt/homebrew/opt/libomp/lib`.
- The author offers to open a pull request for the documentation change.

**Assessment:** our three setup findings were already reported, two days before we started, by someone who has offered to fix them. They are not ours to claim. What we add: independent confirmation on different hardware and OS (M5, macOS 27, CMake 4.5.1, via `uv sync --extra models`, 2 min 45 s build), the Homebrew package prerequisite, and the first recorded ink-detection timings on Apple Silicon.

## 2026-11-27 — First Letters: what is published for the eligible scrolls (drafted by Claude)

Listings saved in `notes/eligible-scrolls-s3.txt` and `notes/pherc0800-segments-s3.txt`.

- 17 scrolls are eligible (list from the site source at villa commit a7d4f8849). All have a scan, photos and machine predictions on the open-data server.
- Only PHerc. 0800 has finished segments: six "auto_grown" segments from October 2025, each with a mesh (`.tifxyz`), a rendered surface volume at 8.64 um, and an `ink-detection/` folder.
- PHerc. 1203 has at least 22 raw auto-grown segment folders under `segments/raw/` (contents not yet examined) and is the only eligible scroll with a second, 2.4 um scan.
- **The organizers have already run three ink models on all six PHerc. 0800 segments** and published the outputs on 2026-11-18: `ink9um-hybrid3d2d-s43-20k`, `reader-v3`, and `argus-v3`. So running the public 9 um model on these segments ourselves would repeat their work.

## 2026-11-27 — PHerc. 0800: organizers' predictions and a checkpoint sweep (drafted by Claude)

**Organizers' predictions** (18 TIFFs, copied to `vesuvius-data/pherc0800/team-ink`; side-by-side sheets in `vesuvius-data/pherc0800/sheets`). Each segment is a diamond-shaped patch about 2 cm across (roughly 2000 to 2600 px at 8.64 um; the sixth is 980 px). Claude viewed two of the six sheets: the public 9 um model gives scattered dots; `reader-v3` and `argus-v3` give broad smears, in one segment forming three or four horizontal bands. No letter shapes.

**Sweep** (`scripts/run-0800-sweep.sh`): six public `ink_9um` checkpoints (seeds 42 and 43 at steps 20k, 50k, 75k), both depth directions, all six segments. 36 runs, 50 to 68 s each on MPS, no failures; about 37 minutes in total. Surface volumes are 30 to 162 MB each. Outputs in `vesuvius-data/pherc0800/sweep`, sheets in `vesuvius-data/pherc0800/sweep-sheets` (rescaled for display with (p - 0.25) / 0.5).

**Result (Claude viewed two of six sheets): negative.** Speckle only. The bright spots move between checkpoints and between directions, which is what noise does; real ink should stay put. One exception: in segment 20251028222030 a bright cluster in the bottom corner appears with all six checkpoints in the forward direction, and matches the bright corner in the organizers' `reader-v3`/`argus-v3` outputs. It is at the edge of the patch and has no letter shape; it may be damage or dense material.

**Conclusion:** the public 9 um model does not reveal writing on the published PHerc. 0800 segments under any checkpoint or direction tried. Progress on this scroll needs new segments or a different model.

## 2026-11-27 — VC3D: release build crashes on macOS 27, source build works (drafted by Claude)

**Release build.** `VC3D-f7756c7-2026-11-03-macos-arm64.dmg` from the `stable` release (checksum verified) crashes at launch every time: "VC3D quit unexpectedly" / `zsh: trace trap`. The crash report shows a pointer-authentication trap on the main thread in `main -> QGuiApplication::setWindowIcon -> QImage::toCGImage -> CGImageCreate` (setting the window icon, `apps/VC3D/VCAppMain.cpp:324`). Details in `errors/004-vc3d-launch-crash.txt`, screenshot `screenshots/007-vc3d-quit-unexpectedly.png`. The release workflow builds on a macOS 15 runner. Claude searched the issue tracker for seven phrases (setWindowIcon, toCGImage, "macOS 27", "quit unexpectedly", and similar) and found no matching report; the search was not exhaustive.

**Source build.** `scripts/build_macos.sh --jobs 8` at villa commit a7d4f884 (116 commits after the release), with the Homebrew packages installed earlier: built without errors in 325 s, 3.9 GB in `volume-cartographer/build-macos`. Log in `notes/vc3d-build.log`.

**Result.** `build-macos/bin/VC3D` launches and stays open on macOS 27; the Open Data Catalog loads and lists 45 samples. Screenshot `screenshots/008-vc3d-source-build-runs.png`. On start it prints "memory cache budget is 10 gigabytes" and creates a download cache at `~/.VC3D/remote_cache`.

**Not yet known:** whether the fix is the newer source, the newer Homebrew Qt, or building on macOS 27 itself.

## 2026-11-27 (late) — VC3D: first segment on PHerc. 0813 (drafted by Claude; done by Claude through computer use, with Philip's permission to take over the screen)

**App wrapper.** `~/Projects/VC3D.app` (moved by Philip to /Applications): the project's `Info.plist` and `logo.icns` around a launcher script that runs `build-macos/bin/VC3D` and logs to `~/Library/Logs/VC3D-source-build.log`. Launch-tested once.

**Settings changed by Philip:** RAM cache 4 GB, surface geometry cache 4 GB, remote Zarr cache maximum 50 GiB, download parallelism 8.

**PHerc. 0813** (eligible for First Letters; no submissions listed on 2026-11-26; scan `20250821151723`, 9.362 um; no published segments).
- Opened from the Open Data Catalog in about 25 s.
- **Mac difference from the tutorial:** the tutorial says `ctrl+right click` for the volume actions menu. On this Mac, Control + right-click only placed a marker; **Command + right-click** opened the menu.
- Create Segment (GrowPatch) at scan position (5842, 4685, 8496), volume set to the surface prediction (`...surface-m7-L0-th0.2.zarr`), iterations changed from the default 200 to 35 as the tutorial says. `vc_grow_seg_from_seed` finished in under 2 minutes: 4,620 points, **1.58 cm2**.
- Segment `auto_grown_20261127222522291`, surface uuid `bde25956-c754-46d6-b524-8c9b9e928028`. The flattened view shows clear horizontal and vertical papyrus fibers, the tutorial's sign of a segment that follows one sheet. Screenshot `screenshots/010-pherc0813-first-segment.jpg`.
- Render segment (defaults: scale 1, 31 slices): `vc_render_tifxyz` finished in about 15 s, 1440 x 1440. Output under `~/Library/Application Support/Vesuvius Challenge/VC3D/exports/bde25956-c754-46d6-b524-8c9b9e928028/`.
- VC3D's Ink Detection panel only displays existing detections; it does not run a model. Inference has to be run from Terminal: `scripts/run-ink-on-export.sh`.
- Resource use at the end: RAM 352 MB of the 4 GB cap, 332 MB downloaded.

**Not done:** ink detection on the new segment (needs a Terminal command, which Claude cannot type).

## 2026-11-28 — PHerc. 0813 seg01: render to Zarr and ink sweep (drafted by Claude)

- VC3D's "Render segment" with default settings writes TIFF slices (`layers/00.tif` ...), not the Zarr the ink tool reads. VC3D stores segments in a project store (`~/Library/Application Support/Vesuvius Challenge/VC3D/projects/open_data/PHerc0813.vcobj`), not as tifxyz folders.
- `scripts/render-and-ink.sh <surface-uuid> <label>` renders from the store with the source-built `vc_render_tifxyz --store ... --surface <uuid> --zarr-output ...` (28 slices, scale 1): 1440 x 1440, 65 MB, about 1 s once chunks are cached. It worked with VC3D's store on the first try.
- Ink sweep: six `ink_9um` checkpoints, both directions, 54 to 77 s each on MPS.
- **Result (Claude viewed the 12-panel sheet and the six-checkpoint forward average): no legible letters.** The model responds more strongly here than on PHerc. 0800: large bright blobs across the patch, loosely arranged in a grid that resembles the papyrus weave. The blobs change shape between checkpoints; a few persist in the average (for example a short diagonal stroke low in the centre), but none has a letter form. Sheets in `results/pherc0813-seg01/`.
- One patch of 1.58 cm2, chosen by eye, is not evidence about the scroll either way.

## 2026-11-28 — Systematic search on PHerc. 0813: built and first batch (drafted by Claude)

**Machine:** 18 cores (6 performance, 12 efficiency), 128 GB memory.

**How it works** (`scripts/search-run.sh`, `scripts/search_report.py`):
- `vc_grow_seg_from_seed` in its random-seed mode picks a spot on the surface-prediction volume (`...surface-m7-L0-th0.2.zarr`) that no earlier patch covers and grows a tifxyz patch there (50 generations, one thread each, several in parallel). Parameters match what VC3D passes for GrowPatch, including the project's normal-grid path.
- `vc_render_tifxyz` renders each patch to a 28-slice Zarr.
- Two `ink_9um` checkpoints (seed 42 step 75k, seed 43 step 50k) run in both depth directions.
- The report scores each patch by how well the two checkpoints agree (correlation away from the border), discounted where more than 20% of the patch is bright. Output: `search/report.csv`, `search/top-sheet.jpg`. Rendered volumes are kept only for the best 40 patches; any can be re-rendered from its segment.
- Suspend: a file `search/SUSPEND` stops the run before the next batch.

**First batch (4 patches, 12 min 37 s):** all four grew (3.30 to 3.95 cm2, 2040 x 2040 px), rendered (121 to 137 MB each) and were scored. Growing took 2 min 42 s in parallel; rendering about 1 min; ink detection 9 min for 8 runs, two at a time, of which roughly 40 s per direction was model compilation. The script now passes `--no-compile`.

**What the sheet shows (Claude viewed it): no letters.** The model lights up 12% to 49% of each patch. Where the two checkpoints agree, they agree on long straight or diagonal lines that look like creases, folds and cracks, and on general texture. Baseline agreement on the seven earlier patches judged empty: 0.24 to 0.43; these four: 0.35 to 0.58 before the brightness discount.

**Assessment:** the public model responds to the structure of this scroll rather than to anything letter-shaped. A larger search may find a region that behaves differently, or may confirm that this model does not transfer to PHerc. 0813. Either result is worth having; the second would point to training a scroll-specific model as the next step.

**Positive control:** `scripts/search-calibrate.sh` scores w035 (known letters) the same way, for comparison.

## 2026-11-28 — Lesson 1: what the labels are (drafted by Claude)

- Positive control for the search score: w035 scores 0.645 agreement (forward) with 8% of the area bright; reverse 0.39. The best search patch scored 0.519 with 12% bright. The score does not separate known writing from creases well enough to be used without looking.
- Downloaded w035's published labels (`ink_9um` dataset, `native9-scrollprizeorg-21slices/w035`, 10 MB each). Arrays are 28 x 5820 x 5240.
- **Ink labels cover 1.30% of the segment; the supervision mask covers 3.51%; inside the mask, 31% is ink.**
- `lessons/lesson1-w035.jpg` (scan slice | labels in red, supervision mask in green | Friday's prediction): the bold letters in the published model's prediction are exactly the labelled strokes. Outside the labelled regions the model shows rows of blobs, not legible letters. The ink is not visible by eye in the raw slice.
- The Mac's `vesuvius` environment has no `zarr` Python module (the project reads Zarr through `vc_reader`), so the overlay was drawn from Claude's side.

## 2026-11-30 — Pull request #2813 and lesson 2 (drafted by Claude)

**Pull request.** Philip opened https://github.com/ScrollPrize/villa/pull/2813, "Ink tutorial: add a macOS (Apple Silicon) note": one file, 24 added lines after the tutorial's GPU check, description in the repository's template with two screenshots. campbelltron1 had replied on #2728 confirming the nlohmann_json prerequisite and that `--device auto` selects MPS, and asked Philip to open the tutorial PR himself. State at 12:15: open; reviewers pmh47 and skyward7187 requested as code owners; Vercel preview needs team authorization; one workflow awaiting maintainer approval; required CI pending. (Philip's first save of the file had reworded the whole tutorial; that version is kept in `notes/07_tutorial5-full-rewrite-backup.md` and only the note was submitted.)

**Lesson 2: a first training run** (`lessons/lesson2-train-small.sh`): the published hybrid recipe cut down to w035 only, batch 16, 600 iterations, `mixed_precision: no`, on MPS. 1,247 training patches. **371 s** including a full-segment prediction; 1.6 to 2.6 iterations per second. Checkpoints at 200, 400 and 600 (277 MB each).
- Loss fell from about 0.69 to about 0.61 in the first 100 iterations and then stayed flat (`lessons/lesson2-loss.png`).
- The model's output is nearly the same everywhere: raw value 0.417 on labelled ink, 0.414 on labelled blank papyrus, standard deviation 0.02. It learned the average answer (about 31% of the supervised area is ink, which with the recipe's label smoothing gives a target average near 0.40) and nothing about where ink is. The published model gives 0.763 on labelled ink and 0.235 on labelled blank papyrus.
- Comparison image: `lessons/lesson2-compare.jpg`.

## 2026-11-30 (afternoon) — PR review and the 6,000-iteration run (drafted by Claude)

**PR #2813.** `villa-review[bot]` reviewed it, pushed one commit to the branch (`dcfad2d`: note moved before the first `uv sync`, three native packages instead of two, a download command for the published w035 volume, batch size 4 stated, training caveat tightened), recommended merging and assigned erdpx. Philip replied confirming the edits match what he ran. At 3:30 pm: open, no human maintainer activity yet.

**6,000 iterations on w035** (`lesson2-train-small.sh 6000 16`): 58 min at 1.5 to 2.5 it/s. Average loss per 500 iterations: 0.627, 0.612, 0.606, 0.597, 0.583, 0.562, 0.540, 0.525, 0.516, 0.510, 0.505, 0.502. The loss stayed near the "guess the average" level for about 2,000 iterations and then started falling.

| Model | Output on labelled ink | On labelled blank | Finds (threshold 0.5) | Of its marks, ink |
|---|---|---|---|---|
| 600 iterations | 0.417 | 0.414 | 0% | n/a |
| 6,000 iterations | 0.473 | 0.328 | 41% | 67% |
| Published, 75,000 | 0.763 | 0.235 | 97% | 98% |

By eye (`lessons/lesson2-600-vs-6000.jpg`) the 6,000-iteration prediction is a field of blobs with no recognisable letters, even though its numbers have moved towards the labels.

**Lesson 3 prepared:** `w035h` (regions 3 and 5 of the seven labelled regions removed from the supervision mask, 29% of the labelled area), `lessons/lesson3-train-holdout.sh`, `lessons/lesson_eval.py`.

## 2026-11-30 (evening) — Lesson 3: a held-out test (drafted by Claude)

Two models, same recipe, 6,000 iterations each (about 59 min each on MPS). Model A trained on all seven labelled regions of w035 (1,247 patches). Model B trained with regions 3 and 5 hidden (908 patches). Final training loss: A 0.503, B 0.497.

| | Regions B trained on | | Regions hidden from B | |
|---|---|---|---|---|
| | ink vs blank output | finds / precision | ink vs blank output | finds / precision |
| Model A (saw everything) | 0.451 vs 0.327 | 36% / 65% | 0.538 vs 0.329 | 59% / 71% |
| Model B (two regions hidden) | 0.605 vs 0.318 | 76% / 77% | 0.390 vs 0.354 | 27% / 37% |

About 31% of the supervised area is ink, so marking pixels at random would be right about 31% of the time. On the regions it never saw, model B is right 37% of the time: barely above chance. On the same regions, model A, which was shown them, is right 71% of the time. At this stage the model is memorising its labelled letters, not learning what ink looks like. The training loss does not show this: B's loss is slightly lower than A's. Image: `lessons/lesson3-holdout.jpg`.
