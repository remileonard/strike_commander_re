# Wings of Glory : compte des opcodes des scripts EFCT d'un fichier IFF (GAMEFLOW.IFF) ; avec un 2e argument n,
# affiche aussi les n premiers scripts (chemin des FORM, puis couples opcode/argument).
# Usage : python3 tools/wog_efct_stats.py <GAMEFLOW.IFF> [n]
import struct,sys,collections
d=open(sys.argv[1],'rb').read()
WORD={0,6,7,9,10,19,50,51,55}
cnt=collections.Counter(); scripts=[]
def ef(b,ctx):
    i=0; out=[]
    while i+1<len(b):
        op=b[i]
        if op in WORD and i+2<len(b): v=b[i+1]|b[i+2]<<8; i+=3
        else: v=b[i+1]; i+=2
        cnt[op]+=1; out.append((op,v))
    scripts.append((ctx,out))
def walk(o,e,ctx):
    while o+8<=e:
        t=d[o:o+4].decode('latin1'); n=struct.unpack('>I',d[o+4:o+8])[0]
        if t=='FORM':
            sub=d[o+8:o+12].decode('latin1'); c=ctx+[sub]
            if sub in('MISS','SCEN','SPRT'): c=ctx+[sub+'?']
            walk(o+12,o+8+n,c)
        elif t=='EFCT': ef(d[o+8:o+8+n],'/'.join(ctx))
        o+=8+n+(n&1)
walk(0,len(d),[])
for k in sorted(cnt): print(k,cnt[k])
if len(sys.argv)>2:
    for c,s in scripts[:int(sys.argv[2])]: print(c,s)
