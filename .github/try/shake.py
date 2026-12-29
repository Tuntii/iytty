# Another layout of the same program: padding of a random size before each function.
import sys,re,random
src,seed,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]
r=random.Random(seed); n=0; o=[]
for l in open(src,encoding='utf-8',errors='surrogateescape'):
    if seed and re.match(r'\s*\.def\s',l):
        o.append('\t.text\n\t.skip %d, 0xcc\n'%(16*r.randrange(0,64))); n+=1
    o.append(l)
open(out,'w',encoding='utf-8',errors='surrogateescape',newline='\n').writelines(o)
print(seed,n,'functions')
