#!/usr/bin/env python3
"""
wog_midgame_iff.py — écrit les cinématiques de Wings of Glory (MIDGAMES\\MIDGAMnn.PAK) dans le format des cinématiques
de libRealSpace (SCAnimationArchive), comme tools/ps_midgame_iff.py pour Pacific Strike.

Lecture du jeu : analysis/wings/WOG_CINEMATIQUES.md (moteur et cinématiques de WINGS_OF.EXE). Le moteur est celui de
Pacific Strike : scène créée sans effacement (couleur 255), une suite d'images par entrée du PAK, une image par image
de scène, les suites jouées l'une après l'autre ; Scene_SetFps_45DE3 donne 60 ÷ images/s tops par image (horloge à
60 Hz). Les images couvrent tout l'écran : les plans sont écrits en plein écran (pas de bandes).

    python3 tools/wog_midgame_iff.py --donnees <DATA de WOGDATA1.TRE> <dossier de sortie> [--rendu]

Fichiers écrits : WOG_MID_nn.IFF (nn = numéro de MIDGAMnn), WOG_MID_nn_v.IFF pour la variante ou le morceau v
d'une cinématique, plans.json, et avec --rendu un GIF par fichier.
"""
import argparse
import json
import os
import random
import struct
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import midgame_iff  # noqa: E402
import ps_midgame_iff as ps  # noqa: E402
import sc_data  # noqa: E402

MID = '..\\..\\DATA\\MIDGAMES\\'
NOISE = '..\\..\\DATA\\NOISE\\MIDNOISE.PAK'
DIGITAL = '..\\..\\DATA\\SOUND\\DIGITAL.PAK'
SOUND_RATE = 11025


def scene_ticks(fps):
    """Durée d'une image de scène : [scène+10h] = 60 ÷ images/s (Scene_SetFps_45DE3), et Stopwatch_WaitElapsed_5637A
    boucle tant que début + durée >= horloge (jnb) : l'image dure un top de plus."""
    return 60 // fps + 1


def midgam(n):
    return f'{MID}MIDGAM{n:02d}.PAK'


# ---------------------------------------------------------------------------
# Cinématiques (WOG_CINEMATIQUES.md)

def midgame_02():
    """sub_7D36A (ovr226) : palette 0, morceau 12, scène à 15 images/s, entrées 1 à 5 en (0, 0), puis la dernière
    image 200 tops ; arrêt de la musique."""
    arch = midgam(2)
    s = ps.Shot(scene_ticks(15), [(arch, 0)], music=12, note='entrées 1 à 5, 15 images/s')
    ps.play_animations(s, arch, [1, 2, 3, 4, 5], x=0, y=0)
    held = ps.hold(s, 200, note='dernière image, 200 tops')
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, held, end]


def still_with_fades(n, tune, hold_ticks, variant):
    """sub_82C40 (9) et sub_86F80 (13) : variante v = première des variables 760 à 763 posée (v = 4 sinon) ;
    palette = entrée 2v, image fixe = entrée 2v + 1 en (0, 0) ; morceau ; fondu depuis le noir (sub_46F0A, 2 balayages
    par étape), image tenue hold_ticks tops ; fondu vers le noir (sub_46E45), attente de la fin du morceau (sub_13CEA)
    et arrêt de la musique : non exprimés, le dernier plan arrête la musique."""
    arch = midgam(n)
    s = ps.Shot(hold_ticks, [(arch, 2 * variant)], music=tune, fade=2, note=f'variante {variant}, image fixe')
    s.frame()
    s.draw('image', arch, 2 * variant + 1, 0, 0, 0)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, end]


def midgame_09(variant):
    return still_with_fades(9, 5, 150, variant)


def midgame_13(variant):
    return still_with_fades(13, 7, 200, variant)


def midgame_08(register):
    """sub_82490 (ovr232) : palette 0, morceau 8, scène à 12 images/s, palette envoyée d'un coup ; entrées 1 à 6 en
    (0, 0) l'une après l'autre ; puis l'image de l'entrée registre + 7 (add ax, 7) en (0, 0), tenue 150 tops ; fondu
    vers le noir, attente de la fin du morceau, arrêt de la musique (fondu et attente non exprimés)."""
    arch = midgam(8)
    s = ps.Shot(scene_ticks(12), [(arch, 0)], music=8, note='entrées 1 à 6, 12 images/s')
    ps.play_animations(s, arch, [1, 2, 3, 4, 5, 6], x=0, y=0)
    held = ps.hold(s, 150, note=f'image de l\'entrée {register + 7}, 150 tops')
    held.draw('image finale', arch, register + 7, 0, 0, 0)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, held, end]


