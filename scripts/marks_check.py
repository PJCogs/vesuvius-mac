import numpy as np, os, sys, zarr
from PIL import Image, ImageDraw
R=os.path.expanduser("~/mnt/Projects/vesuvius-data/scout/PHerc0257")
ld=lambda p:np.asarray(Image.open(p).convert("L")).astype(np.float32)/255
sfx=lambda d:"_reverse" if d=="rev" else ""
jobs={"20261216221005325":("fwd",[(1199,937,19),(973,971,19),(580,1061,19),(1772,881,19)]),"20261210215935698":("rev",[(1338,1866,3),(1115,1844,3)])}
S=[0,6,12,18,23,28,34,40,47]
for n,(dr,marks) in jobs.items():
    a="auto_grown_"+n; od="rev" if dr=="fwd" else "fwd"
    V=zarr.open(f"{R}/volumes/{a}.zarr","r")["0"]
    im={"r3":ld(f"{R}/ink-reader3/{a}_reader3{sfx(dr)}.tif"),"r3_other":ld(f"{R}/ink-reader3/{a}_reader3{sfx(od)}.tif")}
    for k in ("s42","s43","dn"): im[k]=ld(f"{R}/crosscheck/{a}_{k}{sfx(dr)}.tif")
    h=Image.open(f"{R}/crosscheck/{a}_hecate_{dr}.png").convert("L").resize((2040,2040)); im["hecate"]=np.asarray(h).astype(np.float32)/255
    ep=f"{R}/ensemble/{a}/ensemble.png"; ens=None
    if os.path.exists(ep):
        ens=np.asarray(Image.open(ep).convert("L")).astype(np.float32)/255
        if dr=="fwd": ens=ens[:,::-1]   # saved mirrored; back to native
        if ens.shape!=(2040,2040): ens=None
    dep={d:[ld(f"{R}/depth/ink/{a}_start{s:02d}{sfx(d)}.tif") for s in S] for d in (dr,od)}
    bgm=np.median(im["r3"])
    print("==",n[-9:],dr,"| patch medians:"," ".join("%s %.2f"%(k,np.median(v)) for k,v in im.items()))
    rows=[]
    for i,(x,y,dp) in enumerate(marks):
        r=30; sl=(slice(max(0,y-r),y+r),slice(max(0,x-r),x+r))
        print(" mark",i+1,(x,y),"|"," ".join("%s %.2f"%(k,v[sl].mean()) for k,v in im.items()),"| depth",dr," ".join("%.2f"%v[sl].mean() for v in dep[dr]),"| other max %.2f"%max(v[sl].mean() for v in dep[od]))
        c=150; y0=int(np.clip(y-c,0,2040-2*c)); x0=int(np.clip(x-c,0,2040-2*c)); b=(slice(y0,y0+2*c),slice(x0,x0+2*c))
        sc=np.asarray(V[dp-1])[b].astype(np.float32); lo,hi=np.percentile(sc,[1,99]); sc=np.clip((sc-lo)/(hi-lo+1e-6),0,1)
        tiles=[sc,np.clip((im["r3"][b]-.25)/.5,0,1),np.clip((im["dn"][b]-.25)/.5,0,1),np.clip(im["hecate"][b]*1.5,0,1)]
        if ens is not None: tiles.append(ens[b])
        if dr=="fwd": tiles=[t[:,::-1] for t in tiles]
        row=np.concatenate([np.pad((t*255).astype(np.uint8),2,constant_values=90) for t in tiles],1)
        rim=Image.fromarray(row).convert("RGB"); d=ImageDraw.Draw(rim)
        for j in range(len(tiles)):
            mx=(x-x0) if dr!="fwd" else (2*c-(x-x0)); cx=j*(2*c+4)+2+mx; cy=2+(y-y0); d.ellipse((cx-22,cy-22,cx+22,cy+22),outline=(255,80,80),width=2)
        d.text((6,4),"%s mark %d"%(n[-9:],i+1),fill=(255,255,0)); rows.append(rim.resize((rim.size[0]*2//1,rim.size[1]*2//1)) if False else rim)
    W=max(r.size[0] for r in rows); sh=Image.new("RGB",(W,sum(r.size[1] for r in rows)))
    yy=0
    for r_ in rows: sh.paste(r_,(0,yy)); yy+=r_.size[1]
    sh.save(f"{R}/crosscheck/marks-{n[-9:]}.jpg",quality=90); print(" saved",sh.size)
