#!/usr/bin/env python3
"""
ps_midgame_render.py — rendu de référence des cinématiques hors vol de Pacific Strike
(analysis/pacific/PACIFIC_CINEMATIQUES.md), avec les données du jeu.

Usage (depuis la racine de l'archive) :
    python3 tools/ps_midgame_render.py --donnees <dossier DATA extrait de PACIFIC.DAT> <séquence> [options] <sortie>

Séquences :
    depart | arrive | funeral        GIF : animations de DEPART / ARRIVE / FUNERAL.PAK, palette finale
    launch [--avion RANG]            GIF : avion monté sur le pont (RANG 0 à 8, défaut 0)
    return [--avion RANG]            GIF : retour au hangar (enregistrement puis lecture à l'envers)
    map N                            PNG : carte N de MAPDATA.IFF en entier (640 × 480) avec le trajet complet
    deck [--avion RANG]              PNG : une image du départ par calque du pont, tous les calques affichés
    intro                            GIF : l'introduction (Intro_Play_D6C6E), scènes 0 à 5 et 8, sans les deux
                                     conversations ni les sous-titres ; fondus de palette rejoués

Ce que l'outil reproduit (lecture des fonctions du jeu) :
  - une entrée de PAK = une suite d'images ; image k dessinée à l'image de scène k, toutes les images ;
  - la scène n'efface pas l'écran : les images s'ajoutent (retouches successives) ;
  - cadence : 5 tops (12 images/s) pour départ et arrivée, 10 pour les funérailles, 7 pour le pont,
    4 pour la lecture à l'envers du retour (horloge à 60 Hz).
Ce qu'il ne reproduit pas : les fondus de palette (palette finale directement), les textes, les voix,
le défilement de la carte. Les 14 calques du pont dépendent de drapeaux de la partie : tous sont affichés,
sauf ceux que le rang de l'avion retire.
"""
import argparse
import os
import struct
import sys

from PIL import Image

import sc_data
from pkware_dcl import explode
from sc_data import draw_image, pak_entry, palette_block

PLANES = [
    'F4F',
    'F4F',
    'HELLCAT',
    'HELLCAT',
    'CORSAIR',
    'TBD',
    'SBD5',
    'TBF',
    'SB2C',
]

# Calques du pont (Deck_BuildParkedLayers_D9630) : (entrée d'OPTSHPS.PAK, rangs d'avion qui le retirent).
DECK_LAYERS = [
    (19, (6,)),
    (40, (8,)),
    (39, (2, 3)),
    (20, (0, 1)),
    (41, (5,)),
    (18, (5,)),
    (42, (4,)),
    (24, ()),
    (25, ()),
    (26, ()),
    (29, ()),
    (28, ()),
    (27, ()),
    (6, ()),
]


def palette_rgb(block):
    first, count, rgb = palette_block(block)
    pal = [0] * 768
    for i in range(count * 3):
        v = rgb[i]
        pal[first * 3 + i] = (v << 2) | (v >> 4)
    return pal


def to_image(screen, pal, w=320, h=200):
    im = Image.frombytes('P', (w, h), bytes(screen))
    im.putpalette(pal)
    return im


def entries(path):
    d, ents = sc_data.pak_entries(path)
    return [pak_entry(path, k) for k in range(len(ents))]


def image_count(shape):
    return len(sc_data.shape_images(shape))


class Seq:
    """Suite des entrées d'un PAK jouées l'une après l'autre (AnimLayer_Construct_66FB9, AnimLayer_IsFinished_6703E)."""

    def __init__(self, shapes):
        self.shapes = shapes
        self.entry = 0
        self.image = 0

    def finished(self):
        return self.entry >= len(self.shapes)

    def draw(self, screen, x, y):
        if self.finished():
            return
        draw_image(screen, 320, 200, self.shapes[self.entry], self.image, x, y)

    def advance(self):
        if self.finished():
            return
        self.image += 1
        if self.image >= image_count(self.shapes[self.entry]):
            self.entry += 1
            self.image = 0


def save_gif(frames, pal, ticks, out):
    ims = [to_image(f, pal) for f in frames]
    ims[0].save(out, save_all=True, append_images=ims[1:], duration=int(ticks * 1000 / 60), loop=0)
    print(out, len(frames), 'images')


