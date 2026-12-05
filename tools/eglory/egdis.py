import sys,capstone
d=open(sys.argv[1],'rb').read()
a=int(sys.argv[2],16); n=int(sys.argv[3]) if len(sys.argv)>3 else 60
md=capstone.Cs(capstone.CS_ARCH_X86,capstone.CS_MODE_32)
off=a-0x1000
for ins in md.disasm(d[off:off+n*8],a):
    print(f'{ins.address:06X}  {ins.mnemonic:6} {ins.op_str}')
    n-=1
    if n<=0: break
