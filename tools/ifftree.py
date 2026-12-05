# Arbre d'un fichier IFF : FORM / CAT / LIST et chunks, avec les 24 premiers octets de chaque chunk.
# Usage : python3 tools/ifftree.py <fichier.IFF>
import sys,struct
def walk(d,o,e,ind):
    while o+8<=e:
        t=d[o:o+4].decode('latin1'); n=struct.unpack('>I',d[o+4:o+8])[0]
        if t in('FORM','CAT ','LIST'):
            print(' '*ind+t,d[o+8:o+12].decode('latin1'),n); walk(d,o+12,o+8+n,ind+2)
        else:
            b=d[o+8:o+8+min(n,24)]
            print(' '*ind+t,n,b.hex(' ') if not all(32<=c<127 or c==0 for c in b) else repr(b))
        o+=8+n+(n&1)
d=open(sys.argv[1],'rb').read(); walk(d,0,len(d),0)
