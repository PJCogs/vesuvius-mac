"""Measure a prediction against a segment's labels.
Usage: python eval_segment.py <prediction.tif> <label-root> <segment>
Run from Claude's side (needs the zarr module, which the Mac environment lacks)."""
import os, sys
import numpy as np, zarr
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
pred = np.asarray(Image.open(sys.argv[1]).convert("L"), dtype=np.float32) / 255
d = os.path.join(sys.argv[2], sys.argv[3]); s = sys.argv[3]
lab = np.asarray(zarr.open(os.path.join(d, f"{s}_inklabels.zarr"), "r")["0"][:]).max(0) > 0
sup = np.asarray(zarr.open(os.path.join(d, f"{s}_supervision_mask.zarr"), "r")["0"][:]).max(0) > 0
h, w = min(pred.shape[0], lab.shape[0]), min(pred.shape[1], lab.shape[1])
pred, lab, sup = pred[:h, :w], lab[:h, :w], sup[:h, :w]
ink, blank = pred[lab & sup], pred[~lab & sup]
print(f"{s}: pred {pred.shape}, labelled area {sup.mean()*100:.2f}% of segment, ink is {lab[sup].mean()*100:.0f}% of labelled area")
for t in (0.5,):
    thr = (pred > t) & sup
    print(f"  on ink {ink.mean():.3f} | on blank {blank.mean():.3f} | gap {ink.mean()-blank.mean():+.3f} | finds {(thr&lab).sum()/max((lab&sup).sum(),1)*100:3.0f}% of ink | {(thr&lab).sum()/max(thr.sum(),1)*100:3.0f}% of its marks are ink")