def midgame_12(variant):
    """sub_868D0 (ovr236) : variante v comme la 9 ; palette 2v, morceau 0, scène à 6 images/s, la suite de l'entrée
    2v + 1 en (0, 0) ; arrêt de la musique à la fin de la suite. La voix de CESTALK n'est jouée que si [bp+var_1] ≠ 0,
    mis à 0 au début : jamais."""
    arch = midgam(12)
    s = ps.Shot(scene_ticks(6), [(arch, 2 * variant)], music=0, note=f'variante {variant}, 6 images/s')
    ps.play_animations(s, arch, [2 * variant + 1], x=0, y=0)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, end]


def noise_seconds(bank, sound):
    """Durée d'un son de NOISE\\MIDNOISE.PAK#bank : u32 nombre d'échantillons, u16 fréquence (WOG_SON.md § 2)."""
    data = ps.suites(f'{NOISE}#{bank}')[sound]
    samples, rate = struct.unpack_from('<IH', data, 0)
    return samples / (rate or SOUND_RATE)


def play_sound(shot, bank, sound, frame):
    shot.sounds.append((frame, (f'{NOISE}#{bank}', sound)))


# sub_86155 : (première entrée, nombre de suites, plaque de LDEPLAK.SHP) par variante, dans l'ordre des tests
MIDGAME_11_VARIANTS = [
    (1, 5, 0),
    (7, 6, 1),
    (31, 6, 5),
    (19, 5, 3),
    (14, 4, 2),
    (25, 5, 4),
    (1, 5, 6),
]


def midgame_11(variant):
    """sub_86155 (ovr235) : variante (première, nombre, plaque) = MIDGAME_11_VARIANTS ; palette = entrée première − 1,
    morceau 0, scène à 12 images/s, suites première à première + nombre − 1 en (0, 0). Sons de MIDNOISE.PAK#10 si le son
    numérique est présent (word_5CF9F) : son 0 (sub_4163D, une fois) quand la 2e suite dépasse son image 6 ; son 1
    (sub_4180F, en boucle : non exprimé, joué une fois) quand le son 0 est fini, à partir de la 3e suite. Ensuite la
    plaque n de GAMEFLOW\\LDEPLAK.SHP en (82, 171) (sub_860F0), dessinée après la scène : non écrite."""
    first, count, plaque = MIDGAME_11_VARIANTS[variant]
    arch = midgam(11)
    s = ps.Shot(scene_ticks(12), [(arch, first - 1)], music=0, note=f'variante {variant}, suites {first} à {first + count - 1}')
    start0 = None
    third = None
    for i in range(count):
        if i == 2:
            third = len(s.frames)
        for im in range(ps.count(arch, first + i)):
            s.frame()
            s.stamp(arch, first + i, im, 0, 0)
            if i == 1 and im == 7:
                start0 = len(s.frames) - 1
                play_sound(s, 10, 0, start0)
    if start0 is not None and third is not None:
        end0 = start0 + int(noise_seconds(10, 0) * 12 + 0.999)
        start1 = max(third, end0 + 1)
        if start1 < len(s.frames):
            play_sound(s, 10, 1, start1)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note=f'arrêt de la musique (plaque {plaque} de LDEPLAK.SHP non écrite)')
    end.frame()
    return [s, end]


def midgame_07():
    """sub_819A0 (ovr231) : palette 0 et palette 2, morceau 14, scène à 10 images/s ; son 0 de MIDNOISE.PAK#6 (une fois),
    suite de l'entrée 1 ; fondu vers le noir (non exprimé) ; image 0 de l'entrée 3 en (0, 24) de l'écran (sub_4A194),
    fondu depuis le noir vers la palette 2 (sub_46F0A, 2 balayages) ; son 1, suites 3, 4 et 5 ; arrêt. La fenêtre de la
    scène est (0, 24)-(319, 151) (rectangle qui suit le style passé à Scene_Create_1EE2D) : les calques posés en (0, 0)
    sont à l'écran en (0, 24).
    La police CONVFONT est chargée, aucun texte n'est écrit."""
    arch = midgam(7)
    a = ps.Shot(scene_ticks(10), [(arch, 0)], music=14, note='suite 1, 10 images/s')
    play_sound(a, 6, 0, 0)
    ps.play_animations(a, arch, [1], x=0, y=24)
    b = a.follow(1, [(arch, 2)], fade=2, note='image 0 de l\'entrée 3, fondu vers la palette 2')
    b.frame()
    b.stamp(arch, 3, 0, 0, 24)
    c = b.follow(scene_ticks(10), [(arch, 2)], note='suites 3, 4 et 5')
    play_sound(c, 6, 1, 0)
    ps.play_animations(c, arch, [3, 4, 5], x=0, y=24)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [a, b, c, end]


