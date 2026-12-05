import struct,sys
LAYOUT=[('I','f0',1),('I','74',1),('I','f8',1),('I','78',1),('I','7c',0),('I','80',0),('I','100',0),('B','84',0),('B','85',0),('I','88',0),('I','8c',0),('B','90',0),('B','91',0),('B','92',0),('I','94',0),('I','98',0),('I','9c',0),('I','a0',0),('B','a4',0),('B','a5',0),('B','a6',0),('I','a8',0),('I','ac',0),('I','c0',0),('I','c4',0),('I','c8',0),('I','b4',0),('I','b8',0),('I','bc',0),('I','b0',0),('H','118',0)]
def chunk(d,tag):
    i=d.find(tag+b'\x00\x00')
    while d[i-4:i]==b'FORM': i=d.find(tag+b'\x00\x00',i+1)
    n=struct.unpack('>I',d[i+4:i+8])[0]; return d[i+8:i+8+n]
files=sys.argv[1:]
rows=[]
for f in files:
    d=open(f,'rb').read(); j=chunk(d,b'JDYN'); o=0; vals=[]
    for t,off,sh in LAYOUT:
        v=struct.unpack_from('<'+t.replace('I','i'),j,o)[0]; o+=struct.calcsize(t)
        vals.append(v)
    rows.append(vals)
    print(f.split('/')[-1], 'DYNM',chunk(d,b'DYNM').hex(), 'ATMO',chunk(d,b'ATMO').hex(),'STBL',chunk(d,b'STBL').hex(),'THRS',chunk(d,b'THRS').hex(), 'taille JDYN',len(j), 'lu',o)
print('n  champ  ' + '  '.join(f.split('/')[-1][:8] for f in files))
for k,(t,off,sh) in enumerate(LAYOUT):
    vs=[r[k] for r in rows]
    txt=[]
    for v in vs:
        if t=='I': txt.append(f'{v} ({v/256:.3f})' if not sh else f'{v} (entier)')
        else: txt.append(str(v))
    print(f'{k+1:2} +{off:4} {t}  ' + ' | '.join(txt))
