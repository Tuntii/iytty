import re,collections
def read(p):
    all=[];secs=[]
    for l in open(p,encoding='latin1'):
        m=re.match(r'\s([0-9a-f]{4}):([0-9a-f]{8})\s+(\S.*?)\s+([0-9a-f]{16})\s',l)
        if m: all.append((int(m[1],16),int(m[2],16),m[3]))
        m=re.match(r'\s([0-9a-f]{4}):([0-9a-f]{8})\s+([0-9a-f]{8})H\s+(\S+)\s+(\S+)',l)
        if m: secs.append((m[4],int(m[3],16)))
    all.sort(); out={}
    for a,b in zip(all,all[1:]):
        if a[0]==b[0]: out[a[2]]=out.get(a[2],0)+b[1]-a[1]
    return out,secs
n,ns=read('new.map'); o,os_=read('old.map')
def by(x):
    c=collections.Counter()
    for k,v in x: c[k]+=v
    return c
a,b=by(ns),by(os_)
for k in a: print('note section',k,a[k],a[k]-b.get(k,0))
d=sorted(((v-o.get(k,0),k) for k,v in n.items()),reverse=True)
print('note symbols',len(n),len(o),'sum',sum(n.values())-sum(o.values()))
for v,k in d[:70]: print('note +',v,k[:150])
