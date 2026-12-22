import numpy as np, csv, os, zarr, sys
from PIL import Image, ImageDraw
label,after,cx,cy,cz=sys.argv[1],sys.argv[2],*map(float,sys.argv[3:6])
R=os.path.expanduser("~/mnt/Projects/vesuvius-data/scout/PHerc0257")
kept=[l.strip() for l in open(os.path.expanduser(f"~/mnt/Projects/vesuvius-mac/search/scout/PHerc0257/near-{label}-kept.txt")) if l.strip() and l.strip()[11:]>=after]
st={}
for r in csv.reader(open(os.path.expanduser("~/st257.csv"))): st[(r[0],r[1])]=float(r[2])
rows=[(n,d,st.get((n,d),-1)) for n in kept for d in ("fwd","rev")]
print(label,"kept",len(kept),"with stats",sum(1 for r in rows if r[2]>=0)//2,"; >0.5%%: %d; >1%%: %d"%(sum(r[2]>.005 for r in rows),sum(r[2]>.01 for r in rows)))
rows.sort(key=lambda r:-r[2]); one=[r for r in rows if st.get((r[0],'rev' if r[1]=='fwd' else 'fwd'),0)<0.5*r[2]]
B=np.array([cx,cy,cz]); S=420; top=one[:16]; sh=Image.new("L",(S*8,S*4)); d=ImageDraw.Draw(sh); dist={}
for n in kept:
    X,Y,Z=[np.asarray(Image.open(R+"/segments/"+n+"/%s.tif"%c)) for c in "xyz"]; v=X>0; dist[n]=np.linalg.norm(np.array([X[v].mean(),Y[v].mean(),Z[v].mean()])-B)*.009362
dv=list(dist.values()); print("mm from area centre: min %.0f median %.0f max %.0f; within 15 mm: %d"%(min(dv),np.median(dv),max(dv),sum(x<=15 for x in dv)))
for k,r in enumerate(top):
    p=R+"/ink-reader3/"+r[0]+("_reader3.tif" if r[1]=="fwd" else "_reader3_reverse.tif")
    a=np.clip((np.asarray(Image.open(p)).astype(float)/255-0.25)/0.5,0,1)*255; im=Image.fromarray(a.astype(np.uint8))
    V=zarr.open(R+"/volumes/"+r[0]+".zarr","r")["0"]; mid=Image.fromarray(np.asarray(V[14]))
    if r[1]=="fwd": im=im.transpose(Image.FLIP_LEFT_RIGHT); mid=mid.transpose(Image.FLIP_LEFT_RIGHT)
    col=(k%8)*S; row=(k//8)*2*S
    sh.paste(im.resize((S,S)),(col,row)); sh.paste(mid.resize((S,S)),(col,row+S)); d.text((col+4,row+4),"%d %s %s %.1f%%"%(k+1,r[0][-12:],r[1],100*r[2]),fill=255)
    print(k+1,r[0][11:],r[1],"%.2f%%"%(100*r[2]),"other %.2f%%"%(100*st.get((r[0],'rev' if r[1]=='fwd' else 'fwd'),0)),"mm %.0f"%dist[r[0]])
sh.save(R+f"/near-{label}-{after}.jpg",quality=82)