def midgame_03():
    """sub_7D730 (ovr227), partie entre les conversations 186 et 187. Avant : morceau 13 lancé, conversation 82 ;
    fondu vers le noir, entrée 0 de MIDGAM03 en (0, 0), fondu depuis le noir vers la palette relevée avant le fondu
    (sub_46B83), conversation 186 sur ce fond. Ensuite (ce fichier) : palette 1, scène à 12 images/s dans la fenêtre
    (0, 24)-(319, 151), suites 2 à 9 ; son 0 de MIDNOISE.PAK#2 et attente de 60 tops ; 20 images/s, suites 10 et 11, le
    son 1 quand la suite 11 montre son image 1 ; fondu vers le noir (non exprimé). Après : conversation 187, arrêt de la
    musique, par WOGGameFlow."""
    arch = midgam(3)
    s = ps.Shot(scene_ticks(12), [(arch, 1)], note='suites 2 à 9, 12 images/s')
    ps.play_animations(s, arch, [2, 3, 4, 5, 6, 7, 8, 9], x=0, y=24)
    wait = ps.hold(s, 60, note='son 0, 60 tops')
    play_sound(wait, 2, 0, 0)
    fast = wait.follow(scene_ticks(20), [(arch, 1)], note='suites 10 et 11, 20 images/s')
    ps.play_animations(fast, arch, [10, 11], x=0, y=24)
    play_sound(fast, 2, 1, ps.count(arch, 10) + 1)
    return [s, wait, fast]


def midgame_06_a():
    """sub_80380 (ovr230), partie avant la conversation : palette 0, morceau 10, scène à 10 images/s dans la fenêtre
    (0, 24)-(319, 151), suites 1 à 4. La conversation suit, choisie par WOGGameFlow : variable 271 nulle, 192 si le grade
    ([si+3C5h]) est « Captain » (dseg 31B1h), 191 sinon ; variable 271 posée, 193 si « Captain » (dseg 31B9h), 194 sinon."""
    arch = midgam(6)
    s = ps.Shot(scene_ticks(10), [(arch, 0)], music=10, note='suites 1 à 4, 10 images/s')
    ps.play_animations(s, arch, [1, 2, 3, 4], x=0, y=24)
    return [s]


def midgame_06_b():
    """sub_80380, partie après la conversation : palette 6, entrée 7 en (0, 24) ; le nom [si+3A7h], 19 caractères au
    plus, en majuscules (CRT_StrUpr_2F35), écrit avec la police de l'entrée 5 en (164, 97) (Text_DrawWithFont_1391A, mode 1) :
    non écrit, c'est le texte du code $S, dans une police que le format n'a pas ; tenue 300 tops ou jusqu'à une touche. Puis palette
    8 ; son 0 de MIDNOISE.PAK#5 lancé trois fois en boucle (sub_4180F, volume 128 par sub_41B2A) : joué une fois au début ;
    suites 9 à 19 ; le son 1 quand la suite 14 montre son image 4, la suite 16 son image 4 et la suite 17 son image 12 ;
    pendant la suite 19 le volume des trois boucles baisse de 30 à chaque image, puis elles sont arrêtées (sub_417DC) ;
    attente de la fin du morceau (non exprimée), arrêt de la musique."""
    arch = midgam(6)
    tomb = ps.Shot(300, [(arch, 6)], note='tombe, 300 tops (nom non écrit)')
    tomb.frame()
    tomb.draw('tombe', arch, 7, 0, 0, 24)
    s = ps.Shot(scene_ticks(10), [(arch, 8)], note='suites 9 à 19, 10 images/s')
    play_sound(s, 5, 0, 0)
    triggers = {14: 4, 16: 4, 17: 12}
    for e in range(9, 20):
        for im in range(ps.count(arch, e)):
            s.frame()
            s.stamp(arch, e, im, 0, 24)
            if triggers.get(e) == im:
                play_sound(s, 5, 1, len(s.frames) - 1)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [tomb, s, end]


def midgame_14():
    """sub_87290 (ovr238), partie après la conversation. Avant : morceau 13 lancé, conversation 275 (274 si la variable
    271 est posée), par WOGGameFlow. Ensuite : fondu vers le noir (non exprimé), image 0 de l'entrée 2 de MIDGAM03 en
    (0, 24), fondu depuis le noir vers la palette 1 (sub_46F0A, 1 balayage par étape) ; puis les plans de la 3 (suites 2 à
    11, sons de MIDNOISE.PAK#2) ; fondu vers le noir (non exprimé), arrêt de la musique."""
    arch = midgam(3)
    first = ps.Shot(1, [(arch, 1)], fade=1, note='image 0 de l\'entrée 2, fondu depuis le noir')
    first.frame()
    first.draw('image', arch, 2, 0, 0, 24)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [first] + midgame_03() + [end]


