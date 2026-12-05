import sys,capstone
d=open(sys.argv[1],'rb').read(); lo=int(sys.argv[2],16); hi=int(sys.argv[3],16)
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
a=lo; prev=[]
while a<hi:
    got=False
    for ins in md.disasm(d[a-0x1000:hi-0x1000],a):
        got=True; prev.append(ins); prev=prev[-5:]
        if ins.mnemonic=='call' and 'ptr [e' in ins.op_str:
            for p in prev[:-1]:
                if p.mnemonic=='mov' and '+ 0x28]' in p.op_str:
                    print(hex(ins.address), p.op_str,'|', ins.op_str); break
        a=ins.address+ins.size
    if not got: a+=1
