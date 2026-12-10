#!/usr/bin/env bash
# Try a fourth ink model, "dense_native" (public, MIT licence, by Erwin Nieuwlaar), which was part of
# the ensemble in a winning First Letters submission. Downloads it, checks it, then runs it on our
# known-letters control (w035) and on six PHerc. 0125 patches, both depth directions.
# Downloads (from huggingface.co/Nieuwlaar/ink9um-dense-native):
#   weights/dense_native_016000.safetensors  272.8 MB  (safetensors format: holds numbers only, cannot run code)
#   training/configs/train_dense_native.json  12 KB
# Usage: bash dense-native-test.sh
# Load: GPU busy, light CPU. About 15 minutes after the download (estimate). Ctrl+C is safe; reruns skip finished work.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; M="$D/checkpoints/dense-native"; V="$HOME/Projects/villa/vesuvius"; mkdir -p "$M"
U="https://huggingface.co/Nieuwlaar/ink9um-dense-native/resolve/main"
SHA="d3d95dc41dcb24ed76b84b5e12ca5dae25d7fb34edf1dfbb93e0186f91e6fc6d"
[[ -f "$M/dense_native_016000.safetensors" ]] || { echo "== downloading the model (272.8 MB)"; curl -L --fail --progress-bar -o "$M/dense_native_016000.safetensors" "$U/weights/dense_native_016000.safetensors" || exit 1; }
[[ -f "$M/train_dense_native.json" ]] || curl -L --fail -s -o "$M/train_dense_native.json" "$U/training/configs/train_dense_native.json" || exit 1
got="$(shasum -a 256 "$M/dense_native_016000.safetensors" | cut -d' ' -f1)"
[[ "$got" == "$SHA" ]] && echo "== checksum matches the author's published value" || { echo "CHECKSUM MISMATCH ($got). Stopping. Tell Claude."; exit 1; }
if [[ ! -f "$M/dense_native_016000.pth" ]]; then
  echo "== packaging the weights for the inference program"
  ( cd "$V" && uv run --extra models --with safetensors python - "$M" "$D/checkpoints/ink_9um/hybrid_3d2d-seed42/step-075000.pth" <<'PY'
import json, sys, torch
from safetensors.torch import load_file
m, base = sys.argv[1], sys.argv[2]
sd = load_file(m + "/dense_native_016000.safetensors")
b = torch.load(base, map_location="cpu", weights_only=False)   # the organizers' own checkpoint, used here only to compare layouts
print("   organizers' checkpoint holds:", list(b.keys()) if isinstance(b, dict) else type(b))
bk = None
if isinstance(b, dict):
    for k, v in b.items():
        if isinstance(v, dict) and len(v) > 100: bk = k; break
if bk:
    same = set(b[bk].keys()) == set(sd.keys()); print(f"   weight names match the organizers' model: {same} ({len(sd)} tensors; their key is '{bk}')")
    p = dict(b); p[bk] = sd; p["step"] = 16000
    torch.save(p, m + "/dense_native_016000.pth")          # same packaging as the organizers' file, new weights
else:
    torch.save({"model": sd, "config": json.load(open(m + "/train_dense_native.json")), "step": 16000}, m + "/dense_native_016000.pth")
print("   saved")
PY
  ) || { echo "packaging failed. Tell Claude and paste the lines above."; exit 1; }
fi
CK="$M/dense_native_016000.pth"; OUT="$D/scout/PHerc0125/dense-native"; mkdir -p "$OUT"
run() {  # name volume
  local o="$OUT/$1_dn.tif"; [[ -f "$o" && -f "${o%.tif}_reverse.tif" ]] && { echo "   $1 already done"; return; }
  local s=$SECONDS
  ( cd "$V" && uv run --extra models python -m vesuvius.ink_detection.inference.infer "$2" "$CK" "$o" \
      --overlap 0.5 --blend-mode hann --batch-size 32 --device mps --direction both --no-compile ) > "${o%.tif}.log" 2>&1 \
    && echo "   $1 done in $((SECONDS-s)) s" || echo "   FAILED $1 (see ${o%.tif}.log)"
}
echo "== $(date +%H:%M) known-letters control (w035, our render)"
run w035_ours "$D/control/w035_ours.zarr"
echo "== $(date +%H:%M) six PHerc. 0125 patches"
for p in 20261207143956923 20261207145123211 20261208003634549 20261209010430073 20261207181116718 20261207190310116; do
  run "auto_grown_$p" "$D/scout/PHerc0125/volumes/auto_grown_$p.zarr"
done
echo "== $(date +%H:%M) finished. Tell Claude: dense native test done."
