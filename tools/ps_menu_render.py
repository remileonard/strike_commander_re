#!/usr/bin/env python3
"""Image de référence du menu principal de Pacific Strike (PACIFIC.EXE, ovr362, fonction pas encore
nommée sub_C9750, nom proposé MainMenu_Run_C9750) — analysis/pacific/PACIFIC_MENU.md.

    python3 tools/ps_menu_render.py --donnees <dossier DATA extrait de PACIFIC.DAT> <sortie.png> [--tout]

Fond OPTSHPS.PAK entrée 85, panneau entrée 86 en (60, 30), palette OPTPALS.PAK entrée 17, police
FONTS\\MMSML.SHP (image n = caractère ASCII n). --tout affiche aussi Continue Game et Load Game
(présents seulement s'il existe une sauvegarde).
Les caractères sont dessinés avec leurs propres couleurs. Largeur d'un caractère : bord droit de son image + 1
(GlyphObject_MeasureChar_692A4) ; espace = largeur du caractère « - » (code 45, rangée dans la police par le menu).
Approximations (non lues dans le code) : 1 pixel entre deux caractères ; le haut des caractères est posé sur le y
donné (les images de MMSML.SHP vont de -6 à 0 en y : elles sont décalées de 6 vers le bas).
"""
import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sc_data  # noqa: E402
from sc_data import draw_image, pak_entry  # noqa: E402
from PIL import Image  # noqa: E402

W = 320
H = 200
PANEL_X = 60
PANEL_Y = 30

LABELS = [
    ('Pacific Strike', 55, 10, True),
    ('Start New Game', 47, 30, True),
    ('Instant Action', 50, 47, True),
    ('View Objects', 56, 64, True),
    ('Display Credits', 50, 81, True),
    ('Continue Game', 47, 98, False),
    ('Load Game', 50, 115, False),
]


def glyph_width(font, c):
    spans = sc_data.image_spans(font, c)
    if not spans:
        return 0
    return max(x + len(p) for x, y, p in spans)


def draw_text(screen, font, text, x, y):
    space = glyph_width(font, ord('-'))
    for ch in text:
        c = ord(ch)
        if ch == ' ':
            x += space
            continue
        draw_image(screen, W, H, font, c, x, y + 6)
        x += glyph_width(font, c) + 1


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--donnees', required=True)
    ap.add_argument('--tout', action='store_true')
    ap.add_argument('sortie')
    a = ap.parse_args()
    shps = os.path.join(a.donnees, 'GAMEFLOW', 'OPTSHPS.PAK')
    pals = os.path.join(a.donnees, 'GAMEFLOW', 'OPTPALS.PAK')
    with open(os.path.join(a.donnees, 'FONTS', 'MMSML.SHP'), 'rb') as f:
        font = f.read()
    screen = bytearray(W * H)
    draw_image(screen, W, H, pak_entry(shps, 85), 0, 0, 0)
    draw_image(screen, W, H, pak_entry(shps, 86), 0, PANEL_X, PANEL_Y)
    # ligne de séparation (10, 20)-(189, 20), couleur 15, dans le panneau
    for x in range(10, 190):
        screen[(PANEL_Y + 20) * W + PANEL_X + x] = 15
    for text, x, y, always in LABELS:
        if always or a.tout:
            draw_text(screen, font, text, PANEL_X + x, PANEL_Y + y)
    first, count, rgb = sc_data.palette_block(pak_entry(pals, 17))
    pal = [0] * 768
    for i in range(count * 3):
        v = rgb[i]
        pal[first * 3 + i] = (v << 2) | (v >> 4)
    im = Image.frombytes('P', (W, H), bytes(screen))
    im.putpalette(pal)
    im = im.convert('RGB').resize((W * 2, H * 2), Image.NEAREST)
    im.save(a.sortie)
    print(a.sortie)


if __name__ == '__main__':
    main()
