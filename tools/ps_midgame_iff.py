#!/usr/bin/env python3
"""
ps_midgame_iff.py — écrit l'introduction et les 5 fins de Pacific Strike dans le format des cinématiques de
libRealSpace (celui de SCAnimationArchive, lu par SCAnimationPlayer ; même format que resources/MID_1.IFF).
Lecture du jeu : analysis/pacific/PACIFIC_CINEMATIQUES.md, § 11 (introduction) et § 12 (fin du jeu).

    python3 tools/ps_midgame_iff.py --donnees <DATA de PACIFIC.DAT> <dossier de sortie> [--rendu]

Fichiers écrits :
    PS_INTRO_1.IFF     titres, panorama, scènes 2 à 5     puis conversation 182 (lecteur de conversations)
    PS_INTRO_2.IFF     dernière scène                     puis conversation 183
    PS_ENDING_1.IFF … PS_ENDING_5.IFF                      argument 1 à 5 de PLAY_ENDING

Conventions (à porter dans libRealSpace, voir le document) :
  - une entrée de PAK qui est elle-même une archive se désigne par « <archive>#<entrée> » ; le numéro d'entrée du
    calque est alors la suite d'images dans cette archive (INTRO.PAK, ENDGAME.PAK, banques de STRTSPCH.PAK) ;
  - les sous-titres sont des TEXE de clé « STRTTEXT » ou « ENDTEXTn » (chunks TEXT de FORM BEGN, dans l'ordre).
Chaque image du jeu qui s'ajoute à l'écran sans effacement devient un calque qui reste affiché jusqu'à la fin du
plan ; le fichier efface l'écran à chaque image et redessine ces calques dans l'ordre.

--rendu : écrit aussi un GIF par fichier, dessiné à partir du contenu des plans (contrôle).
"""
import argparse
import json
import os
import random
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import midgame_iff  # noqa: E402
import sc_data  # noqa: E402
from ps_midgame_render import sub_pak  # noqa: E402

MID = '..\\..\\DATA\\MIDGAMES\\'
GF = '..\\..\\DATA\\GAMEFLOW\\'
INTRO = MID + 'INTRO.PAK'
INTRO_PAL = MID + 'INTRO.PAL'
ENDGAME = MID + 'ENDGAME.PAK'
ENDGAME_PAL = MID + 'ENDGAME.PAL'
SPEECH = GF + 'STRTSPCH.PAK'
MUSIC_KEEP = 255
MUSIC_STOP = 254
SUBTITLE_Y = 160
SUBTITLE_COLOUR = 45

DATA = None
VOICE_SECONDS = {}


# ---------------------------------------------------------------------------
# Données

def local_path(archive):
    base = archive.split('#')[0].replace('..\\..\\DATA\\', '').replace('\\', '/')
    return os.path.join(DATA, base)


_suites = {}


def suites(archive):
    """Suites d'images d'une archive, ou de l'archive contenue dans l'entrée « #k »."""
    if archive not in _suites:
        path = local_path(archive)
        if '#' in archive:
            k = int(archive.split('#')[1])
            _suites[archive] = sub_pak(sc_data.pak_entry(path, k))
        else:
            d, ents = sc_data.pak_entries(path)
            _suites[archive] = [sc_data.pak_entry(path, k) for k in range(len(ents))]
    return _suites[archive]


def count(archive, entry):
    return len(sc_data.shape_images(suites(archive)[entry]))


def voice_seconds(bank, rank):
    return VOICE_SECONDS.get(f'{bank}/{rank}', 0.0)


# ---------------------------------------------------------------------------
# Plans