def midgame_05_a():
    """sub_7EBA0 (ovr229), partie entre les conversations 189 et 188. Avant : morceau 9 lancé, conversation 189, par
    WOGGameFlow. Ensuite (ce fichier) : palette 14, entrée 15 en (0, 24), tenue 300 tops ou jusqu'à une touche."""
    arch = midgam(5)
    s = ps.Shot(300, [(arch, 14)], note='entrée 15, 300 tops')
    s.frame()
    s.draw('image', arch, 15, 0, 0, 24)
    return [s]


def midgame_05_b():
    """sub_7EBA0, partie après la conversation 188 : palette 0, scène à 10 images/s dans la fenêtre (0, 24)-(319, 151) ;
    son 9 de SOUND\\DIGITAL.PAK (sub_4137E puis sub_40FF9) lancé en boucle au volume 128 (sub_4180F) : joué une fois ;
    suites 1 à 7 ; palette 8, volume 255 (sub_41B2A), suites 9 à 11, à chaque image sub_41C28(−40) sur le son (rôle non
    établi) ; son arrêté (sub_41495) ; palette 12, entrée 13 en (0, 24), tenue 300 tops ou jusqu'à une touche ; fondu vers
    le noir (3 balayages, non exprimé), attente de la fin du morceau (non exprimée), arrêt de la musique."""
    arch = midgam(5)
    s = ps.Shot(scene_ticks(10), [(arch, 0)], note='suites 1 à 7, 10 images/s')
    s.sounds.append((0, (DIGITAL, 9)))
    ps.play_animations(s, arch, [1, 2, 3, 4, 5, 6, 7], x=0, y=24)
    t = s.follow(scene_ticks(10), [(arch, 8)], note='suites 9 à 11')
    ps.play_animations(t, arch, [9, 10, 11], x=0, y=24)
    last = ps.Shot(300, [(arch, 12)], note='entrée 13, 300 tops')
    last.frame()
    last.draw('image', arch, 13, 0, 0, 24)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, t, last, end]


def repeat_sound_frames(frames, ticks_per_frame, seconds, count, first_gap, gap):
    """sub_82F50 : le son 0 relancé count fois au plus ; après chaque Scene_Render, s'il est fini (sub_41729) et que gap
    tops (first_gap la première fois) sont passés depuis le dernier lancement."""
    duration = seconds * 60
    starts = [0]
    wait = first_gap
    for f in range(1, frames):
        t = f * ticks_per_frame
        last = starts[-1] * ticks_per_frame
        if len(starts) < count and t >= last + duration and t >= last + wait:
            starts.append(f)
            wait = gap
    return starts


def midgame_10_a():
    """sub_82F50 (ovr234), partie avant la conversation 190 : palette 0, morceau 3, scène à 10 images/s dans la fenêtre
    (0, 24)-(319, 151), suites 1 à 11 ; son 0 de MIDNOISE.PAK#9 lancé au début puis relancé, 5 fois en tout
    (repeat_sound_frames) ; attente de 80 tops (20 sans son numérique)."""
    arch = midgam(10)
    s = ps.Shot(scene_ticks(10), [(arch, 0)], music=3, note='suites 1 à 11, 10 images/s')
    ps.play_animations(s, arch, list(range(1, 12)), x=0, y=24)
    for f in repeat_sound_frames(len(s.frames), s.ticks, noise_seconds(9, 0), 5, 61, 60):
        play_sound(s, 9, 0, f)
    wait = ps.hold(s, 80, note='80 tops')
    return [s, wait]


def midgame_10_b():
    """sub_82F50, partie après la conversation 190. Attente de 80 tops sur l'écran laissé par la conversation (non
    écrite) ; palette 12, suites 13 et 14 (10 images/s) ; palette 16, 12 images/s, suites 17 à 20 ; passage pas à pas de
    la palette 16 à la palette 15 (Palette_FadeStep_46DD3, 5 tops par pas : non exprimé, la palette 15 est écrite pour
    l'attente qui suit) ; 80 tops ; nouvelle scène à 12 images/s, palette 21, suites 22 à 31 ; 100 tops ; 8 images/s,
    palette 32, son 1, suites 33 à 43 ; son 2, suites 45 à 48 ; son 3 en boucle (sub_4180F, joué une fois), suites 52 à
    62 ; suites 64 à 68 trois fois ; suites 70 à 79 ; 200 tops ; fondu vers le noir (non exprimé), arrêt des sons et de
    la musique."""
    arch = midgam(10)
    a = ps.Shot(scene_ticks(10), [(arch, 12)], note='suites 13 et 14, 10 images/s')
    ps.play_animations(a, arch, [13, 14], x=0, y=24)
    b = a.follow(scene_ticks(12), [(arch, 16)], note='suites 17 à 20, 12 images/s')
    ps.play_animations(b, arch, [17, 18, 19, 20], x=0, y=24)
    morph = ps.hold(b, 80, palettes=[(arch, 15)], note='palette 15 (fin du passage depuis la 16), 80 tops')
    c = morph.follow(scene_ticks(12), [(arch, 21)], note='suites 22 à 31, 12 images/s')
    ps.play_animations(c, arch, list(range(22, 32)), x=0, y=24)
    pause = ps.hold(c, 100, note='100 tops')
    d = pause.follow(scene_ticks(8), [(arch, 32)], note='suites 33 à 79, 8 images/s')
    play_sound(d, 9, 1, 0)
    ps.play_animations(d, arch, list(range(33, 44)), x=0, y=24)
    play_sound(d, 9, 2, len(d.frames))
    ps.play_animations(d, arch, [45, 46, 47, 48], x=0, y=24)
    play_sound(d, 9, 3, len(d.frames))
    ps.play_animations(d, arch, list(range(52, 63)), x=0, y=24)
    for _ in range(3):
        ps.play_animations(d, arch, [64, 65, 66, 67, 68], x=0, y=24)
    ps.play_animations(d, arch, list(range(70, 80)), x=0, y=24)
    last = ps.hold(d, 200, note='200 tops')
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [a, b, morph, c, pause, d, last, end]


