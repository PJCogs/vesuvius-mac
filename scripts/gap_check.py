"""Close-range gap check: for the largest strokes of a patch, show the bare scan at five depths beside the ink,
and measure how much of the stroke, of its immediate surround, and of the whole patch is gap (missing papyrus).
Usage: python gap.py <scroll> <17-digit name> <fwd|rev> [n=8]"""
import numpy as np, os, sys, zarr
from PIL import Image, ImageDraw
from scipy import ndimage as ni
scroll,n,dr=sys.argv[1:4]; N=int(sys.argv[4]) if len(sys.argv)>4 else 8
R=os.path.expanduser(f"~/mnt/Projects/vesuvius-data/scout/{scroll}"); a="auto_grown_"+n
sfx=lambda d:"_reverse" if d=="rev" else ""; od="rev" if dr=="fwd" else "fwd"
V=np.asarray(zarr.open(f"{R}/volumes/{a}.zarr","r")["0"][8:20]).astype(np.float32)   # layers 9..20 of 28
ink=np.asarray(Image.open(f"{R}/ink-reader3/{a}_reader3{sfx(dr)}.tif")).astype(np.float32)/255
oth=np.asarray(Image.open(f"{R}/ink-reader3/{a}_reader3{sfx(od)}.tif")).astype(np.float32)/255
mid=ni.uniform_filter(V[4:9].mean(0),7); valid=V.max(0)>0
med=np.median(mid[valid]); gap=(mid<0.55*med)&valid
m=ink>0.75; lab,k=ni.label(m); sz=ni.sum(m,lab,range(1,k+1)); order=np.argsort(-sz)[:N]
print(scroll,n[-9:],dr,"| median scan %.0f | gap share of whole patch %.1f%%"%(med,100*gap[valid].mean()))
rows=[]
for j,b in enumerate(order):
    comp=lab==b+1; yy,xx=np.where(comp); cy,cx=int(yy.mean()),int(xx.mean())
    ring=ni.binary_dilation(comp,iterations=35)&~ni.binary_dilation(comp,iterations=4)&valid
    hull=ni.binary_fill_holes(ni.binary_closing(comp,iterations=25))&~comp   # enclosed and concave parts
    gs,gr=gap[comp].mean(),gap[ring].mean(); gh=gap[hull].mean() if hull.sum()>200 else float("nan")
    print(" stroke %d at (%d,%d) %.1fx%.1f mm | gap: on stroke %.0f%%, within 0.3 mm around %.0f%%, in enclosed/concave parts %.0f%% (n=%d)"%(j+1,cx,cy,(xx.max()-xx.min())*.009362,(yy.max()-yy.min())*.009362,100*gs,100*gr,100*gh,hull.sum()))
    c=150; y0=int(np.clip(cy-c,0,2040-2*c)); x0=int(np.clip(cx-c,0,2040-2*c)); s=(slice(y0,y0+2*c),slice(x0,x0+2*c))
    t=[np.clip((V[L][s]-40)/175,0,1) for L in (1,4,6,8,11)]+[gap[s].astype(np.float32),np.clip((ink[s]-.25)/.5,0,1),np.clip((oth[s]-.25)/.5,0,1)]
    if dr=="fwd": t=[q[:,::-1] for q in t]
    row=Image.fromarray(np.concatenate([np.pad((q*255).astype(np.uint8),2,constant_values=90) for q in t],1)).convert("RGB")
    ImageDraw.Draw(row).text((6,4),"%s stroke %d"%(n[-9:],j+1),fill=(255,255,0)); rows.append(row)
sh=Image.new("RGB",(rows[0].size[0],sum(r.size[1] for r in rows))); y=0
for r in rows: sh.paste(r,(0,y)); y+=r.size[1]
sh.save(f"{R}/crosscheck/gap-{n[-9:]}.jpg",quality=85)