class Shot:
    """Un plan : images du jeu à une cadence en tops de 60 Hz. Les calques « posés » restent jusqu'à la fin."""

    def __init__(self, ticks, palettes, music=MUSIC_KEEP, fade=0, wait=False, note=''):
        self.ticks = ticks
        self.palettes = palettes
        self.music = music
        self.fade = fade
        self.wait = wait
        self.note = note
        self.frames = []
        self.sounds = []
        self.stamps = []
        self.subtitle = None
        self.current = None
        self.serial = 0

    def frame(self):
        self.current = []
        self.frames.append(self.current)
        for s in self.stamps:
            self.current.append(dict(s))
        if self.subtitle:
            self.current.append(dict(self.subtitle))

    def item(self, key, archive, entry, image, x, y, clip=None):
        return {'key': key, 'kind': 'image', 'res': ('pak', archive, entry), 'image': image, 'x': x, 'y': y,
                'auto': False, 'clip': clip}

    def draw(self, key, archive, entry, image, x, y, clip=None):
        self.current.append(self.item(key, archive, entry, image, x, y, clip))

    def stamp(self, archive, entry, image, x, y, clip=None):
        """Image ajoutée à l'écran sans effacement : affichée à partir de cette image, jusqu'à la fin du plan."""
        self.serial += 1
        it = self.item(f'pose{self.serial}', archive, entry, image, x, y, clip)
        self.stamps.append(it)
        at = len(self.current)
        for i, x in enumerate(self.current):
            if x['kind'] == 'text':
                at = i
                break
        self.current.insert(at, dict(it))

    def say(self, bank, rank):
        self.sounds.append((len(self.frames) - 1, (f'{SPEECH}#{bank}', rank)))

    def text(self, key, index):
        self.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, index), 'y': SUBTITLE_Y, 'align': 1,
                         'colour': SUBTITLE_COLOUR}
        if self.current is not None and not any(i['kind'] == 'text' for i in self.current):
            self.current.append(dict(self.subtitle))
        elif self.current is not None:
            for i, it in enumerate(self.current):
                if it['kind'] == 'text':
                    self.current[i] = dict(self.subtitle)

    def follow(self, ticks, palettes, **kw):
        """Plan suivant qui garde les calques posés et le sous-titre."""
        s = Shot(ticks, palettes, **kw)
        s.stamps = [dict(x) for x in self.stamps]
        s.subtitle = dict(self.subtitle) if self.subtitle else None
        s.serial = self.serial
        return s


def hold(prev, ticks, palettes=None, **kw):
    """Plan d'une image fixe (la dernière du plan précédent) pendant `ticks` tops."""
    s = prev.follow(ticks, palettes if palettes is not None else list(prev.palettes), **kw)
    s.frame()
    for it in prev.frames[-1]:
        if not it['key'].startswith('pose') and it['kind'] != 'text':
            s.current.append(dict(it))
    return s


def play_animations(shot, archive, entries, x=0, y=24):
    """Intro_PlayAnimations_D5548 et pareils : suites jouées l'une après l'autre, posées sans effacement."""
    for e in entries:
        for im in range(count(archive, e)):
            shot.frame()
            shot.stamp(archive, e, im, x, y)


# ---------------------------------------------------------------------------
# Introduction (§ 11)

