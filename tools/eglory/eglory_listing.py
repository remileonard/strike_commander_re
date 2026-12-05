"""Listing complet d'EGLORY.EXE (programme du vol de Wings of Glory, Phar Lap, 32 bits) : source/eglory.asm.

Le programme n'a pas de base IDA. Ce script part de l'image décompactée par p3.py (ou de l'exécutable lui-même) et
écrit un listing lisible, à garder dans le dépôt pour ne pas refaire le désassemblage à chaque séance :

- parcours du code à partir du point d'entrée, de chaque début de fonction « push ebp / mov ebp, esp », de chaque
  cible d'appel ou de saut et des tables de sauts (« jmp dword ptr [reg*4 + table] ») ;
- étiquettes sub_XXXXX (cible d'un call ou début de fonction) et loc_XXXXX (cible d'un saut), XXXXX = adresse du
  code ; noms proposés d'analysis/wings/eglory/proposed_names.json (EGLORY.EXE) et aides arithmétiques mis à la
  place ;
- une adresse de l'image citée par une instruction reçoit un commentaire : chaîne pointée, ou nom de la fonction ;
- les octets qui ne sont pas du code sont écrits en db, les chaînes de caractères reconnues en clair ;
- chaque ligne commence par l'adresse du code (offset dans l'image + 1000h), comme dans les documents.

Usage : python3 tools/eglory/eglory_listing.py <EGLORY.EXE ou image décompactée> [sortie, défaut source/eglory.asm]
Demande capstone (pip install capstone).
"""
import json
import os
import re
import struct
import sys

import capstone

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
BASE = 0x1000
# Point d'entrée lu dans l'en-tête P3 (eip) ; repris s'il n'y a que l'image
DEFAULT_ENTRY = 0xA3230
# Aides arithmétiques reconnues à la lecture du modèle de vol (tools/eglory/README.md § 4)
HELPERS = {
    0x15D98: 'Fix_Div_15D98',
    0x15DAB: 'Fix_Mul_15DAB',
    0x15E0E: 'Math_Cos_15E0E',
    0x164BC: 'Math_Random_164BC',
    0x15CCC: 'Math_Chance_15CCC',
}
JUMP_TABLE = re.compile(r'^dword ptr (?:[a-z]s:)?\[(?:e[a-z]{2}\*4 \+ )?0x([0-9a-f]+)(?: \+ e[a-z]{2}\*4)?\]$')
ADDRESS = re.compile(r'0x([0-9a-f]{4,6})\b')


