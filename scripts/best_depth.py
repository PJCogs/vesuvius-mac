"""B1: local best depth. From the nine depth-sweep pictures of a patch, find for each ~1 mm neighbourhood the
window where the response peaks and build the picture from that window. The other depth direction gets the
same treatment as a noise control. Usage: python bestdepth.py <scroll> <17-digit name> <fwd|rev>"""
import numpy as np, os, sys
from PIL import Image
from scipy import ndimage as ni
scroll,n,dr=sys.argv[1:4]; R=os.path.expanduser(f"~/mnt/Projects/vesuvius-data/scout/{scroll}"); a="auto_grown_"+n
sfx=lambda d:"_reverse" if d=="rev" else ""; od="rev" if dr=="fwd" else "fwd"; S=[0,6,12,18,23,28,34,40,47]
def stack(d): return np.stack([np.asarray(Image.open(f"{R}/depth/ink/{a}_start{s:02d}{sfx(d)}.tif")).astype(np.float32)/255 for s in S])
def compose(D):
    sm=np.stack([ni.gaussian_filter(x,53) for x in D])          # 53 px = 0.5 mm sigma, about a 1 mm neighbourhood
    idx=sm.argmax(0); comp=np.take_along_axis(D,idx[None],0)[0]; return comp,idx,sm
out={}
for d in (dr,od):
    D=stack(d); g=int(np.argmax([(x>0.75).mean() for x in D])); comp,idx,sm=compose(D)
    conf=sm.max(0)>0.40
    print(d,"| best single window: start %d, strong %.2f%% | local-best composite: strong %.2f%% | depth chosen (where response >0.40, %.0f%% of patch): "%(S[g],100*(D[g]>0.75).mean(),100*(comp>0.75).mean(),100*conf.mean())+" ".join("s%d:%.0f%%"%(S[k],100*(idx[conf]==k).mean()) for k in range(9)))
    out[d]=(D[g],comp,idx,conf)
G,Cc,idx,conf=out[dr]
m=G>0.75; print("at the strokes of the best single window: single %.2f composite %.2f | sharpness (mean gradient at strokes): single %.4f composite %.4f"%(G[m].mean(),Cc[m].mean(),np.hypot(*np.gradient(G))[ni.binary_dilation(m,iterations=6)].mean(),np.hypot(*np.gradient(Cc))[ni.binary_dilation(m,iterations=6)].mean()))
dd=lambda x:(np.clip((x-.25)/.5,0,1)*255).astype(np.uint8)
dm=(idx.astype(np.float32)/8*255).astype(np.uint8); dm[~conf]=0
y,x=np.where(m); cy,cx=int(np.median(y)),int(np.median(x)); h=400; y0=int(np.clip(cy-h,0,2040-2*h)); x0=int(np.clip(cx-h,0,2040-2*h)); s=(slice(y0,y0+2*h),slice(x0,x0+2*h))
t=[dd(G)[s],dd(Cc)[s],dm[s],dd(out[od][0])[s],dd(out[od][1])[s]]
if dr=="fwd": t=[q[:,::-1] for q in t]
os.makedirs(f"{R}/bestdepth",exist_ok=True)
Image.fromarray(np.concatenate([np.pad(q,3,constant_values=90) for q in t],1)).save(f"{R}/bestdepth/{n[-9:]}.jpg",quality=90)
