import re,sys
ROOT=sys.argv[3].rstrip('/')+'/' if len(sys.argv)>3 else '/home/user/strike_commander_re/tools/wog_ref/librealspace/src/'
def read(p): return open(ROOT+p).read()
def func(p, sig):
    s=read(p); i=s.index(sig)
    # remonter les commentaires qui précèdent
    start=s.rfind('\n\n',0,i)+2
    j=s.index('{',i); depth=0
    for k in range(j,len(s)):
        if s[k]=='{': depth+=1
        elif s[k]=='}':
            depth-=1
            if depth==0: return s[start:k+1]
def block(p, a, b):
    s=read(p); i=s.index(a); j=s.index(b,i)+len(b); return s[i:j]
def code(t): return '```cpp\n'+t.strip('\n')+'\n```\n'
out=open(sys.argv[1]).read()
def rep(m):
    kind,arg=m.group(1),m.group(2)
    if kind=='FILE': return code(read(arg))
    if kind=='FUNC':
        p,sig=arg.split('|',1); return code(func(p,sig))
    if kind=='BLOCK':
        p,a,b=arg.split('|',2); return code(block(p,a,b))
out=re.sub(r'@@(FILE|FUNC|BLOCK) (.*?)@@',rep,out)
open(sys.argv[2],'w').write(out)
