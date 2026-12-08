#!/usr/bin/env bash
# Try the community "reader-v3" ink model (Domenico Russo), which the Vesuvius
# Challenge winners page says most recent First Letters submissions used.
#  1. downloads reader-v3.pth from huggingface.co/domenicor046/reader-v3
#  2. SAFETY CHECK: a .pth file can carry program code that runs when it is
#     opened. This opens it in PyTorch's restricted mode, which refuses any
#     code. If that fails, the script stops and nothing else touches the file.
#  3. runs it on our own render of w035 (known letters) as a sanity check
#  4. runs it on 8 confirmed PHerc. 0813 patches, both depth directions
# Usage: bash reader-v3-test.sh
# Load: a download (size not stated by the author; the earlier models were
#       about 140 MB), then moderate GPU use for roughly 10-15 minutes.
set -uo pipefail
export PATH="/opt/homebrew/bin:/opt/homebrew/sbin:$HOME/.local/bin:/usr/local/bin:/usr/bin:/bin:$PATH"
D="$HOME/Projects/vesuvius-data"; CKD="$D/checkpoints/reader-v3"; CK="$CKD/reader-v3.pth"; OUT="$D/reader-v3-test"
V2="$D/search/PHerc0813/v2/volumes"; LIST="$HOME/Projects/vesuvius-mac/search/v2/depth2-patches.txt"
mkdir -p "$CKD" "$OUT"
echo "== $(date +%H:%M) downloading reader-v3.pth"
[[ -f "$CK" ]] || uvx --from huggingface_hub hf download domenicor046/reader-v3 reader-v3.pth --local-dir "$CKD" 2>&1 | tail -2
[[ -f "$CK" ]] || { echo "Download failed. Tell Claude: reader download failed."; exit 1; }
echo "   size: $(du -h "$CK" | cut -f1)   sha256: $(shasum -a 256 "$CK" | cut -c1-16)..."
echo "== $(date +%H:%M) safety check (restricted load: refuses any embedded code)"
( cd "$HOME/Projects/villa/vesuvius" && uv run --extra models python - "$CK" <<'PY'
import sys, torch
try:
    ck = torch.load(sys.argv[1], map_location="cpu", weights_only=True)
except Exception as exc:
    print("   RESTRICTED LOAD REFUSED THE FILE:", str(exc)[:600]); sys.exit(3)
keys = list(ck.keys()) if isinstance(ck, dict) else type(ck)
print("   passed: plain data only. top-level keys:", keys)
cfg = ck.get("config") if isinstance(ck, dict) else None
if isinstance(cfg, dict): print("   model_type:", cfg.get("model_type"), "| patch_size:", cfg.get("patch_size"), "| mode:", cfg.get("mode"))
PY
) || { echo "Safety check did not pass, so the model was NOT run. Tell Claude: reader safety check failed, and paste the lines above."; exit 1; }
infer() {  # $1 zarr  $2 output
  [[ -f "$2" ]] && return 0
  ( cd "$HOME/Projects/villa/vesuvius" && nice -n 5 uv run --extra models python -m vesuvius.ink_detection.inference.infer \
      "$1" "$CK" "$2" --overlap 0.5 --blend-mode hann --batch-size 8 --device mps --direction both --no-compile ) > "${2%.tif}.log" 2>&1 \
    || { echo "   inference FAILED for $(basename "$2"):"; tail -6 "${2%.tif}.log"; return 1; }
}
echo "== $(date +%H:%M) sanity check on our render of w035 (known letters)"
infer "$D/control/w035_ours.zarr" "$OUT/w035_ours_reader3.tif" && echo "   ok" || { echo "Tell Claude: reader failed on w035."; exit 1; }
echo "== $(date +%H:%M) 8 confirmed PHerc. 0813 patches"
while read -r name; do [[ -n "$name" ]] || continue
  infer "$V2/$name.zarr" "$OUT/${name}_reader3.tif" && echo "   $name ok"
done < "$LIST"
echo "== $(date +%H:%M) done: $(ls "$OUT"/*.tif 2>/dev/null | wc -l | tr -d ' ') images. Tell Claude: reader test done."
