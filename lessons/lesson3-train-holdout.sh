#!/usr/bin/env bash
# Lesson 3: the same training as lesson 2, but with two labelled regions hidden
# from the model (w035h: regions 3 and 5 removed from the supervision mask), so
# they can be used afterwards as an honest test. Trains on one labelled segment
# (w035) on the Mac's GPU, then run it on that same segment.
#
# Usage: bash lesson2-train-small.sh [iterations] [batch-size]   (defaults 600, 16)
# Load: moderate. GPU busy for the length of the run (minutes, measured by
# this first run), 4 data-loading processes, a few GB of memory. Ctrl+C stops it.
set -uo pipefail
export PATH="/opt/homebrew/bin:$HOME/.local/bin:/usr/bin:/bin:$PATH"
ITERS="${1:-6000}"; BATCH="${2:-16}"
D="$HOME/Projects/vesuvius-data"; LAB="$D/train/ink_9um/labels/native9-scrollprizeorg-21slices"
RUN="$D/train/runs/lesson3-w035h-${ITERS}it"; CFG="$D/train/lesson3-w035h-${ITERS}it.json"
V="$HOME/Projects/villa/vesuvius"; mkdir -p "$RUN"
cd "$V"
# Start from the project's published recipe and change only what a one-segment
# laptop run needs. Printing the changes is part of the lesson.
uv run --extra models python - "$V/src/vesuvius/ink_detection/configs/aligned21_hybrid_3d2d.json" "$CFG" "$LAB" "$RUN" "$ITERS" "$BATCH" <<'PY'
import json, sys
src, dst, lab, run, iters, batch = sys.argv[1:7]
c = json.load(open(src)); before = dict(c)
for k in ("sampling_strategy", "fixed_scroll_prior", "sampling_audit_every", "best_checkpoint_metric"): c.pop(k, None)
c.update({
  "description": "Lesson 3 (two labelled regions held out): the published hybrid 3D-stem/2D U-Net recipe, cut down to one labelled segment (w035) for a short run on Apple Silicon.",
  "out_dir": run, "num_iterations": int(iters), "batch_size": int(batch),
  "warmup_steps": max(10, int(iters) // 12), "mixed_precision": "no",
  "dataloader_workers": 4, "pin_memory": False,
  "save_every": max(50, int(iters) // 3), "val_every": 10 ** 9, "log_every": 10,
  "datasets": [{
    "segments_path": lab, "segments": ["w035h"],
    "surface_volume_paths": {"w035h": f"{lab}/w035h/surface-volume.zarr"},
    "volume_scale": 0}],
})
json.dump(c, open(dst, "w"), indent=1)
print("config written:", dst)
for k in sorted(set(before) | set(c)):
    if k != "datasets" and before.get(k) != c.get(k): print(f"  {k}: {before.get(k)!r} -> {c.get(k)!r}")
PY
echo "== training ($ITERS iterations, batch $BATCH)"
start=$SECONDS
uv run --extra models python -m vesuvius.ink_detection.training.train "$CFG" 2>&1 | tee "$RUN/train.log" | grep -v "^\s*$" | tail -n +1 | cut -c1-200
echo "== training took $((SECONDS-start)) s"
ck="$(ls -t "$RUN"/*.pth "$RUN"/*/*.pth 2>/dev/null | head -1)"
if [[ -z "$ck" ]]; then echo "No checkpoint was written. Paste the lines above to Claude."; exit 1; fi
echo "== checkpoint: $ck"
uv run --extra models python -m vesuvius.ink_detection.inference.infer \
  "$LAB/w035h/surface-volume.zarr" "$ck" "$RUN/w035_pred.tif" \
  --overlap 0.5 --blend-mode hann --batch-size 32 --device mps > "$RUN/infer.log" 2>&1 \
  && echo "prediction: $RUN/w035_pred.tif" || { echo "inference FAILED:"; tail -8 "$RUN/infer.log"; }