def load_image(path):
    data = open(path, 'rb').read()
    start = data.find(b'P3\x01\x00')
    if start < 0:
        return data, DEFAULT_ENTRY
    header = data[start:start + 0x180]
    image_offset = struct.unpack_from('<I', header, 0x26)[0]
    image_size = struct.unpack_from('<I', header, 0x2A)[0]
    entry = struct.unpack_from('<I', header, 0x68)[0]
    flags = struct.unpack_from('<H', header, 0x72)[0]
    packed = data[start + image_offset:start + image_offset + image_size]
    if not flags & 1:
        return packed, entry
    out = bytearray()
    i = 0
    while i + 2 <= len(packed):
        n = struct.unpack_from('<H', packed, i)[0]
        i += 2
        if n & 0x8000:
            k = packed[i]
            i += 1
            pattern = packed[i:i + k]
            i += k
            n &= 0x7FFF
            out += (pattern * (n // k + 1))[:n] if k else bytes(n)
        else:
            out += packed[i:i + n]
            i += n
    return bytes(out), entry


def proposed_names():
    names = dict(HELPERS)
    path = os.path.join(ROOT, 'analysis', 'wings', 'eglory', 'proposed_names.json')
    if os.path.exists(path):
        with open(path, encoding='utf-8') as f:
            for name, entry in json.load(f).items():
                if entry.get('exe') == 'EGLORY.EXE':
                    names[int(entry['address'], 16)] = name
    return names


def read_string(image, address):
    off = address - BASE
    if off < 0 or off >= len(image):
        return None
    end = image.find(b'\0', off, off + 200)
    if end < 0 or end - off < 4:
        return None
    raw = image[off:end]
    if not all(32 <= c < 127 or c in (9, 10, 13) for c in raw):
        return None
    return raw.decode('latin1')


class Listing:
    def __init__(self, image, entry):
        self.image = image
        self.end = BASE + len(image)
        self.entry = entry
        self.md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32)
        self.md.skipdata = False
        self.code = {}
        self.owner = bytearray(len(image))
        self.subs = set()
        self.locs = set()
        self.tables = {}
        # le code s'arrête avant les données : dernier début de fonction trouvé, puis fin de cette fonction
        self.code_end = self.end

    def in_image(self, address):
        return BASE <= address < self.end

    def walk(self, seeds):
        todo = list(seeds)
        while todo:
            address = todo.pop()
            while self.in_image(address) and address not in self.code:
                off = address - BASE
                if self.owner[off]:
                    break
                ins = next(self.md.disasm(self.image[off:off + 16], address), None)
                if ins is None:
                    break
                if any(self.owner[off:off + ins.size]) or ins.bytes[:2] == b'\x00\x00':
                    break
                self.code[address] = ins
                for k in range(ins.size):
                    self.owner[off + k] = 1
                mnemonic = ins.mnemonic
                target = None
                if ins.op_str.startswith('0x') and (mnemonic == 'call' or mnemonic.startswith('j') or mnemonic.startswith('loop')):
                    target = int(ins.op_str, 16)
                if mnemonic == 'call':
                    if target is not None and self.in_image(target):
                        self.subs.add(target)
                        todo.append(target)
                elif mnemonic.startswith('j') or mnemonic.startswith('loop'):
                    if target is not None and self.in_image(target):
                        self.locs.add(target)
                        todo.append(target)
                    if mnemonic == 'jmp':
                        match = JUMP_TABLE.match(ins.op_str)
                        if match:
                            todo.extend(self.jump_table(int(match.group(1), 16)))
                        break
                if mnemonic in ('ret', 'retf', 'iret', 'iretd', 'hlt'):
                    break
                address += ins.size

    def plausible(self, address):
        # une amorce trouvée par heuristique n'est gardée que si le décodage linéaire arrive à un ret, un jmp ou du
        # code déjà lu, ou donne 24 instructions valides d'affilée, sans instruction invalide ni « 00 00 »
        # (add byte ptr [eax], al : des zéros, pas du code)
        off = address - BASE
        count = 0
        for ins in self.md.disasm(self.image[off:off + 1024], address):
            count += 1
            if count >= 24:
                return True
            if self.owner[ins.address - BASE]:
                return ins.address in self.code
            if ins.bytes[:2] == b'\x00\x00':
                return False
            if ins.mnemonic in ('ret', 'jmp'):
                return True
        return False

    def jump_table(self, table):
        # entrées lues jusqu'à la première qui ne pointe pas dans le code ; les octets de la table sont marqués comme
        # données (2) pour qu'aucune passe ne les décode
        targets = []
        off = table - BASE
        while 0 <= off and off + 4 <= len(self.image) and len(targets) < 512:
            if any(self.owner[off:off + 4]):
                break
            value = struct.unpack_from('<I', self.image, off)[0]
            if not (BASE <= value < self.code_end):
                break
            targets.append(value)
            self.locs.add(value)
            off += 4
        if targets:
            for k in range(len(targets) * 4):
                self.owner[table - BASE + k] = 2
            self.tables[table] = len(targets)
        return targets

    def run(self):
        prologues = [m.start() + BASE for m in re.finditer(b'\x55\x89\xe5', self.image)]
        self.subs.update(prologues)
        self.subs.add(self.entry)
        # le point d'entrée d'abord, puis chaque début de fonction pas encore couvert, dans l'ordre des adresses : un
        # motif 55 89 E5 tombé au milieu d'une instruction déjà lue est ainsi écarté
        self.walk([self.entry])
        for address in prologues:
            if not self.owner[address - BASE]:
                self.walk([address])
            else:
                if address not in self.code:
                    self.subs.discard(address)
        last = max(self.code) if self.code else BASE
        self.code_end = last + self.code[last].size
        # passes suivantes, répétées tant qu'elles trouvent du code :
        # 1. un dword aligné des données qui pointe dans le code (table de méthodes, pointeur de fonction) ;
        # 2. ce qui suit un ret ou un jmp (après le bourrage de nop) : fonction sans prologue push ebp, appelée par
        #    pointeur, ou branche atteinte par un saut que le parcours ne résout pas (jmp eax).
        for _ in range(8):
            found = []
            for off in range(0, len(self.image) - 3, 4):
                if self.owner[off]:
                    continue
                value = struct.unpack_from('<I', self.image, off)[0]
                if BASE <= value < self.code_end and not self.owner[value - BASE] and self.plausible(value):
                    found.append(value)
                    self.subs.add(value)
            for address, ins in list(self.code.items()):
                if ins.mnemonic not in ('ret', 'jmp'):
                    continue
                nxt = address + ins.size
                while nxt < self.code_end and self.image[nxt - BASE] == 0x90 and not self.owner[nxt - BASE]:
                    nxt += 1
                if nxt < self.code_end and not self.owner[nxt - BASE] and self.plausible(nxt):
                    found.append(nxt)
                    if ins.mnemonic == 'ret':
                        self.subs.add(nxt)
                    else:
                        self.locs.add(nxt)
            before = len(self.code)
            for address in sorted(set(found)):
                if not self.owner[address - BASE]:
                    self.walk([address])
            if len(self.code) == before:
                break

    def write(self, out_path, names):
        def label(address):
            if address in names:
                return names[address]
            if address in self.subs:
                return 'sub_%05X' % address
            if address in self.locs:
                return 'loc_%05X' % address
            if address in self.tables:
                return 'jpt_%05X' % address
            return None

        lines = [
            '; Listing d\'EGLORY.EXE (programme du vol de Wings of Glory, extenseur Phar Lap, code 32 bits)',
            '; produit par tools/eglory/eglory_listing.py (capstone). Pas de base IDA.',
            '; Adresse en tête de ligne = adresse du code = offset dans l\'image décompactée + 1000h.',
            '; sub_XXXXX = cible d\'appel ou début de fonction, loc_XXXXX = cible de saut ; noms proposés :',
            '; analysis/wings/eglory/proposed_names.json et tools/eglory/README.md § 4.',
            '; Point d\'entrée : %s' % (label(self.entry) or ('%05X' % self.entry)),
            '',
        ]
        address = BASE
        data_run = []

        def flush():
            if not data_run:
                return
            start = data_run[0]
            chunk = self.image[start - BASE:data_run[-1] - BASE + 1]
            i = 0
            while i < len(chunk):
                text = read_string(self.image, start + i)
                if text is not None and (start + i == BASE or self.image[start + i - BASE - 1] == 0):
                    lab = label(start + i)
                    if lab:
                        lines.append('%s:' % lab)
                    lines.append('%06X  db %s, 0' % (start + i, json.dumps(text)))
                    i += len(text.encode('latin1')) + 1
                    continue
                piece = chunk[i:i + 16]
                stop = len(piece)
                for k in range(1, len(piece)):
                    if label(start + i + k) or read_string(self.image, start + i + k) and chunk[i + k - 1] == 0:
                        stop = k
                        break
                piece = piece[:stop]
                lab = label(start + i)
                if lab:
                    lines.append('%s:' % lab)
                lines.append('%06X  db %s' % (start + i, ', '.join('%02Xh' % b for b in piece)))
                i += len(piece)
            data_run.clear()

        while address < self.end:
            count = self.tables.get(address)
            if count:
                flush()
                lines.append('%s:' % label(address))
                for k in range(count):
                    value = struct.unpack_from('<I', self.image, address - BASE + 4 * k)[0]
                    lines.append('%06X  dd %s' % (address + 4 * k, label(value) or '%05Xh' % value))
                address += 4 * count
                continue
            ins = self.code.get(address)
            if ins is None:
                data_run.append(address)
                address += 1
                continue
            flush()
            lab = label(address)
            if lab:
                if address in self.subs or address in names:
                    lines.append('')
                    lines.append('; ' + '-' * 70)
                lines.append('%s:' % lab)
            text = ins.op_str
            comments = []

            def rename(match):
                value = int(match.group(1), 16)
                name = label(value)
                if name:
                    return name
                string = read_string(self.image, value)
                if string is not None and self.in_image(value):
                    comments.append(json.dumps(string[:60]))
                return match.group(0)

            text = ADDRESS.sub(rename, text)
            line = '%06X  %-7s %s' % (address, ins.mnemonic, text)
            if comments:
                line = '%-60s ; %s' % (line, ' '.join(comments))
            lines.append(line.rstrip())
            address += ins.size
        flush()
        with open(out_path, 'w', encoding='ascii', errors='backslashreplace') as f:
            f.write('\n'.join(lines) + '\n')
        return len(lines)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    image, entry = load_image(sys.argv[1])
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, 'source', 'eglory.asm')
    listing = Listing(image, entry)
    listing.run()
    count = listing.write(out, proposed_names())
    covered = sum(1 for b in listing.owner if b == 1)
    print('%d lignes -> %s ; %d instructions, %d fonctions, %d octets de code sur %d' % (
        count, out, len(listing.code), len(listing.subs), covered, len(image)))


if __name__ == '__main__':
    main()
