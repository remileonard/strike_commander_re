import struct,sys
d=open(sys.argv[1],'rb').read()
b=d.find(b'P3\x01\x00')
h=d[b:b+0x180]
u=lambda o,f='<I': struct.unpack_from(f,h,o)[0]
info=dict(hdr=u(4,'<H'),filesize=u(6),rtp=u(0xC),reloc=u(0x14),relocsz=u(0x18),seg=u(0x1C),segsz=u(0x20),img=u(0x26),imgsz=u(0x2A),minx=u(0x56),maxx=u(0x5A),base=u(0x5E),esp=u(0x62),eip=u(0x68),flags=u(0x72,'<H'),memreq=u(0x74))
for k,v in info.items(): print(k,hex(v))
img=d[b+info['img']:b+info['img']+info['imgsz']]
out=bytearray(); i=0
if info['flags']&1:
    while i+2<=len(img):
        n=struct.unpack_from('<H',img,i)[0]; i+=2
        if n&0x8000:
            k=img[i]; i+=1; pat=img[i:i+k] if k else b''; i+=k
            n&=0x7FFF
            out+= (pat*(n//k+1))[:n] if k else bytes(n)
        else:
            out+=img[i:i+n]; i+=n
else: out=bytearray(img)
print('decompacte',len(out))
open(sys.argv[2],'wb').write(out)