# fenêtre des scènes (0, 24)-(319, 151) : seules les lignes 0 à 127 de la surface de la scène sont recopiées à l'écran
WINDOW = (0, 24, 319, 151)
TEXT_KEY = 'WOG_MID_TEXT'
TEXT_FILE = 'WOG_MID_TEXT.IFF'
# Sous-titres de l'introduction (segment de données de WINGS_OF.EXE, dseg 3047h à 3113h), sans les codes de mise en
# page %X, %Y et %J : (texte, adresse)
INTRO_TEXTS = [
    ('World War I has been raging', 0x3047),
    ('since August 1914', 0x3067),
    ('Over 4 Million dead', 0x307D),
    ('11 Million wounded', 0x3095),
    ('4 Million missing or captured', 0x30AC),
    ('Only a brave few could rise above it,', 0x30CE),
    ('to battle man to man', 0x30F8),
    ('on fragile Wings of Glory', 0x3113),
]
# zone de texte (0, 152)-(319, 199) (sub_59CE5), lignes en Y = 10 et Y = 25 de la zone (push large 2000Ah, 20019h)
TEXT_ZONE_Y = 152
INTRO_SEED = 0


def write_texts(path):
    """FORM BEGN, un chunk TEXT par texte, dans l'ordre : lu par RSMidgame::InitFromBEGN sous la clé TEXT_KEY."""
    body = b''.join(midgame_iff.chunk('TEXT', s.encode('latin-1') + b'\0') for s, _ in INTRO_TEXTS)
    content = b'BEGN' + body
    open(path, 'wb').write(b'FORM' + struct.pack('>I', len(content)) + content)


class Intro:
    """État de Midgame01_PlayIntro_78A05 : horloge en tops, voix off (sons 0 à 8 de MIDNOISE.PAK#0, une à la fois,
    Midgame01_NextVoice_789C0) et sous-titres (minuterie var_52 / var_56). Un changement décidé après le dessin d'une
    image s'applique à l'image suivante."""

    def __init__(self):
        self.t = 0
        self.voice = -1
        self.voice_end = 0
        self.pending_voice = False
        self.texts = []
        self.text_start = 0
        self.text_wait = 0

    def start_voice(self):
        self.voice += 1
        self.voice_end = self.t + noise_seconds(0, self.voice) * 60
        self.pending_voice = True

    def voice_finished(self):
        return self.t >= self.voice_end

    def show(self, lines, wait, colour=15):
        self.texts = [(index, TEXT_ZONE_Y + y, colour) for index, y in lines]
        self.text_start = self.t
        self.text_wait = wait

    def text_due(self):
        return self.t >= self.text_start + self.text_wait

    def frame(self, shot):
        shot.frame()
        if self.pending_voice:
            play_sound(shot, 0, self.voice, len(shot.frames) - 1)
            self.pending_voice = False
        for n, (index, y, colour) in enumerate(self.texts):
            shot.current.append({'key': f'sous-titre{n}', 'kind': 'text', 'text': (TEXT_KEY, index), 'y': y,
                                 'align': 2, 'colour': colour})

    def advance(self, shot):
        self.t += shot.ticks


def intro_animations(state, shot, arch, entries, check=None, y=24):
    for e in entries:
        for im in range(ps.count(arch, e)):
            state.frame(shot)
            shot.stamp(arch, e, im, 0, y)
            state.advance(shot)
            if check is not None:
                check(state)


