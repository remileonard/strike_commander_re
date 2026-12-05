import sys,capstone,re
d=open(sys.argv[1],'rb').read(); lo=int(sys.argv[2],16); hi=int(sys.argv[3],16); pat=re.compile(sys.argv[4]); n=int(sys.argv[5]) if len(sys.argv)>5 else 6
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
a=lo; prev=[]
while a<hi:
    got=False
    for ins in md.disasm(d[a-0x1000:hi-0x1000],a):
        got=True; prev.append(ins); prev=prev[-n:]
        t=f'{ins.mnemonic} {ins.op_str}'
        if pat.search(t):
            print('----'); [print(f'{p.address:06X}  {p.mnemonic} {p.op_str}') for p in prev]
        a=ins.address+ins.size
    if not got: a+=1
