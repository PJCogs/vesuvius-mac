#!/usr/bin/env bash
# Overnight training, night 1: the published 9 um recipe on FOUR labelled
# segments of PHerc. 0139 (w035, w039, w040, w041), from scratch, on the Mac's
# GPU. A fifth labelled segment (w044) is downloaded but never shown to the
# model, so it can be used tomorrow as an honest test.
#
# Usage: bash train-overnight.sh [iterations] [batch-size] [run-name]
#   TRAIN_SEGS="w035 w039 w041 w044" chooses the training segments (default
#   w035 w039 w040 w041); WORKERS=6 sets the data-loading processes (default 8).
#   defaults: 60000 iterations, batch 16, run name "night1-4seg"
# Stop:   press Ctrl+C in this window. Checkpoints are written every 2,000
#         iterations (about every 20 minutes), so at most that much is lost.
# Resume: run the same command again; it continues from the last checkpoint.
# Load:   heavy. GPU busy the whole time, 8 data-loading processes, several GB
#         of memory. Keeps the Mac awake while it runs (plug in the charger).
set -uo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
ITERS="${1:-60000}"; BATCH="${2:-16}"; NAME="${3:-night1-4seg}"
D="$HOME/Projects/vesuvius-data"; LAB="$D/train/ink_9um/labels/native9-scrollprizeorg-21slices"
VOLS="$D/ink-dataset/pherc0139"; RUN="$D/train/runs/$NAME"; CFG="$D/train/$NAME.json"
V="$HOME/Projects/villa/vesuvius"; S3="s3://vesuvius-challenge-open-data/PHerc0139/segments"
SV="surface-volumes/9.362um-1.2m-113keV-volume-20250728140407.zarr"
mkdir -p "$RUN" "$LAB"
command -v caffeinate >/dev/null && caffeinate -i -s -w $$ &

echo "== $(date '+%H:%M') labels (small)"
uvx --from huggingface_hub hf buckets sync \
  hf://buckets/scrollprize/datasets/ink_9um/labels/native9-scrollprizeorg-21slices "$LAB" 2>&1 | tail -2

echo "== $(date '+%H:%M') surface volumes (about 1 GB each; already-downloaded ones are skipped)"
folder_for() { case "$1" in
  w035) echo 20260317000000-w035_2026031718;; w039) echo 20260302000000-w039_2026030210;;
  w040) echo 20250831000000-w040_2025083102;; w041) echo 20260108000000-w041_2026010816;;
  w044) echo 20260115000000-w044_2026011522;; esac; }
for s in w035 w039 w040 w041 w044; do
  aws s3 sync --no-sign-request --only-show-errors "$S3/$(folder_for $s)/$SV/" "$VOLS/$s/${s}_9um.zarr"
  echo "  $s: $(du -sh "$VOLS/$s/${s}_9um.zarr" 2>/dev/null | cut -f1)  labels: $(ls "$LAB/$s" 2>/dev/null | tr '\n' ' ')"
  if [[ ! -d "$VOLS/$s/${s}_9um.zarr/0" || ! -d "$LAB/$s/${s}_inklabels.zarr" ]]; then
    echo "Missing data for $s. Stopping before training; paste this output to Claude."; exit 1; fi
done

cd "$V"
uv run --extra models python - "$V/src/vesuvius/ink_detection/configs/aligned21_hybrid_3d2d.json" "$CFG" "$LAB" "$VOLS" "$RUN" "$ITERS" "$BATCH" <<'PY'
import json, os, sys
src, dst, lab, vols, run, iters, batch = sys.argv[1:8]
train = os.environ.get("TRAIN_SEGS", "w035 w039 w040 w041").split()   # default holds out w044 as the test segment
c = json.load(open(src))
for k in ("sampling_strategy", "fixed_scroll_prior", "sampling_audit_every", "best_checkpoint_metric"): c.pop(k, None)
c.update({
  "description": "Published hybrid 3D-stem/2D U-Net recipe, from scratch, on native 9.362 um PHerc. 0139 segments: " + " ".join(train) + ". Any other labelled segment is held out for testing. Apple Silicon (MPS).",
  "out_dir": run, "num_iterations": int(iters), "batch_size": int(batch),
  "warmup_steps": 1000, "mixed_precision": "no", "dataloader_workers": int(os.environ.get("WORKERS", "8")), "pin_memory": False,
  "save_every": 2000, "val_every": 10 ** 9, "log_every": 20,
  "datasets": [{"segments_path": lab, "segments": train,
                "surface_volume_paths": {s: f"{vols}/{s}/{s}_9um.zarr" for s in train}, "volume_scale": 0}],
})
last = sorted(f for f in os.listdir(run) if f.startswith("ckpt_") and f.endswith(".pth"))
if last:
    c["checkpoint"] = os.path.join(run, last[-1]); print("resuming from", last[-1])
json.dump(c, open(dst, "w"), indent=1); print("config written:", dst)
PY
echo "== $(date '+%H:%M') training: $ITERS iterations, batch $BATCH. Ctrl+C to stop."
echo "   progress is written to $RUN/train.log (this window stays quiet)"
start=$SECONDS
uv run --extra models python -m vesuvius.ink_detection.training.train "$CFG" >> "$RUN/train.log" 2>&1
code=$?
echo "== $(date '+%H:%M') training stopped after $(( (SECONDS-start)/60 )) min (exit code $code)"
tail -c 400 "$RUN/train.log" | tr '\r' '\n' | tail -3
ls -t "$RUN"/ckpt_*.pth 2>/dev/null | head -1 | sed 's/^/latest checkpoint: /'