def midgame_01():
    """Midgame01_PlayIntro_78A05 (ovr225), introduction ; voir WOG_CINEMATIQUES.md § 3 quater."""
    arch = midgam(1)
    st = Intro()
    shots = []
    s0 = ps.Shot(1, [(arch, 0)], music=2, fade=3, note='entrée 1 en (0, 0), fondu depuis le noir')
    s0.frame()
    s0.draw('fond', arch, 1, 0, 0, 0)
    shots.append(s0)
    s1 = ps.Shot(scene_ticks(8), [(arch, 0)], note='suites 2 à 5, 8 images/s')
    st.start_voice()
    st.show([(0, 10), (1, 25)], 300)
    intro_animations(st, s1, arch, [2, 3, 4, 5])
    shots.append(s1)

    flags = {'playing': True, 'started': False, 'shown': False}

    def check2(state):
        if flags['playing']:
            if state.voice_finished():
                flags['timer'] = state.t + 50
                flags['playing'] = False
        elif state.t >= flags['timer'] and not flags['started']:
            state.start_voice()
            flags['started'] = True
        if state.text_due() and not flags['shown']:
            state.show([(2, 10)], 200)
            flags['shown'] = True

    s2 = s1.follow(scene_ticks(8), [(arch, 0)], note='suites 8 à 17')
    intro_animations(st, s2, arch, list(range(8, 18)), check2)
    shots.append(s2)

    flags = {'started': False, 'shown': False, 'timer': st.t + 65}

    def check3(state):
        if not flags['started'] and state.t >= flags['timer']:
            state.start_voice()
            flags['started'] = True
        if not flags['shown'] and state.text_due():
            state.show([(3, 10)], 200)
            flags['shown'] = True

    prev = s2
    for _ in range(2):
        flicker = prev.follow(9, [(arch, 0)], note='images 0 et 1 de l\'entrée 20 en alternance, 9 tops chacune (Stopwatch_WaitElapsed_5637A, 8 + 1)')
        start = st.t
        n = 0
        while st.t < start + 35:
            st.frame(flicker)
            flicker.stamp(arch, 20, n % 2, 0, 24)
            st.advance(flicker)
            n += 1
        shots.append(flicker)
        anim = flicker.follow(scene_ticks(8), [(arch, 0)], note='suites 20 à 25')
        intro_animations(st, anim, arch, list(range(20, 26)), check3)
        shots.append(anim)
        prev = anim

    flags = {'started': False, 'shown': False, 'timer': st.t + 15}

    def check4(state):
        if not flags['started'] and state.t >= flags['timer']:
            state.start_voice()
            flags['started'] = True
        if not flags['shown'] and state.text_due():
            state.show([(4, 10)], 150)
            flags['shown'] = True

    s4 = prev.follow(scene_ticks(8), [(arch, 0)], note='suites 31 à 37')
    intro_animations(st, s4, arch, list(range(31, 38)), check4)
    shots.append(s4)

    def immediate(text, wait, colour=15):
        done = {'voice': False, 'text': False}

        def check(state):
            if not done['voice']:
                state.start_voice()
                done['voice'] = True
            if not done['text'] and text is not None:
                state.show([text], wait, colour)
                done['text'] = True
        return check

    s5 = s4.follow(scene_ticks(13), [(arch, 41)], note='palette 41, 13 images/s, suites 42 et 43')
    intro_animations(st, s5, arch, [42, 43], immediate((5, 10), 150, 254))
    shots.append(s5)
    s6 = s5.follow(scene_ticks(20), [(arch, 45)], note='palette 45, 20 images/s, suites 46 à 52 (passage pas à pas vers la 44 non exprimé)')
    intro_animations(st, s6, arch, list(range(46, 53)), immediate((6, 10), 150))
    shots.append(s6)
    s7 = s6.follow(scene_ticks(20), [(arch, 44)], note='palette 44, suites 54 à 58')
    intro_animations(st, s7, arch, list(range(54, 59)), immediate((7, 10), 150))
    shots.append(s7)
    st.texts = []

    rng = random.Random(INTRO_SEED)
    clouds = []
    for _ in range(8):
        clouds.append((89 + rng.randrange(4), rng.randrange(356), rng.randrange(168)))
    s8 = ps.Shot(scene_ticks(13), [(arch, 59)], note='palette 59, 13 images/s, fond 6, 8 nuages, suites 60 à 88')
    s8.back_color = (6, 0, 24, 319, 151)
    st.start_voice()
    for e in range(60, 89):
        for im in range(ps.count(arch, e)):
            st.frame(s8)
            for n, (entry, x, y) in enumerate(clouds):
                s8.draw(f'nuage{n}', arch, entry, 0, x, 24 + y, clip=WINDOW)
            s8.draw('suite', arch, e, im, 0, 24)
            st.advance(s8)
    shots.append(s8)
    s9 = ps.Shot(scene_ticks(11), [(arch, 117)], note='palette 117, 11 images/s, suite 118')
    st.start_voice()
    intro_animations(st, s9, arch, [118])
    shots.append(s9)
    s10 = ps.Shot(scene_ticks(15), [(arch, 117)], note='fenêtre plein écran, suites 119 à 124, 15 images/s')
    st.frame(s10)
    s10.stamp(arch, 119, 0, 0, 0)
    st.advance(s10)
    intro_animations(st, s10, arch, list(range(119, 125)), y=0)
    shots.append(s10)
    held = ps.hold(s10, 100, note='100 tops')
    shots.append(held)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la voix et de la musique')
    end.frame()
    shots.append(end)
    return shots