def intro_part1():
    shots = []
    pal = lambda k: [(INTRO_PAL, k)]  # noqa: E731
    sc0 = f'{INTRO}#0'
    # Titres : image 0 en fondu depuis le noir (4 attentes du balayage par étape), puis vers le noir.
    s = Shot(1, pal(0), music=0, fade=4, note='titre 1 (fondu vers le noir ensuite : non exprimé)')
    for _ in range(int(63 * 4 * 60 / 70)):
        s.frame()
        s.draw('titre', sc0, 0, 0, 0, 0)
    shots.append(s)
    s = Shot(1, pal(0), fade=4, note='titre 2')
    for _ in range(int(63 * 4 * 60 / 70)):
        s.frame()
        s.draw('titre', sc0, 1, 0, 0, 0)
    shots.append(s)
    s2 = hold(s, 1, pal(0), wait=True, note='voix 0 puis fondu vers le noir (non exprimé), attente de la voix')
    s2.say(0, 0)
    shots.append(s2)
    shots.append(pause(s2, black=True))
    # Panorama : c de 320 à 0, 4 tops par image.
    sc1 = f'{INTRO}#1'
    s = Shot(4, pal(1), fade=5, note='panorama (gris puis couleur dans le jeu : couleur seule ici)')
    events = {305: ('voix', 0, 1), 270: ('texte', 0), 240: ('voix', 0, 4), 210: ('texte', 1), 200: ('voix', 0, 5),
              150: ('texte', 2), 135: ('voix', 0, 9), 70: ('texte', 3), 60: ('voix', 0, 10)}
    for c in range(320, -1, -1):
        s.frame()
        s.draw('panorama0', sc1, 0, 0, c - 320, 24)
        s.draw('panorama1', sc1, 1, 0, c, 24)
        ev = events.get(c)
        if ev and ev[0] == 'voix':
            s.say(ev[1], ev[2])
        elif ev:
            s.text('STRTTEXT', ev[1])
    shots.append(s)
    shots.append(pause(s))
    # Scènes 2 à 5 : 8 tops par image, voix au début, attente de la voix.
    scenes = [(2, 2, 4, {}), (3, 3, 5, {}), (4, 6, 6, {27: ('texte', 7), 35: ('voix', 0, 7)}),
              (5, 8, 8, {31: ('voix', 3, 7)})]
    for entry, slot, sub, ev in scenes:
        arch = f'{INTRO}#{entry}'
        s = Shot(8, pal(entry), wait=True, note=f'scène {entry}')
        n = 0
        for e in range(len(suites(arch))):
            for im in range(count(arch, e)):
                s.frame()
                s.stamp(arch, e, im, 0, 24)
                if n == 0:
                    s.say(0, slot)
                    s.text('STRTTEXT', sub)
                n += 1
                if n in ev:
                    if ev[n][0] == 'voix':
                        s.say(ev[n][1], ev[n][2])
                    else:
                        s.text('STRTTEXT', ev[n][1])
        shots.append(s)
        shots.append(pause(s))
    return shots


def pause(prev, black=False):
    """Pause de 50 tops entre deux étapes (scènes préchargées)."""
    if black:
        s = Shot(50, [], note='pause, écran noir')
        s.frame()
        return s
    s = hold(prev, 50, note='pause')
    s.subtitle = None
    s.frames[-1] = [it for it in s.frames[-1] if it['kind'] != 'text']
    return s


def intro_part2():
    a7 = f'{INTRO}#7'
    a6 = f'{INTRO}#6'
    s = Shot(8, [(INTRO_PAL, 7)], wait=False, note='dernière scène, palette 7')
    n = 0
    shots = [s]
    for arch in (a7, a6):
        for e in range(len(suites(arch))):
            for im in range(count(arch, e)):
                if n == 36:
                    s = s.follow(8, [(INTRO_PAL, 6)], wait=False, note='dernière scène, palette 6')
                    shots.append(s)
                s.frame()
                s.stamp(arch, e, im, 0, 24)
                if n == 0:
                    s.say(3, 0)
                if n == 27:
                    s.say(3, 1)
                if n == 58:
                    s.say(3, 2)
                n += 1
    s.wait = True
    return shots


# ---------------------------------------------------------------------------
# Fin du jeu (§ 12)

def epal(k):
    return [(ENDGAME_PAL, k)]


def ending_sky(key, white):
    """Ending_PlaySkyPan_E2AE4 : entrée 6, nuages en trois plans, 100 images de 9 tops."""
    arch = f'{ENDGAME}#6'
    s = Shot(9, epal(6), fade=0 if white else 3,
             note='ciel' + (' (fondu depuis le blanc dans le jeu : non exprimé)' if white else '') +
             ', fondu vers le noir ensuite (non exprimé)')
    for f in range(100):
        s.frame()
        s.draw('fond', arch, 0, 0, 0, 24)
        s.draw('nuage2', arch, 1, 2, 320 - f, 110)
        s.draw('nuage1', arch, 1, 1, 325 - 2 * f, 105)
        s.draw('nuage0', arch, 1, 0, 320 - 3 * f, 125)
        if f == 10:
            s.text(key, 0)
        if f == 55:
            s.text(key, 1)
    return [s]


def first_then_animations(key, entry, sub, wait_ticks, voice=None):
    """Ending_PlayEntry1_E1DC9 / Ending_PlayEntry4_E1FFD : 1re image en fondu, attente, puis les suites."""
    arch = f'{ENDGAME}#{entry}'
    s = Shot(wait_ticks, epal(entry), fade=1, note=f'entrée {entry}, première image')
    s.frame()
    s.text(key, sub)
    s.draw('premiere', arch, 0, 0, 0, 24)
    s2 = s.follow(8, epal(entry), note=f'entrée {entry}, animations')
    play_animations(s2, arch, range(len(suites(arch))))
    if voice:
        s2.sounds = [(0, (f'{SPEECH}#{voice[0]}', voice[1]))]
    return [s, s2]


