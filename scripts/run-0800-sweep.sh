#!/usr/bin/env bash
# PHerc. 0800: run several public ink_9um checkpoints, in both depth directions,
# on the six published segments. The organizers published one checkpoint
# (seed 43, step 20,000); this tries others and the reversed depth order.
#
# Load: moderate. Uses the Mac GPU in short bursts (about 1 minute per run,
# 36 runs), about 1 GB of memory, 4 loader processes, at lowered priority
# (nice). Downloads about 0.7 GB of checkpoints plus the six surface volumes.
# Safe to stop with Ctrl+C and rerun: finished outputs are skipped.
set -uo pipefail
DATA="$HOME/Projects/vesuvius-data"
B="s3://vesuvius-challenge-open-data/PHerc0800/segments"
VOL="surface-volumes/8.64um-1.2m-116keV-volume-20250521135224.zarr"
CK="$DATA/checkpoints/ink_9um"
OUT="$DATA/pherc0800/sweep"
mkdir -p "$OUT" "$DATA/pherc0800/volumes"

echo "== checkpoints"
for seed in 42 43; do for step in 020000 050000 075000; do
  f="hybrid_3d2d-seed$seed/step-$step.pth"
  [[ -f "$CK/$f" ]] || (cd "$DATA" && uvx --from huggingface_hub hf download scrollprize/ink_9um "$f" --local-dir checkpoints/ink_9um >/dev/null) 
  echo "have $f"
done; done

echo "== surface volumes"
for seg in $(aws s3 ls --no-sign-request "$B/" | awk '{print $2}'); do
  id="${seg%%-*}"
  aws s3 sync --no-sign-request --only-show-errors "$B/$seg$VOL/" "$DATA/pherc0800/volumes/$id.zarr"
  echo "have $id ($(du -sh "$DATA/pherc0800/volumes/$id.zarr" | cut -f1))"
done

echo "== inference"
cd "$HOME/Projects/villa/vesuvius"
for z in "$DATA"/pherc0800/volumes/*.zarr; do
  id="$(basename "$z" .zarr)"
  for seed in 42 43; do for step in 020000 050000 075000; do
    o="$OUT/${id}_s${seed}_${step}.tif"
    if [[ -f "$o" ]]; then echo "skip $(basename "$o")"; continue; fi
    start=$SECONDS
    nice -n 10 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$z" "$CK/hybrid_3d2d-seed$seed/step-$step.pth" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 4 --device mps --direction both \
      > "$OUT/${id}_s${seed}_${step}.log" 2>&1 \
      && echo "done $(basename "$o") in $((SECONDS-start))s" \
      || echo "FAILED $(basename "$o") - see ${o%.tif}.log"
  done; done
done
echo "Outputs in $OUT"