WWISHPS = '..\\..\\DATA\\GAMEFLOW\\WWISHPS.PAK'
WWIPALS = '..\\..\\DATA\\GAMEFLOW\\WWIPALS.PAK'

# sub_7E3C0 : (palette de MIDGAM04, première suite, palette de WWIPALS, image de WWISHPS) selon la variable 271
MIDGAME_04_VARIANTS = [
    (0, 1, 5, 5),
    (5, 6, 13, 6),
]


def midgame_04(variant):
    """sub_7E3C0 (ovr228), partie qui suit la conversation. Avant : morceau 11 lancé (sub_13BB6), puis la conversation
    du registre (sub_14085, Conv_PlayScript_14F62), avec les trois noms de la partie ([si+3A7h], [si+3B6h], [si+3C5h]) :
    jouées par WOGGameFlow, pas dans ce fichier. Ensuite : palette de MIDGAM04, scène à 10 images/s dans la fenêtre
    (0, 24)-(319, 151), les 4 suites à partir de la première ; 50 tops ; l'image de WWISHPS (plein écran, palette de
    WWIPALS) et, pour chaque variable 261 à 270 posée, l'image (variable − 261) de l'entrée 7 de WWISHPS en (0, 0) : non
    écrites, elles dépendent des variables ; tenue 150 tops ou jusqu'à une touche ; fondu vers le noir (non exprimé),
    arrêt de la musique (sub_13C38)."""
    palette, first, wwipal, wwishp = MIDGAME_04_VARIANTS[variant]
    arch = midgam(4)
    s = ps.Shot(scene_ticks(10), [(arch, palette)], note=f'variante {variant}, suites {first} à {first + 3}, 10 images/s')
    ps.play_animations(s, arch, [first, first + 1, first + 2, first + 3], x=0, y=24)
    wait = ps.hold(s, 50, note='50 tops')
    board = ps.Shot(150, [(WWIPALS, wwipal)], note=f'image {wwishp} de WWISHPS (médailles non écrites), 150 tops')
    board.frame()
    board.draw('tableau', WWISHPS, wwishp, 0, 0, 0)
    end = ps.Shot(1, [], music=ps.MUSIC_STOP, note='arrêt de la musique')
    end.frame()
    return [s, wait, board, end]


FILES = [
    ('WOG_MID_01.IFF', midgame_01, ()),
    ('WOG_MID_02.IFF', midgame_02, ()),
    ('WOG_MID_03.IFF', midgame_03, ()),
    ('WOG_MID_04_0.IFF', midgame_04, (0,)),
    ('WOG_MID_04_1.IFF', midgame_04, (1,)),
    ('WOG_MID_05_A.IFF', midgame_05_a, ()),
    ('WOG_MID_05_B.IFF', midgame_05_b, ()),
    ('WOG_MID_06_A.IFF', midgame_06_a, ()),
    ('WOG_MID_06_B.IFF', midgame_06_b, ()),
    ('WOG_MID_07.IFF', midgame_07, ()),
    ('WOG_MID_14.IFF', midgame_14, ()),
] + [(f'WOG_MID_08_{r}.IFF', midgame_08, (r,)) for r in range(42)] + [
    ('WOG_MID_09_0.IFF', midgame_09, (0,)),
    ('WOG_MID_09_1.IFF', midgame_09, (1,)),
    ('WOG_MID_09_2.IFF', midgame_09, (2,)),
    ('WOG_MID_09_3.IFF', midgame_09, (3,)),
    ('WOG_MID_09_4.IFF', midgame_09, (4,)),
    ('WOG_MID_10_A.IFF', midgame_10_a, ()),
    ('WOG_MID_10_B.IFF', midgame_10_b, ()),
    ('WOG_MID_11_0.IFF', midgame_11, (0,)),
    ('WOG_MID_11_1.IFF', midgame_11, (1,)),
    ('WOG_MID_11_2.IFF', midgame_11, (2,)),
    ('WOG_MID_11_3.IFF', midgame_11, (3,)),
    ('WOG_MID_11_4.IFF', midgame_11, (4,)),
    ('WOG_MID_11_5.IFF', midgame_11, (5,)),
    ('WOG_MID_11_6.IFF', midgame_11, (6,)),
    ('WOG_MID_12_0.IFF', midgame_12, (0,)),
    ('WOG_MID_12_1.IFF', midgame_12, (1,)),
    ('WOG_MID_12_2.IFF', midgame_12, (2,)),
    ('WOG_MID_12_3.IFF', midgame_12, (3,)),
    ('WOG_MID_12_4.IFF', midgame_12, (4,)),
    ('WOG_MID_13_0.IFF', midgame_13, (0,)),
    ('WOG_MID_13_1.IFF', midgame_13, (1,)),
    ('WOG_MID_13_2.IFF', midgame_13, (2,)),
    ('WOG_MID_13_3.IFF', midgame_13, (3,)),
    ('WOG_MID_13_4.IFF', midgame_13, (4,)),
]


