# Draft for the pull request description (rewrite in your own words)

Title: Ink tutorial: add a macOS (Apple Silicon) note

**In one sentence:** Mac users can follow the ink detection tutorial's setup and run the pretrained models on an Apple Silicon laptop, instead of stopping at the first build error.

**One real example:** Starting with the published 9.362 µm surface volume of PHerc. 0139 segment w035 and the pretrained `scrollprize/ink_9um` checkpoint `hybrid_3d2d-seed42/step-075000.pth`, I ran the tutorial's flat inference command on a MacBook Pro M5 (macOS 27), and it produced a full 5820×5240 ink prediction in 1 min 38 s on the Apple GPU.

**Before:** The tutorial says it is written for Linux and assumes an NVIDIA GPU. On a Mac, `uv sync --extra models` fails three times in a row: first on a missing `nlohmann_json`, then on `Could NOT find OpenMP_C` with Apple clang, then at link time with undefined symbols after `ranlib` warnings. Nothing in the tutorial says what to do. (The second and third are the failures described in #2728.)

**After this PR:** A short note after the setup step lists what a Mac needs (the Homebrew formulae from `build_macos.sh`, Homebrew LLVM and its archive tools for the build, and an MPS check in place of the CUDA check), gives one reference timing, and says what was and was not tested.

**Proof:** (drag in the two screenshots)
- `004-success.png`: `uv sync --extra models` completing on the Mac after the changes described in the note.
- `006-full-segment-mps.png`: the prediction for w035 from the pretrained model on the Mac.
- Timings on the same segment and checkpoint, `--batch-size 4`: 1 min 38 s with `--device mps`, 7 min 4 s with `--device cpu` (6,458 patches).

**Why / where this is useful:** Anyone with an Apple Silicon Mac who wants to try the pretrained ink models, for example on their own segments for the First Letters prizes, without renting a Linux GPU machine. A full segment takes a couple of minutes, so a laptop is enough for inference.

- [x] I personally verified that the example and proof above were produced by this PR on the stated data.

## Details

- Machine: MacBook Pro M5, 18 cores, 128 GB, macOS 27. Homebrew clang 23.1.6, CMake 4.5.1.
- Tested at commit `a7d4f884`.
- What I ran: installed the formula list from `volume-cartographer/scripts/build_macos.sh`; ran `uv sync --extra models` with the environment shown in the note (build took 2 min 45 s); checked `torch.backends.mps.is_available()` (True, torch 2.12.1); ran flat inference on w035 with `--device mps` and with `--device cpu`.
- `--device auto`: I passed `--device mps` explicitly in my runs. @campbelltron1 confirmed in #2728 that `auto` selects MPS.
- Training: I ran 600 iterations of `aligned21_hybrid_3d2d.json` cut down to one segment (w035, batch 16, `"mixed_precision": "no"`) on MPS; it took 371 s and wrote a checkpoint that inference accepted. I have not run the tutorial's own training config or a full-length run.
- Not tested: the native 3D modes.
- The `OMP: Error #15` crash described in #2728 did not appear, since flat ink inference does not import `vc.volume`.
- The compiler and archive-tool settings are the ones #2728 arrived at; this PR documents them for the tutorial's `uv sync` path and adds the library prerequisite.
- AI assistance: I used an AI assistant (Claude) to help diagnose the build errors and draft the note. I ran every command myself on my own machine and have reviewed the text.

Refs #2728
