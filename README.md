# vesuvius-mac

Running the Vesuvius Challenge tools on an Apple Silicon laptop: build fixes for macOS, an unattended
"scout" that searches a scroll for ink overnight, and a set of false-positive checks, with a dated record
of what worked and what did not.

Everything here was run on one MacBook Pro (M5, 128 GB) against [ScrollPrize/villa](https://github.com/ScrollPrize/villa),
by a command-line newcomer working with an AI assistant. See `AI_DISCLOSURE.md` for how AI was used.

## What is here

| Part | Where | What it gives you |
|---|---|---|
| macOS build and run fixes | `LOG.md`, `errors/`, `screenshots/`, `scripts/mac-uv-sync.sh`, `notes/pr-tutorial-macos-draft.md` | Four build and launch failures of villa and volume-cartographer on macOS, each with the full error text and the fix; before/after screenshots cover the build and the VC3D launch crash |
| Laptop scout | `scripts/scout-night.sh`, `scripts/scout-near.sh`, `scripts/texture_gate.py`, `scripts/pause.sh`, `scripts/resume.sh` | Grows tifxyz patches from seeds with `vc_grow_seg_from_seed`, renders them, rejects patches that are not papyrus sheet, and reads the rest with reader-v3 in both layer directions. Runs for a set number of hours, can be paused, and can be aimed at the neighbourhood of chosen patches |
| False-positive checks | `scripts/crosscheck.sh`, `scripts/depth.sh`, `scripts/ensemble.sh`, `scripts/gap_check.py`, `scripts/confirm_tested.py` | Agreement of five models, one-direction and thin-layer tests, repeat across independent tracings, and a close-range check for gaps in the sheet under a stroke, with written pass thresholds |
| Local viewer | `viewer/`, `scripts/build_viewer.py`, `scripts/build_viewer_scout.py` | A keyboard-accessible, offline page for stepping through layers and overlays of each patch |
| Project record | `docs/PROJECT-RECORD.md` (also `.docx`, `.pdf`) | Dated, revisioned account of the whole effort, including withdrawn claims and negative results |
| Lessons | `lessons/`, `training/` | Three small training exercises showing why a falling loss proves nothing without held-out data |

## Results in one paragraph

Between November and December 2026 the scout traced about 3,800 patches of PHerc. 0257 and 1,400 of PHerc. 0125
on this laptop, and 50 patches were taken through every check. The checks found responses that were consistent,
one-sided and repeatable, and no legible letters. Writing was later read in both scrolls by other teams using
a different ink model and much larger continuous surfaces. The record sets out what we tested, what we got
wrong, and why a response can pass every check here and still not be readable.

## Negative results worth knowing

- Raising tile overlap from 0.75 to 0.875 changed reader-v3 output by about 0.4% at nearly five times the cost.
- A composite of each pixel's best depth increased bright area in the no-ink direction as much as in the ink direction.
- Written multi-model thresholds can be passed by sheet texture alone; layout (several evenly spaced lines) separated known ink from our candidates where sharpness did not.
- Comparing pictures stored at different sizes produced a false "six times sharper" result; compare at equal pixel size.

## Requirements

macOS on Apple Silicon, Homebrew, `uv`, and a build of villa's volume-cartographer (`build-macos`). Paths in the
scripts assume `~/Projects/villa` and `~/Projects/vesuvius-data`.

## License

Code: MIT (see `LICENSE`). Scroll data and model checkpoints belong to their sources and keep their own terms.