def animations_only(key, entry, sub=None, note=''):
    """Ending_PlayEntry2_E1C1D, Ending_PlayEntry7_E2DBF : suites de l'entrée, palette envoyée d'un coup."""
    arch = f'{ENDGAME}#{entry}'
    s = Shot(8, epal(entry), note=f'entrée {entry}{note}')
    if sub is not None:
        s.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, sub), 'y': SUBTITLE_Y, 'align': 1,
                      'colour': SUBTITLE_COLOUR}
    play_animations(s, arch, range(len(suites(arch))))
    return [s]


def ending_sealed(key):
    """Ending_PlaySealedAway_E2229 : entrée 9, puis entrée 5 (trois plans qui glissent, puis animations)."""
    out = first_then_animations(key, 9, 3, 120)
    out.append(hold(out[-1], 90, note='attente, puis fondu vers le noir (non exprimé)'))
    arch = f'{ENDGAME}#5'
    clip = (0, 24, 319, 145)
    s = Shot(9, epal(5), fade=1, note='entrée 5, plans qui glissent')
    s.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, 4), 'y': SUBTITLE_Y, 'align': 1,
                  'colour': SUBTITLE_COLOUR}
    for k in range(64):
        s.frame()
        s.draw('plan2', arch, 2, 0, 0, k - 40, clip)
        s.draw('plan1', arch, 1, 0, 0, 2 * k + 17, clip)
        s.draw('plan0', arch, 0, 0, 0, 2 * k + 24, clip)
    out.append(s)
    s2 = Shot(8, epal(5), note='entrée 5, animations')
    s2.subtitle = dict(s.subtitle)
    play_animations(s2, arch, range(2, len(suites(arch))))
    out.append(s2)
    return out


def ending_bomber(key):
    """Ending_PlayBomber_E2825 : entrée 3, deux fonds qui défilent et l'avion qui traverse, 10 tops par image."""
    arch = f'{ENDGAME}#3'
    s = Shot(10, epal(3), music=15, note='entrée 3')
    s.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, 5), 'y': SUBTITLE_Y, 'align': 1,
                  'colour': SUBTITLE_COLOUR}
    v6 = 0
    v8 = 0
    for e in range(2, len(suites(arch))):
        for im in range(count(arch, e)):
            v8 += 2
            s.frame()
            s.draw('fond0', arch, 0, 0, v6 - 299, 24)
            s.draw('fond1', arch, 1, 0, v6 + 20, 24)
            v6 += 3
            s.draw('avion', arch, e, im, 120 - v8, 84)
    return [s]


def ending_rise(key):
    """Ending_PlayEntry8Rise_E3243 : entrée 8, le fond monte, la seconde image apparaît par le bas."""
    arch = f'{ENDGAME}#8'
    clip = (0, 24, 319, 144)
    s = Shot(9, epal(8), music=16, fade=1, note='entrée 8')
    s.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, 10), 'y': SUBTITLE_Y, 'align': 1,
                  'colour': SUBTITLE_COLOUR}
    for k in range(80):
        s.frame()
        s.draw('fond', arch, 0, 0, 0, 24 - k, clip)
        if k > 28:
            s.draw('image', arch, 1, 0, 60, 200 - 2 * k, clip)
    return [s, hold(s, 180, note='attente')]


def ending_pearl(key):
    """Ending_PlayPearlHarborPan_E2F72 : panorama d'INTRO.PAK entrée 1, 6 tops par image."""
    arch = f'{INTRO}#1'
    s = Shot(6, [(INTRO_PAL, 1)], music=14, fade=3, note='panorama de Pearl Harbor')
    texts = {300: 7, 200: 8, 100: 9}
    for c in range(320, -1, -1):
        s.frame()
        s.draw('panorama0', arch, 0, 0, c - 320, 24)
        s.draw('panorama1', arch, 1, 0, c, 24)
        if c in texts:
            s.text(key, texts[c])
    return [s]