def play_simple(data, name, palette_file, palette_entry, ticks, out):
    shapes = entries(os.path.join(data, 'MIDGAMES', name + '.PAK'))
    pal = palette_rgb(pak_entry(os.path.join(data, 'MIDGAMES', palette_file), palette_entry))
    seq = Seq(shapes)
    screen = bytearray(320 * 200)
    frames = []
    while not seq.finished():
        seq.draw(screen, 0, 24)
        frames.append(bytes(screen))
        seq.advance()
    save_gif(frames, pal, ticks, out)


def deck_files(data, rank):
    mid = os.path.join(data, 'MIDGAMES')
    background = entries(os.path.join(mid, 'BACKGRND.PAK'))
    elevator = entries(os.path.join(mid, 'ELEVATOR.PAK'))
    plane = entries(os.path.join(mid, PLANES[rank] + '.PAK'))
    pal = palette_rgb(pak_entry(os.path.join(mid, 'SKYWISE.PAK'), 0))
    return background, elevator, plane, pal


def deck_layers(data, rank):
    path = os.path.join(data, 'GAMEFLOW', 'OPTSHPS.PAK')
    out = []
    for entry, removed in DECK_LAYERS:
        if rank in removed:
            out.append(None)
        else:
            out.append(pak_entry(path, entry))
    return out


def play_launch(data, rank, out):
    background, elevator, plane, pal = deck_files(data, rank)
    layers = deck_layers(data, rank)
    bg = Seq(background)
    el = Seq(elevator)
    pl = Seq(plane)
    scene = bytearray(320 * 200)
    frames = []
    n = 0
    image13 = 5
    while True:
        n += 1
        bg.draw(scene, 0, 0)
        bg.advance()
        screen = bytearray(scene)
        for k, shape in enumerate(layers):
            if shape is None:
                continue
            draw_image(screen, 320, 200, shape, 0, 0, 0)
            if k == 13:
                draw_image(screen, 320, 200, shape, image13, 0, 0)
        if n >= 14:
            pl.draw(screen, 0, 0)
        el.draw(screen, 0, 0)
        el.advance()
        if n < 14:
            pl.draw(screen, 0, 0)
        pl.advance()
        frames.append(bytes(screen))
        if bg.finished() or el.finished() or pl.finished():
            break
    save_gif(frames, pal, 7, out)


def play_return(data, rank, out):
    background, elevator, plane, pal = deck_files(data, rank)
    el = Seq(elevator)
    pl = Seq(plane)
    scene = bytearray(320 * 200)
    recorded = []
    for shape in background:
        bg = Seq([shape])
        while not bg.finished():
            bg.draw(scene, 0, 0)
            bg.advance()
            screen = bytearray(scene)
            if not (el.finished() or pl.finished()):
                el.draw(screen, 0, 0)
                el.advance()
                pl.draw(screen, 0, 0)
                pl.advance()
            recorded.append(bytes(screen))
    print('images enregistrées :', len(recorded))
    frames = [recorded[m] if m < len(recorded) else bytes(320 * 200) for m in range(24, -1, -1)]
    save_gif(frames, pal, 4, out)


def map_chunks(data, number):
    d = open(os.path.join(data, 'GAMEFLOW', 'MAPDATA.IFF'), 'rb').read()
    found = []

    def walk(o, e, current):
        while o + 8 <= e:
            tag = d[o:o + 4].decode('latin1')
            size = struct.unpack('>I', d[o + 4:o + 8])[0]
            body = d[o + 8:o + 8 + size]
            if tag == 'FORM':
                walk(o + 12, o + 8 + size, [])
            elif tag == 'INFO':
                current.append(('INFO', body[0]))
            else:
                current.append((tag, body))
            o += 8 + size + (size & 1)
        if current and current[0] == ('INFO', number):
            found.extend(current)

    walk(0, len(d), [])
    labels = []
    points = []
    for tag, body in found:
        if tag not in ('LABL', 'LINE'):
            continue
        x, y = struct.unpack('<HH', body[:4])
        z = body.index(0, 4)
        text = body[4:z].decode('latin1')
        rest = body[z + 1:]
        if tag == 'LABL':
            labels.append({'x': x, 'y': y, 'texte': text, 'repère': rest[1], 'couleur': rest[2]})
        else:
            points.append({'x': x, 'y': y, 'texte': text, 'repère': rest[1], 'couleur': rest[5]})
    return labels, points


