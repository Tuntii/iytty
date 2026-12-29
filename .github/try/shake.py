# Another layout of the same program: padding of a random size before each function. Names that
# the assembler does not read are written as plain ones.
import sys,re,random,hashlib
src,seed,out=sys.argv[1],int(sys.argv[2]),sys.argv[3]
r=random.Random(seed); n=0; o=[]
# `.7E.proc` is read as a number.
number=re.compile(r'(?<![\w.$@?"])\.(?=[0-9][0-9A-F][\w.$@?])')
data=re.compile(r'\s*\.(ascii|asciz|string|file|ident|cv_\w+)\b')
for l in open(src,encoding='utf-8',errors='surrogateescape'):
    if not data.match(l): l=number.sub('q.',l)
    if re.match(r'\s*\.def\s',l):
        n+=1
        if seed: o.append('\t.text\n\t.skip %d, 0xcc\n'%(16*r.randrange(0,64)))
    o.append(l)
open(out,'w',encoding='utf-8',errors='surrogateescape',newline='\n').writelines(o)
print(seed,n,'functions')