# ---------------------------------------------------------------------------
# Écriture : ps_midgame_iff.shot_chunk avec le plan en plein écran.

def text_chunks(frames, key, start, stop):
    """Un TEXE par texte affiché sans interruption (police 1 = CONVFONT), comme shot_chunk de ps_midgame_iff."""
    out = b''
    seg_start = start
    for i in range(start, stop + 1):
        cur = None if i == stop else next(it for it in frames[i] if it['key'] == key)
        first = next(it for it in frames[seg_start] if it['key'] == key)
        if cur is None or (cur['text'], cur['y'], cur['colour']) != (first['text'], first['y'], first['colour']):
            nb = 0 if i == len(frames) else i - seg_start
            out += midgame_iff.chunk('TEXE', midgame_iff.text(first['text'][0]) + struct.pack(
                '<bbHhhhhBHB', first['text'][1], 1, nb, 0, first['y'], 0, 0, first['colour'], seg_start,
                first['align']))
            seg_start = i
    return out


def shot_chunk(shot):
    fps, frames, sounds = ps.expand(shot)
    data = {'frames': frames}
    order = midgame_iff.merged_order(frames)
    bg = b''
    next_id = 0
    texts = b''
    for depth, key in enumerate(order):
        for start, stop in midgame_iff.runs(frames, key):
            sample = next(it for it in frames[start] if it['key'] == key)
            if sample['kind'] == 'text':
                texts += text_chunks(frames, key, start, stop)
                continue
            kind, chunk_data = midgame_iff.layer_chunks(data, key, start, stop, depth, next_id)
            if kind is None:
                continue
            next_id += 1
            bg += chunk_data
    code = sounds[0][0] + 1 if sounds else 0
    out = midgame_iff.chunk('SHTP', struct.pack('<iBHBBBBhBB', len(frames), shot.music, code, fps,
                                                1 if shot.wait else 0, 0, shot.fade, -1, 1, 1))
    if shot.palettes:
        out += midgame_iff.chunk('PALS', struct.pack('<H', len(shot.palettes)) +
                                 b''.join(midgame_iff.text(a) + struct.pack('<H', e) for a, e in shot.palettes))
    back = getattr(shot, 'back_color', None)
    if back is not None:
        out += midgame_iff.chunk('BCOL', struct.pack('<Bhhhh', *back))
    if bg:
        out += midgame_iff.chunk('BGND', bg)
    if texts:
        out += midgame_iff.chunk('TEXT', texts)
    for frame, (pak, entry) in sounds:
        out += midgame_iff.chunk('SOND', midgame_iff.text(pak) + struct.pack('<HH', entry, frame))
    return midgame_iff.chunk('SHOT', out)


def write(shots, path):
    midgame_iff.archive_path = lambda name: name
    body = b''.join(shot_chunk(s) for s in shots)
    content = b'ANIM' + midgame_iff.chunk('HEAD', struct.pack('<II', len(shots), 2)) + body
    open(path, 'wb').write(b'FORM' + struct.pack('>I', len(content)) + content)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--donnees', required=True)
    ap.add_argument('--rendu', action='store_true')
    ap.add_argument('sortie')
    a = ap.parse_args()
    ps.DATA = a.donnees
    sc_data.GAME = a.donnees
    os.makedirs(a.sortie, exist_ok=True)
    summaries = []
    for name, build, args in FILES:
        shots = build(*args)
        write(shots, os.path.join(a.sortie, name))
        summary = ps.summary(name, shots)
        summaries.append(summary)
        print(name, len(shots), 'plans', summary['secondes'], 's')
        if a.rendu:
            ps.render(shots, os.path.join(a.sortie, name.replace('.IFF', '.gif')))
    write_texts(os.path.join(a.sortie, TEXT_FILE))
    print(TEXT_FILE, len(INTRO_TEXTS), 'textes')
    with open(os.path.join(a.sortie, 'plans.json'), 'w') as f:
        json.dump(summaries, f, ensure_ascii=False, indent=1)


if __name__ == '__main__':
    main()
