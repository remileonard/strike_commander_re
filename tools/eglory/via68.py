import sys,capstone,re,collections
d=open(sys.argv[1],'rb').read(); lo=int(sys.argv[2],16); hi=int(sys.argv[3],16)
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
a=lo; regs={}; func=None; out=collections.defaultdict(list)
while a<hi:
    got=False
    for ins in md.disasm(d[a-0x1000:hi-0x1000],a):
        got=True
        if d[ins.address-0x1000:ins.address-0x1000+3]==b'\x55\x89\xe5': func=ins.address; regs={}
        t=f'{ins.mnemonic} {ins.op_str}'
        m=re.match(r'mov (e[a-z]{2}), dword ptr \[e[a-z]{2} \+ 0x68\]$',t)
        for r,(age) in list(regs.items()):
            regs[r]=age+1
            if age>12: del regs[r]
        for m2 in re.finditer(r'\[(e[a-z]{2}) \+ 0x([0-9a-f]+)\]',ins.op_str):
            r=m2.group(1); o=int(m2.group(2),16)
            if r in regs and o not in (0x28,0) :
                out[func].append(f'{ins.address:06X} {t}')
        if m: regs[m.group(1)]=0
        else:
            m3=re.match(r'(mov|lea|add|sub|xor|movsx|movzx|pop|imul|and|or|shl|sar|neg) (e[a-z]{2})',t)
            if m3 and m3.group(2) in regs: del regs[m3.group(2)]
        a=ins.address+ins.size
    if not got: a+=1
for f in sorted(out, key=lambda x:x or 0):
    print('== fonction', hex(f or 0))
    for l in out[f][:15]: print('  ',l)
