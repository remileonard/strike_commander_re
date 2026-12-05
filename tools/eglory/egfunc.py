import sys,capstone
# désassemble une fonction jusqu'au premier ret suivi d'un début de fonction (push ebp / mov ebp, esp) ou de nop
d=open(sys.argv[1],'rb').read(); a=int(sys.argv[2],16)
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
off=a-0x1000; out=[]; calls=set()
for ins in md.disasm(d[off:off+40000],a):
    out.append(f'{ins.address:06X}  {ins.mnemonic:6} {ins.op_str}')
    if ins.mnemonic=='call': calls.add(ins.op_str)
    if ins.mnemonic=='ret':
        nxt=d[ins.address+1-0x1000:ins.address+8-0x1000]
        k=0
        while k<len(nxt) and nxt[k]==0x90: k+=1
        if nxt[k:k+3]==b'\x55\x89\xe5': break
print('\n'.join(out))
print('; appels :',' '.join(sorted(calls)),file=sys.stderr)
print('; instructions :',len(out),file=sys.stderr)
