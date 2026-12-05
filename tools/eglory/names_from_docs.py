"""Relève les noms de fonctions proposés pour le programme du vol de Wings of Glory (GLORY.EXE, EGLORY.EXE) dans les
documents d'analysis/wings/ et les range dans analysis/wings/eglory/proposed_names.json.

Ce programme n'a pas de base IDA : les noms ne vivent que dans les documents. Un nom est de la forme
Categorie_Role_ADRESSE (adresse du code = offset dans l'image décompactée par p3.py + 1000h). Les noms déjà connus de
WINGS_OF.EXE (analysis/wings/known_functions.json) ou de STRIKE.EXE sont écartés.

Usage : python3 tools/eglory/names_from_docs.py
"""
import json
import os
import re

ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
WINGS = os.path.join(ROOT, 'analysis', 'wings')
NAME = re.compile(r'\b([A-Z][A-Za-z0-9]+_[A-Za-z0-9_]+_([0-9A-F]{5}))\b')
# README : seules les sections 7 et 8 portent sur GLORY.EXE ; les documents IMPL_WOG_PHYSIQUE, IMPL_WOG_ARMES,
# IMPL_WOG_IA et WOG_IA portent sur EGLORY.EXE (GLORY.EXE anglais)
SOURCES = [
    ('README.md', 'GLORY.EXE', '## 7.', '## 9.'),
    ('IMPL_WOG_PHYSIQUE.md', 'EGLORY.EXE', None, None),
    ('IMPL_WOG_ARMES.md', 'EGLORY.EXE', None, None),
    ('WOG_IA.md', 'EGLORY.EXE', None, None),
    ('IMPL_WOG_IA.md', 'EGLORY.EXE', None, None),
]


def known_names():
    names = set()
    for path in (os.path.join(WINGS, 'known_functions.json'), os.path.join(ROOT, 'analysis', 'known_functions.json')):
        with open(path, encoding='utf-8') as f:
            for entry in json.load(f).values():
                names.add(entry.get('new_name', ''))
    return names


def main():
    known = known_names()
    found = {}
    for doc, exe, start, end in SOURCES:
        with open(os.path.join(WINGS, doc), encoding='utf-8') as f:
            lines = f.read().split('\n')
        inside = start is None
        for number, line in enumerate(lines, 1):
            if start is not None and line.startswith(start):
                inside = True
            if end is not None and line.startswith(end):
                inside = False
            if not inside:
                continue
            for m in NAME.finditer(line):
                name = m.group(1)
                if name in known:
                    continue
                entry = found.setdefault(name, {'address': m.group(2), 'exe': exe, 'cited_in': []})
                ref = '%s:%d' % (doc, number)
                if ref not in entry['cited_in']:
                    entry['cited_in'].append(ref)
    out = os.path.join(WINGS, 'eglory', 'proposed_names.json')
    with open(out, 'w', encoding='utf-8') as f:
        json.dump(dict(sorted(found.items(), key=lambda kv: kv[1]['address'])), f, ensure_ascii=False, indent=1)
    print('%d noms -> %s' % (len(found), out))


if __name__ == '__main__':
    main()
