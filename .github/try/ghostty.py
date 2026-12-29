import sys,re
d=sys.argv[1]
p=d+'/src/build/SharedDeps.zig'; s=open(p).read()
for n in ('pwd','unistd'):
    s,k=re.subn(r'\s*\.\{ \.path = "%s\.h" \},'%n,'',s); assert k==1,(n,k)
open(p,'w',newline='\n').write(s)
p=d+'/src/benchmark/cli.zig'; s=open(p).read()
a='    _ = try b.run(.once);\n'; assert s.count(a)==1
s=s.replace(a,'    const r = try b.run(.once);\n    std.debug.print("ns {d}\\n", .{r.duration});\n')
open(p,'w',newline='\n').write(s)
