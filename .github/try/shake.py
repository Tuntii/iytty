# Another layout of the same program: padding of a random size before each function. Names that
# the assembler does not read are written as plain ones.
import sys,re,random,hashlib
src,seed,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]
r=random.Random(seed); n=0; o=[]
quoted=re.compile(r'"((?:[^"\\]|\\.)*)"')
def plain(m):
    s=m.group(1)
    return m.group(0) if re.fullmatch(r'[\w.$@?]*',s) else 'q'+hashlib.md5(s.encode('utf-8','surrogateescape')).hexdigest()
data=re.compile(r'\s*\.(ascii|asciz|string|file|ident|cv_\w+)\b')
for l in open(src,encoding='utf-8',errors='surrogateescape'):
    if re.match(r'\s*\.section\s',l):
        # The section's own name and flags stay; what it belongs to is a name.
        a=l.split('discard,',1)
        if len(a)==2: l=a[0]+'discard,'+quoted.sub(plain,a[1])
    elif not data.match(l): l=quoted.sub(plain,l)
    if re.match(r'\s*\.def\s',l):
        n+=1
        if seed: o.append('\t.text\n\t.skip %d, 0xcc\n'%(16*r.randrange(0,64)))
    o.append(l)
open(out,'w',encoding='utf-8',errors='surrogateescape',newline='\n').writelines(o)
print(seed,n,'functions')
