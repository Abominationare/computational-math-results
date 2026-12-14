import os, sys, gzip
root=sys.argv[1]; out=sys.argv[2]
S=gzip.open(out+"/stripped.gz","wt"); N=gzip.open(out+"/names.gz","wt")
cnt=0
for d in sorted(os.listdir(root+"/seq")):
    for f in sorted(os.listdir(root+"/seq/"+d)):
        if not f.endswith(".seq"): continue
        a=f[:-4]; pos=[];sig=[];name=""
        for line in open(root+"/seq/"+d+"/"+f,encoding="utf-8",errors="replace"):
            t=line[:2]
            if t in("%S","%T","%U"): pos.append(line.split(None,2)[2].strip() if len(line.split(None,2))>2 else "")
            elif t in("%V","%W","%X"): sig.append(line.split(None,2)[2].strip() if len(line.split(None,2))>2 else "")
            elif t=="%N": name=line.split(None,2)[2].strip()
        data="".join(sig) if sig else "".join(pos)
        S.write(f"{a} ,{data.strip(',')},\n"); N.write(f"{a} {name}\n"); cnt+=1
S.close();N.close();print(cnt)
