# Wings of Glory : scripts EFCT et conditions REQU d une mission de GAMEFLOW.IFF, avec le libellé des sprites
# (LABL) pris dans le fichier des scènes (OPTIONS.IFF). Opcodes bruts (nombre:argument) ; opcodes à argument sur 2 octets : WORD.
# Usage : python3 tools/wog_gameflow_mission.py <GAMEFLOW.IFF> <OPTIONS.IFF> <numéro de MISS>
import struct,sys
g=open(sys.argv[1],'rb').read(); o=open(sys.argv[2],'rb').read()
WORD={0,6,7,9,10,19,50,51,55}
def chunks(d,a,b):
    while a+8<=b:
        t=d[a:a+4].decode('latin1'); n=struct.unpack('>I',d[a+4:a+8])[0]
        if t=='FORM': yield ('FORM:'+d[a+8:a+12].decode('latin1'), a+12, a+8+n)
        else: yield (t, a+8, a+8+n)
        a+=8+n+(n&1)
def ef(b):
    i=0; out=[]
    while i+1<len(b):
        op=b[i]
        if op in WORD and i+2<len(b): v=b[i+1]|b[i+2]<<8; i+=3
        else: v=b[i+1]; i+=2
        out.append(f'{op}:{v}')
    return ' '.join(out)
# labels per option scene
labels={}
top=list(chunks(o,0,len(o)))[0]
for t,a,b in chunks(o,top[1],top[2]):
    if t!='FORM:SCEN': continue
    sid=None
    for t2,a2,b2 in chunks(o,a,b):
        if t2=='INFO': sid=o[a2]
        if t2=='FORM:FORE':
            for t3,a3,b3 in chunks(o,a2,b2):
                if t3=='FORM:SPRT':
                    gid=None; lab=''
                    for t4,a4,b4 in chunks(o,a3,b3):
                        if t4=='SHAP': gid=o[a4]
                        if t4=='LABL': lab=o[a4:b4].split(b'\0')[0].decode('latin1')
                    labels[(sid,gid)]=lab
top=list(chunks(g,0,len(g)))[0]
mi=-1
want=int(sys.argv[3])
for t,a,b in chunks(g,top[1],top[2]):
    if t!='FORM:MISS': continue
    mi+=1
    if mi!=want: continue
    for t2,a2,b2 in chunks(g,a,b):
        if t2=='EFCT': print('MISS',mi,'script:',ef(g[a2:b2]))
        if t2=='FORM:SCEN':
            sid=None
            for t3,a3,b3 in chunks(g,a2,b2):
                if t3=='INFO': sid=g[a3]; print(' SCEN',sid)
                if t3=='FORM:SPRT':
                    sp=None; e=''; r=''
                    for t4,a4,b4 in chunks(g,a3,b3):
                        if t4=='INFO': sp=g[a4]
                        if t4=='EFCT': e=ef(g[a4:b4])
                        if t4=='REQU': r=' '.join(f'{g[k]}:{g[k+1]|g[k+2]<<8}' for k in range(a4,b4-2,3))
                    print('   SPRT',sp,repr(labels.get((sid,sp),'?')),'| REQU',r,'| EFCT',e)
