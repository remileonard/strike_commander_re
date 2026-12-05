import sys,capstone,re
d=open(sys.argv[1],'rb').read(); lo=int(sys.argv[2],16); hi=int(sys.argv[3],16)
offs=set(int(x,16) for x in sys.argv[4].split(','))
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32); md.detail=False
func=None; res={}
a=lo
while a<hi:
    got=False
    for ins in md.disasm(d[a-0x1000:hi-0x1000],a):
        got=True
        b=d[ins.address-0x1000:ins.address-0x1000+3]
        if b==b'\x55\x89\xe5': func=ins.address
        for m in re.finditer(r'\[(e[a-z]{2}) \+ 0x([0-9a-f]+)\]',ins.op_str):
            o=int(m.group(2),16)
            if o in offs:
                res.setdefault(o,[]).append((ins.address,func,f'{ins.mnemonic} {ins.op_str}'))
        a=ins.address+ins.size
    if not got: a+=1
for o in sorted(res):
    print(f'== +{o:x} : {len(res[o])} acces')
    for addr,f,t in res[o][:12]:
        print(f'   {addr:06X} (fonction {f:06X})  {t}' if f else f'   {addr:06X}  {t}')
