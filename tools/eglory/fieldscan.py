import sys,capstone,re,collections
d=open(sys.argv[1],'rb').read()
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
# offset -> attendu (taille)
want={0x84:'byte',0x85:'byte',0x90:'byte',0x91:'byte',0x92:'byte',0xa4:'byte',0xa5:'byte',0xa6:'byte',0x118:'word',
      0x78:'dword',0x7c:'dword',0x80:'dword',0x88:'dword',0x8c:'dword',0x94:'dword',0x98:'dword',0x9c:'dword',0xa0:'dword',
      0xa8:'dword',0xac:'dword',0xb0:'dword',0xb4:'dword',0xb8:'dword',0xbc:'dword',0xc0:'dword',0xc4:'dword',0xc8:'dword',
      0xf0:'dword',0xf4:'dword',0xf8:'dword',0xfc:'dword',0x100:'dword'}
func=None; hits=collections.defaultdict(list)
a=0x1000; hi=0xB8000
while a<hi:
    got=False
    for ins in md.disasm(d[a-0x1000:hi-0x1000],a):
        got=True
        if d[ins.address-0x1000:ins.address-0x1000+3]==b'\x55\x89\xe5': func=ins.address
        for m in re.finditer(r'(byte|word|dword) ptr \[(e[a-z]{2}) \+ 0x([0-9a-f]+)\]',ins.op_str):
            o=int(m.group(3),16)
            if o in want and want[o]==m.group(1):
                hits[func].append((o,ins.address,ins.mnemonic+' '+ins.op_str))
        a=ins.address+ins.size
    if not got: a+=1
for f,h in sorted(hits.items(), key=lambda x:x[0] or 0):
    offs=sorted(set(o for o,_,_ in h))
    if len(offs)>=2 and not (0x74000<=(f or 0)<0x7c000):
        print(hex(f or 0), [hex(o) for o in offs])
