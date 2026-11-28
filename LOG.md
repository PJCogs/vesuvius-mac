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
