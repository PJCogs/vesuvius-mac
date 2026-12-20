"""Recount tested patches against the written thresholds (project record, section 5.5).

Usage: python confirm_tested.py <scroll>      writes scout/<scroll>/tested.csv (delete it to recount from scratch)
Runs on Claude side (paths under ~/mnt/Projects); reads reader-v3, crosscheck and depth pictures.
"""
import numpy as np, os, sys, glob, csv, time
from PIL import Image
scroll=sys.argv[1] if len(sys.argv)>1 else "PHerc0257"
R=os.path.expanduser(f"~/mnt/Projects/vesuvius-data/scout/{scroll}"); out=R+"/tested.csv"; t0=time.time()
ld=lambda p:np.asarray(Image.open(p).convert("L"))[::2,::2].astype(np.float32)/255
sfx=lambda d:"_reverse" if d=="rev" else ""
done=set()
if os.path.exists(out): done={r[0] for r in csv.reader(open(out))}
else: csv.writer(open(out,"w")).writerow("patch,dir,strong_pct,s42,s43,dn,s42_other,s43_other,dn_other,hecate,depth_peak,depth_edge,depth_other_max,cx,cy,cz,verdict".split(","))
w=csv.writer(open(out,"a"))
names=sorted({os.path.basename(f).split("_s42")[0] for f in glob.glob(R+"/crosscheck/auto_grown_*_s42.tif")})
S=[0,6,12,18,23,28,34,40,47]
for a in names:
    if a in done: continue
    if time.time()-t0>150: print("partial"); break
    try:
        f=ld(f"{R}/ink-reader3/{a}_reader3.tif"); r=ld(f"{R}/ink-reader3/{a}_reader3_reverse.tif")
        hf=os.path.exists(f"{R}/crosscheck/{a}_hecate_fwd.png"); hr=os.path.exists(f"{R}/crosscheck/{a}_hecate_rev.png")
        dr="fwd" if (hf and not hr) else "rev" if (hr and not hf) else ("fwd" if (f>0.75).mean()>=(r>0.75).mean() else "rev")
        od="rev" if dr=="fwd" else "fwd"; ref=f if dr=="fwd" else r; m=ref>0.75
        v={}
        for k in ("s42","s43","dn"):
            v[k]=ld(f"{R}/crosscheck/{a}_{k}{sfx(dr)}.tif")[m].mean(); v[k+"o"]=ld(f"{R}/crosscheck/{a}_{k}{sfx(od)}.tif")[m].mean()
        hp=f"{R}/crosscheck/{a}_hecate_{dr}.png"; h=float("nan")
        if os.path.exists(hp):
            hh=np.asarray(Image.open(hp).convert("L").resize((2040,2040)))[::2,::2].astype(np.float32)/255; h=hh[m].mean()
        dp=[]; do=[]
        for s in S:
            p1=f"{R}/depth/ink/{a}_start{s:02d}{sfx(dr)}.tif"; p2=f"{R}/depth/ink/{a}_start{s:02d}{sfx(od)}.tif"
            if os.path.exists(p1): dp.append(ld(p1)[m].mean())
            if os.path.exists(p2): do.append(ld(p2)[m].mean())
        peak=max(dp) if dp else float("nan"); edge=max(dp[0],dp[-1]) if dp else float("nan"); om=max(do) if do else float("nan")
        X,Y,Z=[np.asarray(Image.open(f"{R}/segments/{a}/{c}.tif")) for c in "xyz"]; g=X>0
        ok_models=all(v[k]>=0.5 and v[k]-v[k+"o"]>=0.1 for k in ("s42","s43","dn")) and (h!=h or h>=0.4)
        ok_depth=bool(dp) and peak>=0.7 and edge<=0.5 and (om!=om or om<0.5)
        verdict="confirmed" if (ok_models and ok_depth) else ("models only" if ok_models and not dp else "not confirmed")
        w.writerow([a,dr,"%.2f"%(100*m.mean())]+["%.2f"%v[k] for k in ("s42","s43","dn","s42o","s43o","dno")]+["%.2f"%h,"%.2f"%peak,"%.2f"%edge,"%.2f"%om,"%.0f"%X[g].mean(),"%.0f"%Y[g].mean(),"%.0f"%Z[g].mean(),verdict])
    except Exception as e: print(a,"ERR",e); w.writerow([a,"?"]+[""]*14+["error"])
print(len(names),"crosschecked patches;",time.time()-t0)