def draw_segment(img, a, b, color):
    """TravelMap_DrawSegment_D160F : Bresenham, traits de 3 pixels perpendiculaires au plus grand axe."""
    x0, y0, x1, y1 = a['x'], a['y'], b['x'], b['y']
    dx = abs(x1 - x0)
    dy = abs(y1 - y0)
    sx = 1 if x1 > x0 else -1
    sy = 1 if y1 > y0 else -1
    x, y = x0, y0
    if dx >= dy:
        err = 2 * dy - dx
        while x != x1:
            x += sx
            if err >= 0:
                y += sy
                err += 2 * dy - 2 * dx
            else:
                err += 2 * dy
            for k in (-1, 0, 1):
                img.putpixel((x, y + k), color) if 0 <= y + k < 480 else None
    else:
        err = 2 * dx - dy
        while y != y1:
            y += sy
            if err >= 0:
                x += sx
                err += 2 * dx - 2 * dy
            else:
                err += 2 * dx
            for k in (-1, 0, 1):
                img.putpixel((x + k, y), color) if 0 <= x + k < 640 else None


def draw_map(data, number, out):
    path = os.path.join(data, 'MIDGAMES', 'MIDMAP.PAK')
    screen = bytearray(640 * 480)
    for k, (x, y) in enumerate([(0, 0), (320, 0), (0, 200), (320, 200), (0, 400), (320, 400)]):
        draw_image(screen, 640, 480, pak_entry(path, k), 0, x, y)
    pal = palette_rgb(pak_entry(path, 6))
    img = Image.frombytes('P', (640, 480), bytes(screen))
    img.putpalette(pal)
    labels, points = map_chunks(data, number)
    for i in range(len(points) - 1):
        draw_segment(img, points[i], points[i + 1], points[i]['couleur'])
    for p in labels + points:
        if p['repère']:
            for ddx in (0, 1):
                for ddy in (0, 1):
                    img.putpixel((p['x'] + ddx, p['y'] + ddy), p.get('couleur', 0))
    img.save(out)
    print(out, len(labels), 'étiquettes,', len(points), 'points')
    for p in points:
        print('  point', p['x'], p['y'], repr(p['texte']))


def draw_deck(data, rank, out):
    background, elevator, plane, pal = deck_files(data, rank)
    screen = bytearray(320 * 200)
    draw_image(screen, 320, 200, background[0], 0, 0, 0)
    for shape in deck_layers(data, rank):
        if shape is not None:
            draw_image(screen, 320, 200, shape, 0, 0, 0)
    to_image(screen, pal).save(out)
    print(out)


def sub_pak(b):
    """Entrées d'une archive PAK contenue dans une entrée (INTRO.PAK : une archive par scène)."""
    first = struct.unpack_from('<I', b, 4)[0] & 0x1FFFFFFF
    n = (first - 4) // 4
    raw = [struct.unpack_from('<I', b, 4 + 4 * i)[0] for i in range(n)]
    offs = [r & 0x1FFFFFFF for r in raw]
    out = []
    for i in range(n):
        end = offs[i + 1] if i + 1 < n else len(b)
        r = b[offs[i]:end]
        if raw[i] >> 29 == 3 and r[4:6] == b'\x00\x06':
            r = explode(r[4:])
        out.append(r)
    return out


def vga_palette(block):
    """Palette VGA 6 bits, 256 couleurs (liste de 768 valeurs 0 à 63)."""
    first, count, rgb = palette_block(block)
    pal = [0] * 768
    for i in range(count * 3):
        pal[first * 3 + i] = rgb[i]
    return pal


def to_rgb8(pal):
    return [(v << 2) | (v >> 4) for v in pal]


