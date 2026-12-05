import sys,struct
d=open(sys.argv[1],'rb').read()
for t in sys.argv[2:]:
    t=int(t,16); out=[]
    for i in range(len(d)-5):
        if d[i]==0xe8:
            r=struct.unpack_from('<i',d,i+1)[0]
            if i+0x1000+5+r==t: out.append(hex(i+0x1000))
    print(hex(t),out[:30])