def ending_entry0(key):
    """Ending_PlayEntry0_E1998 : entrée 0, 9 tops par image, 30 tops après l'image 24."""
    arch = f'{ENDGAME}#0'
    s = Shot(9, epal(0), note='entrée 0')
    s.subtitle = {'key': 'sous-titre', 'kind': 'text', 'text': (key, 11), 'y': SUBTITLE_Y, 'align': 1,
                  'colour': SUBTITLE_COLOUR}
    n = 0
    out = [s]
    for e in range(len(suites(arch))):
        for im in range(count(arch, e)):
            s.frame()
            s.stamp(arch, e, im, 0, 24)
            n += 1
            if n == 24:
                h = hold(s, 21, note='pause de 30 tops au lieu de 9 (21 de plus)')
                out.append(h)
                s = h.follow(9, epal(0), note='entrée 0, suite')
                out.append(s)
    return out


def with_music(shots, music):
    shots[0].music = music
    return shots


def ending(n):
    key = f'ENDTEXT{n}'
    if n == 1:
        return (with_music(ending_sky(key, white=False), 11) + first_then_animations(key, 1, 2, 160) +
                ending_sealed(key))
    if n == 2:
        b = ending_bomber(key)
        e4 = first_then_animations(key, 4, 12, 100, voice=(3, 8))
        e4[0].music = MUSIC_STOP
        return b + e4 + with_music(ending_sky(key, white=True), 12) + first_then_animations(key, 1, 2, 160)
    if n == 3:
        return (with_music(first_then_animations(key, 4, 12, 100, voice=(3, 8)), 10) +
                with_music(ending_sky(key, white=True), 12) + first_then_animations(key, 1, 2, 160))
    if n == 4:
        return (with_music(ending_sky(key, white=False), 12) + animations_only(key, 2, note=', fondu vers le noir ensuite') +
                first_then_animations(key, 1, 2, 160) + ending_rise(key))
    if n == 5:
        return (ending_pearl(key) + with_music(animations_only(key, 7, 6, note=', fondu vers le noir ensuite'), 13) +
                ending_entry0(key))
    raise ValueError(n)


# ---------------------------------------------------------------------------
# Écriture (format de SCAnimationArchive, mêmes chunks que tools/midgame_iff.py)

def timing(ticks):
    if 60 % ticks == 0:
        return 60 // ticks, 1
    return 60, ticks


def expand(shot):
    """Images de sortie : la cadence du jeu si 60 en est un multiple, sinon 60 images/s, chaque image répétée."""
    fps, rep = timing(shot.ticks)
    frames = []
    for f in shot.frames:
        for _ in range(rep):
            frames.append(f)
    sounds = [(i * rep, s) for i, s in shot.sounds]
    return fps, frames, sounds


def shot_chunk(shot, first):
    fps, frames, sounds = expand(shot)
    data = {'frames': frames}
    order = midgame_iff.merged_order(frames)
    bg = b''
    texts = b''
    next_id = 0
    for depth, key in enumerate(order):
        for start, stop in midgame_iff.runs(frames, key):
            sample = next(it for it in frames[start] if it['key'] == key)
            if sample['kind'] == 'text':
                tkey, index = sample['text']
                # runs() coupe sur 'res' : un changement de texte ne coupe pas ; on découpe ici par texte.
                seg_start = start
                for i in range(start, stop + 1):
                    cur = None if i == stop else next(it for it in frames[i] if it['key'] == key)['text']
                    prev = next(it for it in frames[seg_start] if it['key'] == key)['text']
                    if cur != prev:
                        nb = 0 if i == len(frames) else i - seg_start
                        texts += midgame_iff.chunk('TEXE', midgame_iff.text(prev[0]) + struct.pack(
                            '<bbHhhhhBHB', prev[1], 1, nb, 0, sample['y'], 0, 0, sample['colour'], seg_start,
                            sample['align']))
                        seg_start = i
                continue
            kind, chunk_data = midgame_iff.layer_chunks(data, key, start, stop, depth, next_id)
            if kind is None:
                continue
            next_id += 1
            bg += chunk_data
    code = sounds[0][0] + 1 if sounds else 0
    out = midgame_iff.chunk('SHTP', struct.pack('<iBHBBBBhBB', len(frames), shot.music, code, fps,
                                                1 if shot.wait else 0, 0, shot.fade, -1, 0, 1))
    if shot.palettes:
        out += midgame_iff.chunk('PALS', struct.pack('<H', len(shot.palettes)) +
                                 b''.join(midgame_iff.text(a) + struct.pack('<H', e) for a, e in shot.palettes))
    if bg:
        out += midgame_iff.chunk('BGND', bg)
    if texts:
        out += midgame_iff.chunk('TEXT', texts)
    for frame, (pak, entry) in sounds:
        out += midgame_iff.chunk('SOND', midgame_iff.text(pak) + struct.pack('<HH', entry, frame))
    return midgame_iff.chunk('SHOT', out)