class Fade:
    """Palette_StepTowardTarget_DFBEF : chaque composante avance de 1 vers la cible ; nombre d'étapes = plus grand
    écart ; accumulateurs à la moitié ; une composante avance quand son accumulateur dépasse le nombre d'étapes."""

    def __init__(self, current, target):
        self.delta = [abs(t - c) for c, t in zip(current, target)]
        self.sign = [1 if t > c else -1 for c, t in zip(current, target)]
        self.steps = max(self.delta)
        self.acc = [self.steps // 2] * len(current)
        self.left = self.steps

    def step(self, pal):
        if self.left == 0:
            return False
        self.left -= 1
        for i, d in enumerate(self.delta):
            self.acc[i] += d
            if self.acc[i] > self.steps:
                self.acc[i] -= self.steps
                pal[i] += self.sign[i]
        return True


def gray_of(pal):
    """sub_60CD9 : gris = (R × 11 + G × 59 + B × 30) / 100 (poids lus tels quels dans le code)."""
    out = []
    for i in range(256):
        r, g, b = pal[3 * i:3 * i + 3]
        v = (r * 11 + g * 59 + b * 30) // 100
        out += [v, v, v]
    return out


RETRACE = 1000 / 70


def play_intro(data, out):
    mid = os.path.join(data, 'MIDGAMES')
    scenes = [sub_pak(pak_entry(os.path.join(mid, 'INTRO.PAK'), k)) for k in range(8)]
    pals = [vga_palette(pak_entry(os.path.join(mid, 'INTRO.PAL'), k)) for k in range(8)]
    frames = []

    def shot(screen, pal, ms):
        frames.append((bytes(screen), to_rgb8(pal), ms))

    black = [0] * 768
    # Scène 0 (Intro_PlayTitles_D61AC) : deux images fixes, fondus depuis et vers le noir.
    for k in (0, 1):
        screen = bytearray(320 * 200)
        draw_image(screen, 320, 200, scenes[0][k], 0, 0, 0)
        pal = list(black)
        f = Fade(pal, pals[0])
        while f.step(pal):
            shot(screen, pal, 4 * RETRACE)
        f = Fade(pal, black)
        while f.step(pal):
            shot(screen, pal, 4 * RETRACE)
    # Scène 1 (Intro_PlayPanorama_D649D) : défilement de 640 × 128, noir puis gris puis couleur.
    color = pals[1]
    gray = gray_of(color)
    pal = list(black)
    fade_gray = Fade(pal, gray)
    fade_color = None
    gray_done = False
    for si in range(320, -1, -1):
        screen = bytearray(320 * 200)
        draw_image(screen, 320, 200, scenes[1][0], 0, si - 320, 24)
        draw_image(screen, 320, 200, scenes[1][1], 0, si, 24)
        if si < 305 and not gray_done:
            if not fade_gray.step(pal):
                gray_done = True
        if si < 170:
            if fade_color is None:
                fade_color = Fade(pal, color)
            fade_color.step(pal)
        shot(screen, pal, 4 * 1000 / 60)

    def simple(entries, palette, changes=None):
        seq = Seq(entries)
        screen = bytearray(320 * 200)
        pal = palette
        n = 0
        while not seq.finished():
            n += 1
            seq.draw(screen, 0, 24)
            shot(screen, pal, 8 * 1000 / 60)
            seq.advance()
            if changes and n in changes:
                pal = changes[n]

    # Scènes 2 à 5 : une archive chacune, palette 2 à 5, 8 tops par image.
    for k in (2, 3, 4, 5):
        simple(scenes[k], pals[k])
    # Scène 8 (Intro_PlayFinale_D68B6) : archive 7 puis archive 6 ; palette 7, puis 6 à l'image 36.
    simple(scenes[7] + scenes[6], pals[7], {36: pals[6]})
    ims = []
    for screen, pal, ms in frames:
        im = Image.frombytes('P', (320, 200), screen)
        im.putpalette(pal)
        ims.append(im.convert('RGB'))
    ims[0].save(out, save_all=True, append_images=ims[1:], duration=[int(ms) for _, _, ms in frames], loop=0)
    print(out, len(frames), 'images')


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--donnees', required=True)
    ap.add_argument('--avion', type=int, default=0)
    ap.add_argument('sequence')
    ap.add_argument('args', nargs='+')
    a = ap.parse_args()
    data = a.donnees
    sc_data.GAME = data
    out = a.args[-1]
    if a.sequence == 'depart':
        play_simple(data, 'DEPART', 'MIDGAME.PAL', 2, 5, out)
    elif a.sequence == 'arrive':
        play_simple(data, 'ARRIVE', 'MIDGAME.PAL', 1, 5, out)
    elif a.sequence == 'funeral':
        play_simple(data, 'FUNERAL', 'FUNERAL.PAL', 0, 10, out)
    elif a.sequence == 'launch':
        play_launch(data, a.avion, out)
    elif a.sequence == 'return':
        play_return(data, a.avion, out)
    elif a.sequence == 'map':
        draw_map(data, int(a.args[0]), out)
    elif a.sequence == 'intro':
        play_intro(data, out)
    elif a.sequence == 'deck':
        draw_deck(data, a.avion, out)
    else:
        sys.exit('séquence inconnue : ' + a.sequence)


if __name__ == '__main__':
    main()