def write(shots, path):
    midgame_iff.archive_path = lambda name: name
    body = b''.join(shot_chunk(s, i == 0) for i, s in enumerate(shots))
    content = b'ANIM' + midgame_iff.chunk('HEAD', struct.pack('<II', len(shots), 2)) + body
    open(path, 'wb').write(b'FORM' + struct.pack('>I', len(content)) + content)


def summary(name, shots):
    rows = []
    total = 0.0
    for i, s in enumerate(shots):
        fps, frames, sounds = expand(s)
        secs = len(frames) / fps
        total += secs
        rows.append({'plan': i, 'images': len(frames), 'cadence': fps, 'secondes': round(secs, 2),
                     'palettes': [f'{a.split(chr(92))[-1]} {e}' for a, e in s.palettes], 'musique': s.music,
                     'fondu': s.fade, 'attendre_le_son': s.wait,
                     'voix': [f'{p.split(chr(92))[-1]} {e} à l\'image {f}' for f, (p, e) in sounds], 'note': s.note})
    return {'fichier': name, 'plans': rows, 'secondes': round(total, 1)}


# ---------------------------------------------------------------------------
# Rendu de contrôle

def render(shots, path):
    from PIL import Image
    ims = []
    durations = []
    pal = [0] * 768
    for s in shots:
        for a, e in s.palettes:
            first, n, rgb = sc_data.palette_block(sc_data.pak_entry(local_path(a), e))
            for i in range(n * 3):
                pal[first * 3 + i] = (rgb[i] << 2) | (rgb[i] >> 4)
        for f in s.frames:
            screen = bytearray(320 * 200)
            for it in f:
                if it['kind'] != 'image':
                    continue
                _, arch, entry = it['res']
                sc_data.draw_image(screen, 320, 200, suites(arch)[entry], it['image'], it['x'], it['y'], it['clip'])
            im = Image.frombytes('P', (320, 200), bytes(screen))
            im.putpalette(pal)
            ims.append(im.convert('RGB'))
            durations.append(int(s.ticks * 1000 / 60))
    ims[0].save(path, save_all=True, append_images=ims[1:], duration=durations, loop=0)


def main():
    global DATA
    ap = argparse.ArgumentParser()
    ap.add_argument('--donnees', required=True)
    ap.add_argument('--voix', help='durées des voix (JSON « banque/rang » : secondes)')
    ap.add_argument('--rendu', action='store_true')
    ap.add_argument('sortie')
    a = ap.parse_args()
    DATA = a.donnees
    sc_data.GAME = DATA
    if a.voix:
        VOICE_SECONDS.update(json.load(open(a.voix)))
    os.makedirs(a.sortie, exist_ok=True)
    random.seed(1)
    files = {'PS_INTRO_1.IFF': intro_part1(), 'PS_INTRO_2.IFF': intro_part2()}
    for n in range(1, 6):
        files[f'PS_ENDING_{n}.IFF'] = ending(n)
    report = []
    for name, shots in files.items():
        write(shots, os.path.join(a.sortie, name))
        report.append(summary(name, shots))
        print(name, len(shots), 'plans', report[-1]['secondes'], 's')
        if a.rendu:
            render(shots, os.path.join(a.sortie, name.replace('.IFF', '.gif')))
    json.dump(report, open(os.path.join(a.sortie, 'plans.json'), 'w'), ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
