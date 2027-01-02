# Cinématiques de Wings of Glory (`WINGS_OF.EXE`)

Rédigé le 2026-12-25 à la demande de Rémi. Fichiers produits au format des cinématiques de libRealSpace
(`SCAnimationArchive`, comme Strike Commander et Pacific Strike) par `tools/wog_midgame_iff.py`.

## 1. Lancement

`Gameflow_PlayMidgame_6741E` (commandes `PLAY_MIDGAME` et `GOTO_NEXT_MISSION` du déroulement, `README.md` § 5) coupe
la musique puis appelle la fonction de la cinématique n par un stub VROOMM :

| n | Archive | Fonction | Taille |
|---|---|---|---|
| 1 | `MIDGAM01.PAK` | `Midgame01_PlayIntro_78A05` (ovr225) | 6 545 lignes |
| 2 | `MIDGAM02.PAK` | `Midgame02_Play_7D36A` (ovr226) | 394 lignes |
| 3 | `MIDGAM03.PAK` | `Midgame03_Play_7D730` (ovr227) | 1 257 lignes |
| 4 | `MIDGAM04.PAK` | `Midgame04_Play_7E3C0` (ovr228) | 798 lignes |
| 5 | `MIDGAM05.PAK` | `Midgame05_Play_7EBA0` (ovr229) | 2 222 lignes |
| 6 | `MIDGAM06.PAK` | `Midgame06_Play_80380` (ovr230) | 2 206 lignes |
| 7 | `MIDGAM07.PAK` | `Midgame07_Play_819A0` (ovr231) | 1 132 lignes |
| 8 | `MIDGAM08.PAK` | `Midgame08_Play_82490` (ovr232) | 729 lignes |
| 9 | `MIDGAM09.PAK` | `Midgame09_Play_82C40` (ovr233) | 298 lignes |
| 10 | `MIDGAM10.PAK` | `Midgame10_Play_82F50` (ovr234) | 4 787 lignes |
| 11 | `MIDGAM11.PAK` | `Midgame11_Play_86155` (ovr235) | 782 lignes |
| 12 | `MIDGAM12.PAK` | `Midgame12_Play_868D0` (ovr236) | 634 lignes |
| 13 | `MIDGAM13.PAK` | `Midgame13_Play_86F80` (ovr237) | 298 lignes |
| 14 | `MIDGAM03.PAK` (`README.md` § 5) | `Midgame14_Play_87290` (ovr238) | 1 121 lignes |
| 15 | générique (`mycredit`) | `sub_58CB0` | |

Correspondance lue dans la table de cas de `Gameflow_PlayMidgame_6741E` (`off_67573`, n − 1) : un stub VROOMM par cas,
`sub_595A0` (n = 1) à `sub_59810` (n = 14). Les cinématiques 3, 4, 6, 7 et 14 reçoivent en plus trois adresses de
champs de la partie (`[si+3B6h]`, `[si+3A7h]`, `[si+3C5h]`), la 4 et la 8 aussi `di` (le registre du déroulement).
Les trois champs sont passés aux conversations (`sub_14085`) ; dans la cinématique 6, `[si+3C5h]` est comparé à
« Captain » (le grade) et `[si+3A7h]` est le nom gravé sur la tombe.
Cinématiques lues à ce jour : 1 à 14.

## 2. Le moteur

C'est celui de Pacific Strike (`../pacific/PACIFIC_CINEMATIQUES.md` § 2.1), noms de `WINGS_OF.EXE` :

| Élément | Fonction | Rôle |
|---|---|---|
| scène | `Scene_Create_1EE2D`(scène, images/s, couleur de fond, fenêtre) | groupe de calques (`LayerGroup_Construct_45C22`) ; couleur 255 = pas d'effacement |
| cadence | `Scene_SetFps_45DE3` | `[scène+10h]` = 60 ÷ images/s tops par image (au moins 1) ; horloge `dword_5E7D3` ; durée réelle d'une image : un top de plus (ci-dessous) |
| image de scène | `Scene_Render_1EED1`(scène) | dessine chaque calque, recopie la surface, attend `[scène+10h]` tops (`Stopwatch_WaitElapsed_5637A`) ; touche de sortie (`byte_603DE`) : la scène est finie |
| calque animé | `AnimLayer_Construct_46599`(0, ressource, x, y) | une entrée de PAK = une suite d'images, une image par image de scène |
| fin d'animation | `AnimLayer_IsFinished_4663A` | vrai quand le rang de l'image atteint le nombre d'images, donc après le dessin de la dernière |
| ajout, retrait | `LayerGroup_Add_45B40`, `LayerGroup_Remove_45B7D` | le retrait détruit le calque |
| ressource | `Resource_LoadEntry_1ECCB`(lecteur, entrée, ressource, mode) | charge l'entrée n de l'archive ouverte |
| fin | `Scene_Destruct_45CB8` | |

**Durée d'une image de scène.** `Scene_Render_1EED1` note l'horloge au début (`mov [si+15h], eax`) puis attend avec
`Stopwatch_WaitElapsed_5637A`, qui boucle tant que début + durée >= horloge (`cmp eax, dword_5E7D3` / `jnb`) : une
image dure 60 ÷ images/s **+ 1** tops (8 tops à 8 images/s, 5 tops à 15 images/s). Les attentes des cinématiques
(`ja` : début + durée > horloge) durent exactement leur nombre de tops. Les fichiers `WOG_MID_*.IFF` suivent cette
règle (`scene_ticks` dans `tools/wog_midgame_iff.py`). Pacific Strike a le même moteur ; ses fichiers `PS_*.IFF`
n'ont pas été changés.

## 3. Cinématique 2 (`Midgame02_Play_7D36A`)

```
archive MIDGAMES\MIDGAM02.PAK
palette : entrée 0, envoyée une fois (Palette_Upload_46BA1)
morceau 12 (Music_LoadTune_13AF4(12), lancé par sub_13BB6)
scène : 15 images/s (push 0Fh), couleur 255, fenêtre = l'écran entier
entrées 1 à 5 chargées
pour chaque entrée 1 à 5 : calque animé en (0, 0), une image de scène par image, jusqu'à la fin de la suite ; calque retiré
dernière image tenue 200 tops (mov [bp+var_18], 0C8h), ou jusqu'à la touche de sortie
arrêt de la musique (sub_13C38)
```

Entrées de `MIDGAM02.PAK` :

| Entrée | Contenu |
|---|---|
| 0 | palette (772 octets) |
| 1 | 24 images 320 × 200 ; l'image 0 couvre tout l'écran (noir), les suivantes ne couvrent que ce qui change |
| 2 | 3 images |
| 3 | 6 images |
| 4 | 11 images |
| 5 | 16 images |

Soit 60 images de 5 tops (5 s), puis 200 tops (3,3 s). C'est le logo « Wings of Glory » qui s'agrandit sur fond
noir.

## 3 bis. Cinématiques 8, 9, 12 et 13

**Variante selon l'avion (9, 12, 13).** La fonction teste les variables 760, 761, 762 et 763 dans cet ordre
(`GameVar_Get_A40C`, `push 2F8h` à `push 2FBh`) : la première posée donne v = 0, 1, 2 ou 3 ; aucune : v = 4. L'archive
alterne palette et image : palette = entrée 2v, images = entrée 2v + 1. Dans les données, les cinq variantes montrent
cinq avions différents (le même décor).

**Cinématique 9 (`sub_82C40`, ovr233) et 13 (`sub_86F80`, ovr237).** Code identique à trois valeurs près :

| | 9 | 13 |
|---|---|---|
| archive | `MIDGAM09.PAK` | `MIDGAM13.PAK` |
| morceau | 5 | 7 |
| image tenue | 150 tops (`mov [bp+var_20], 96h`) | 200 tops (`0C8h`) |

```
palette 2v chargée (Palette_LoadAndUpload_46E20), palette noire envoyée
image de l'entrée 2v + 1 dessinée en (0, 0) (sub_4A194)
morceau lancé
fondu du noir vers la palette (sub_46F0A, 2 balayages d'écran par étape)
image tenue (150 ou 200 tops)
fondu vers le noir (sub_46E45)
attente de la fin du morceau (sub_13CEA), arrêt de la musique (sub_13C38)
```

**Cinématique 12 (`sub_868D0`, ovr236).**

```
palette 2v, palette noire envoyée puis la palette 2v d'un coup
morceau 0
scène à 6 images/s (push 6), suite de l'entrée 2v + 1 en (0, 0) (8 images)
fin de la suite : arrêt de la musique
```

La voix de `CESTALK.PAK` (archive ouverte par la fonction) n'est jouée que si `[bp+var_1]` ≠ 0 (`sub_1A714`) ; cette
variable est mise à 0 au début (`mov [bp+var_1], 0`) et n'est pas changée : la voix n'est jamais jouée.

**Cinématique 8 (`sub_82490`, ovr232).** Reçoit le registre du déroulement (`di` dans `Gameflow_PlayMidgame_6741E`) ;
dans `GAMEFLOW.IFF`, chaque `PLAY_MIDGAME 8` suit un `LOAD_CONSTANT` de 1 à 41.

```
palette 0, palette noire envoyée
morceau 8
entrée registre + 7 chargée (mov ax, [bp+arg_0] / add ax, 7)
scène à 12 images/s ; palette 0 envoyée d'un coup
entrées 1 à 6 en (0, 0), l'une après l'autre (un journal qui tourne et grossit)
touche de sortie : fin
image de l'entrée registre + 7 en (0, 0) (une page de journal), tenue 150 tops
fondu vers le noir, attente de la fin du morceau, arrêt de la musique
```

`CESTALK.PAK` est aussi ouverte, sans voix jouée dans cette fonction.

**Non exprimé dans le format** : le fondu vers le noir et l'attente de la fin du morceau ; le dernier plan de chaque
fichier arrête la musique.

## 3 ter. Cinématiques 3, 4, 5, 6, 7, 10, 11 et 14

**Sons.** Les cinématiques ouvrent `NOISE\MIDNOISE.PAK` si le son numérique est présent (`word_5CF9F`) et en chargent
une entrée, elle-même une archive de sons (`sub_5252A`) ; chaque son a l'en-tête des sons de `DIGITAL.PAK`
(`WOG_SON.md` § 2 : nombre d'échantillons, fréquence 11025 Hz). Fonctions du son (seg095) :

| Fonction | Rôle |
|---|---|
| `Sound_PrepareSlot_412F9`(carte, emplacement, sons, rang) | prépare un emplacement avec un son de l'archive |
| `Sound_Play_4163D`(carte, emplacement, …) | lance le son une fois, rend une poignée |
| `Sound_PlayLoop_4180F`(carte, emplacement, …) | lance le son en boucle (bornes de boucle du son passées au pilote) |
| `Sound_IsFinished_41729`(carte, poignée) | vrai quand plus aucune voix ne porte la poignée |
| `Sound_SetLevel_41B2A`(carte, poignée, valeur) | champ +26h de la voix (volume probable) |
| `Sound_Stop_417DC`(carte, poignée) | arrête la voix |
| `Sound_Release_41495`(carte, emplacement) | libère l'emplacement |
| `Sound_LoadDigital_4137E`(carte, n) | charge le son n de `SOUND\DIGITAL.PAK` (`Sound_LoadDigitalEntry_40FF9`) |

Dans le fichier, un son est un chunk `SOND` (archive `..\..\DATA\NOISE\MIDNOISE.PAK#e`, rang du son, image) ; un
son en boucle est écrit une fois.

**Conversations.** Une conversation (`sub_14085` puis `Conv_PlayScript_14F62`) coupe la cinématique : le fichier ne
contient que la partie qui la suit ou la précède, `WOGGameFlow` joue la conversation entre deux fichiers. Le morceau,
lancé avant la première conversation, continue pendant les conversations.

**Fenêtre.** Les scènes des cinématiques 3 à 7, 10 et 14 ont la fenêtre (0, 24)-(319, 151) : leurs calques sont écrits
en (0, 24). Celles de la 8, 9, 11, 12 et 13 ont l'écran entier.

**Cinématique 3 (`Midgame03_Play_7D730`).** Sons de `MIDNOISE.PAK#2`.

```
morceau 13
conversation 82
fondu vers le noir, entrée 0 en (0, 0), fondu depuis le noir vers la palette relevée avant (sub_46B83)
conversation 186 sur ce fond
palette 1, scène à 12 images/s, suites 2 à 9
son 0, attente de 60 tops
20 images/s, suites 10 et 11 ; son 1 quand la suite 11 montre son image 1
fondu vers le noir
conversation 187
arrêt de la musique
```

Fichier `WOG_MID_03.IFF` : de la palette 1 au fondu vers le noir.

**Cinématique 14 (`Midgame14_Play_87290`).** Même archive (`MIDGAM03.PAK`) et mêmes sons que la 3.

```
morceau 13
conversation 275 (274 si la variable 271 est posée)
fondu vers le noir, image 0 de l'entrée 2 en (0, 24), fondu depuis le noir vers la palette 1 (1 balayage par étape)
les suites 2 à 11 et les sons de la 3
fondu vers le noir, arrêt de la musique
```

Fichier `WOG_MID_14.IFF` : tout ce qui suit la conversation.

**Cinématique 4 (`Midgame04_Play_7E3C0`).** Variante selon la variable 271 :

| Variable 271 | Palette de `MIDGAM04` | Suites | Palette de `WWIPALS.PAK` | Image de `WWISHPS.PAK` |
|---|---|---|---|---|
| nulle | 0 | 1 à 4 | 5 | 5 |
| posée | 5 | 6 à 9 | 13 | 6 |

```
morceau 11
conversation du registre, avec les trois noms de la partie
palette de MIDGAM04, scène à 10 images/s, les 4 suites
attente de 50 tops
palette de WWIPALS, image de WWISHPS en (0, 0) (une vareuse)
pour chaque variable 261 à 270 posée : image (variable − 261) de l'entrée 7 de WWISHPS en (0, 0) (une médaille)
tenue 150 tops ou jusqu'à une touche
fondu vers le noir, arrêt de la musique
```

Fichiers `WOG_MID_04_0.IFF` et `WOG_MID_04_1.IFF` : ce qui suit la conversation. **Les médailles ne sont pas écrites** :
elles dépendent des variables 261 à 270, le format n'a pas de condition.

**Cinématique 4 lancée par `GOTO_NEXT_MISSION`.** `GOTO_NEXT_MISSION` arrête la musique (`sub_13C38`(0)), puis
appelle `Gameflow_MedalConversation_D20A` ; si elle rend une conversation, `Gameflow_PlayMidgame_6741E`(4, cette
conversation) : la conversation de remise de médaille, puis la vareuse avec les médailles. La fonction lit les victoires
du joueur v (mot `[partie+2AEh]`, premier mot du bloc de 26 octets du pilote 0) ; tests dans l'ordre, le premier qui
réussit pose sa variable et rend sa conversation :

| Victoires v | Variable testée et posée | Condition en plus | Conversation |
|---|---|---|---|
| 5 ou plus | 261 | variable 271 nulle | 207 |
| 10 ou plus | 262 | variable 271 nulle | 208 |
| 15 ou plus | 263 | variable 271 nulle | 209 |
| 20 ou plus | 264 | variable 271 nulle | 210 |
| 30 ou plus | 266 | variable 271 nulle | 212 |
| 30 ou plus | 266 | variable 271 posée | 211 |
| 60 ou plus | 270 | variable 271 nulle | 214 |
| 60 ou plus | 270 | variable 271 posée | 213 |

Aucun test réussi : 0, pas de cinématique. Les variables 261 à 270 sont celles des médailles dessinées sur la vareuse.

**Les victoires** : `Gameflow_ReadMisn2Op_67CD9` lit le chunk `KILL` du compte rendu de vol (`misn2op`) : pour chaque
pilote du vol, un mot (nombre) et son nom ; le nombre est ajouté au premier mot du bloc du pilote de même nom (8 noms,
table `dseg 0A48h`, rang 0 = le joueur). Si le chunk existe, chaque autre pilote actif (mot `[bloc+4]` non nul) qui
n'y figure pas gagne 1 victoire une fois sur deux (`Math_RandomScale_39596(100)` < 50). Dans `EGLORY.EXE`, le nombre
écrit est le mot `[pilote+50h]` (fonction en 13D43h), augmenté de 1 (fonction en 11D4Eh, `inc dword ptr [edx + 0x50]`)
quand le pilote abat un objet de type 6, 25 ou 27 qui n'est pas de son camp.

**Cinématique 5 (`Midgame05_Play_7EBA0`).**

```
morceau 9
conversation 189
palette 14, entrée 15 en (0, 24), tenue 300 tops ou jusqu'à une touche
conversation 188
palette 0, scène à 10 images/s
son 9 de SOUND\DIGITAL.PAK (Sound_LoadDigital_4137E) en boucle, niveau 128
suites 1 à 7
palette 8, niveau 255 ; suites 9 à 11, sub_41C28(−40) sur le son à chaque image (rôle non établi)
son libéré
palette 12, entrée 13 en (0, 24), tenue 300 tops
fondu vers le noir (3 balayages), attente de la fin du morceau, arrêt de la musique
```

Fichiers `WOG_MID_05_A.IFF` (entre les deux conversations) et `WOG_MID_05_B.IFF` (après la conversation 188 ; son
joué une fois, archive `..\..\DATA\SOUND\DIGITAL.PAK`, entrée 9).

**Cinématique 6 (`Midgame06_Play_80380`).** Sons de `MIDNOISE.PAK#5`.

```
palette 0, morceau 10, scène à 10 images/s, suites 1 à 4
conversation : variable 271 nulle, 192 si le grade est « Captain », 191 sinon ; posée, 193 si « Captain », 194 sinon
palette 6, entrée 7 en (0, 24) (la tombe)
nom [si+3A7h] en majuscules, 19 caractères au plus, police de l'entrée 5, en (164, 97) (Text_DrawWithFont_1391A, mode 1)
tenue 300 tops ou jusqu'à une touche
palette 8 ; son 0 lancé trois fois en boucle, niveau 128
suites 9 à 19 ; son 1 quand la suite 14 montre son image 4, la suite 16 son image 4, la suite 17 son image 12
pendant la suite 19 : niveau des trois boucles − 30 à chaque image ; boucles arrêtées
attente de la fin du morceau, arrêt de la musique
```

Fichiers `WOG_MID_06_A.IFF` (avant la conversation) et `WOG_MID_06_B.IFF` (après). **Le nom n'est pas écrit** : c'est
le premier des trois champs passés aux conversations, celui que le code `$S` remplace (`Conv_DrawText_145D8` :
`cmp byte ptr [di+1], 53h` puis `push word ptr [bx]`), écrit en majuscules avec la police de l'entrée 5 de
`MIDGAM06.PAK`, que les polices du format (`CONVFONT`) ne remplacent pas.

**Cinématique 7 (`Midgame07_Play_819A0`).** Sons de `MIDNOISE.PAK#6`. Pas de conversation.

```
palette 0 et palette 2 chargées, morceau 14, scène à 10 images/s
son 0, suite 1
fondu vers le noir
image 0 de l'entrée 3 en (0, 24), fondu depuis le noir vers la palette 2 (2 balayages par étape)
son 1, suites 3, 4 et 5
arrêt de la musique
```

La police `CONVFONT` est chargée, aucun texte n'est écrit. Fichier `WOG_MID_07.IFF`.

**Cinématique 10 (`Midgame10_Play_82F50`).** Sons de `MIDNOISE.PAK#9` (4 sons).

```
morceau 3, palette 0, scène à 10 images/s, suites 1 à 11
son 0 lancé au début, relancé quand il est fini et que 61 tops (puis 60) sont passés, 5 fois en tout
attente de 80 tops (20 sans son numérique)
conversation 190
attente de 80 tops
palette 12, suites 13 et 14
palette 16, 12 images/s, suites 17 à 20
passage pas à pas de la palette 16 à la palette 15 (Palette_FadeStep_46DD3, 5 tops par pas)
attente de 80 tops
nouvelle scène à 12 images/s, palette 21, suites 22 à 31
attente de 100 tops
8 images/s, palette 32, son 1, suites 33 à 43
son 2, suites 45 à 48
son 3 en boucle, suites 52 à 62
suites 64 à 68, trois fois
suites 70 à 79
attente de 200 tops, fondu vers le noir, arrêt des sons et de la musique
```

Fichiers `WOG_MID_10_A.IFF` (jusqu'à l'attente qui précède la conversation) et `WOG_MID_10_B.IFF` (à partir de la
palette 12). Non exprimés : l'attente de 80 tops sur l'écran laissé par la conversation, le passage pas à pas de
palette (la palette 15 est écrite pour l'attente qui suit), le fondu final. Les palettes 44, 51, 63 et 69 de l'archive
ne sont pas chargées par la fonction.

**Cinématique 11 (`Midgame11_Play_86155`).** Sons de `MIDNOISE.PAK#10`. Variante, première suite, nombre de suites et
plaque, dans l'ordre des tests :

| Variante | Condition | Première suite | Suites | Plaque de `LDEPLAK.SHP` |
|---|---|---|---|---|
| 0 | variable 760 | 1 | 5 | 0 |
| 1 | variable 761, variable 271 nulle | 7 | 6 | 1 |
| 2 | variable 761, variable 271 posée | 31 | 6 | 5 |
| 3 | variable 762 | 19 | 5 | 3 |
| 4 | variable 763 | 14 | 4 | 2 |
| 5 | variable 764 | 25 | 5 | 4 |
| 6 | aucune | 1 | 5 | 6 |

```
palette = entrée (première suite − 1), morceau 0, scène à 12 images/s
les suites l'une après l'autre en (0, 0)
son 0 (une fois) quand la 2e suite dépasse son image 6
à partir de la 3e suite : son 1 en boucle dès que le son 0 est fini
plaque de LDEPLAK.SHP en (82, 171) (Midgame11_DrawPlaque_860F0)
```

Fichiers `WOG_MID_11_0.IFF` à `WOG_MID_11_6.IFF`, un par variante. **La plaque n'est pas écrite** : elle est
dessinée après la destruction de la scène, et `LDEPLAK.SHP` est un fichier d'images à lui seul, alors qu'un calque du
format renvoie à une entrée de PAK.

## 3 quater. Cinématique 1, l'introduction (`Midgame01_PlayIntro_78A05`)

**Voix off** : sons 0 à 8 de `MIDNOISE.PAK#0`, préparés dans les emplacements 0 à 8 (`Sound_PrepareSlot_412F9`).
`Midgame01_NextVoice_789C0` libère l'emplacement du compteur (−1 au départ), l'incrémente et lance le son suivant
si `byte_603B4` est posé : un seul son à la fois, chaque appel coupe le précédent.

**Sous-titres** : textes du segment de données, écrits si `byte_603B5` est posé, dans la zone de texte (0, 152)-(319, 199)
(`sub_59CE5`), police `CONVFONT`, couleur 15 (`Widget_Method_Dispatch8_48CAB(15)`), centrés (`%J`) :

| Texte | Adresse | Y dans la zone | Couleur |
|---|---|---|---|
| World War I has been raging | dseg 3047h | 10 | 15 |
| since August 1914 | dseg 3067h | 25 | 15 |
| Over 4 Million dead | dseg 307Dh | 10 | 15 |
| 11 Million wounded | dseg 3095h | 10 | 15 |
| 4 Million missing or captured | dseg 30ACh | 10 | 15 |
| Only a brave few could rise above it, | dseg 30CEh | 10 | 254 |
| to battle man to man | dseg 30F8h | 10 (X = 160) | 15 |
| on fragile Wings of Glory | dseg 3113h | 10 (X = 160) | 15 |

Chaque nouveau sous-titre efface la zone (`sub_59D12`) ; la minuterie `var_52` / `var_56` donne le moment du suivant.

```
scène à 8 images/s, fenêtre (0, 24)-(319, 151), couleur 255
entrée 1 en (0, 0) de l'écran, morceau 2, fondu depuis le noir vers la palette 0 (3 balayages par étape)
séquence 1 : voix 0 ; sous-titres « World War I has been raging » et « since August 1914 », minuterie 300 tops ; suites 2 à 5
séquence 2 : suites 8 à 17 ; quand la voix 0 est finie, 50 tops puis voix 1 ; à 300 tops, « Over 4 Million dead », minuterie 200
séquence 3, deux fois : images 0 et 1 de l'entrée 20 en (0, 24) en alternance, 8 + 1 tops chacune, pendant 35 tops ; suites 20 à 25 ; voix suivante 65 tops après le début de la séquence ; à 200 tops, « 11 Million wounded », minuterie 200
séquence 4 : suites 31 à 37 ; voix suivante après 15 tops ; à 200 tops, « 4 Million missing or captured », minuterie 150
séquence 5 : 13 images/s, palette 41, suites 42 et 43 ; voix suivante et « Only a brave few could rise above it, » (couleur 254) dès la première image
séquence 6 : nouvelle scène à 20 images/s, palette 45, suites 46 à 52 ; voix et « to battle man to man » dès la première image ; à partir de 50 tops, la palette va pas à pas vers la palette 44 (Palette_FadeStep_46DD3)
séquence 7 : nouvelle scène à 20 images/s, suites 54 à 58 ; voix et « on fragile Wings of Glory » dès la première image ; zone de texte effacée à la fin
séquence 8 : nouvelle scène à 13 images/s, couleur de fond 6, palette 59 ; 8 calques fixes (Layer_Construct_45F57) : entrée 89 + hasard(4), x = hasard(356), y = hasard(168) ; voix ; suites 60 à 88
séquence 9 : nouvelle scène, 11 images/s, palette 117, voix 8 ; suite 118
séquence 10 : scène à 15 images/s, fenêtre agrandie à l'écran entier (var_92 = 0, var_90 = 0, var_8E = 319, var_8C = 199) ; image 0 de l'entrée 119 en (0, 0), découverte en 25 pas de la fenêtre à l'écran (UI_ApplyEncodingHelper_47B38) ; suites 119 à 124
attente de 100 tops ; voix libérées, arrêt de la musique
```

Fichiers `WOG_MID_01.IFF` (16 plans, 41,3 s) et `WOG_MID_TEXT.IFF` (table des textes, ci-dessous). L'outil rejoue les
minuteries avec la durée des voix lue dans les données (`Intro` dans `tools/wog_midgame_iff.py`) : les 9 voix et les
8 sous-titres tombent chacun dans leur séquence. La couleur de fond 6 de la séquence 8 est écrite dans un chunk `BCOL`
(couleur, puis rectangle gauche, haut, droite, bas : 6, 0, 24, 319, 151), que `SCAnimationPlayer::fillBackColor` peint
avant les calques à chaque image (format ajouté le 2026-12-25 à la demande de Rémi ; sans `BCOL`, rien ne change :
noir effacé pour les plans à bandes, rien pour les plans en plein écran). Non exprimés : le passage pas à pas de la palette 45 à la 44 (la séquence 7 est écrite
avec la palette 44), la découverte progressive de l'image 119 (écrite d'un coup), la coupure d'une voix par la
suivante. Les 8 positions tirées au hasard sont tirées une fois par l'outil (`random.Random(0)`). Les nuages sont découpés par la fenêtre (0, 24)-(319, 151) : y va jusqu'à
167 dans la surface de la scène, dont seules les lignes 0 à 127 sont recopiées à l'écran.

**Table des textes.** Le jeu est multilingue, mais libRealSpace n'a que l'anglais pour l'instant (décision de Rémi du
2026-12-25) : les textes anglais du segment de données sont rangés dans `WOG_MID_TEXT.IFF`, `FORM BEGN` avec un chunk
`TEXT` par texte (chaîne terminée par 0), dans l'ordre du tableau ci-dessus, comme `STRTTEXT.IFF` de Pacific Strike.
Un `TEXE` de clé `WOG_MID_TEXT` et de numéro n affiche le texte n, police 1 (`CONVFONT`), alignement 2 (centré),
y = 152 + Y. `R4MidgamePreview::loadWingsTexts` lit ce fichier dans `./assets` (`RSMidgame::InitFromBEGN`).

## 4. Le fichier produit

`tools/wog_midgame_iff.py` reprend les plans de `tools/ps_midgame_iff.py` (classes `Shot`, `hold`,
`play_animations`) :

- **une image du jeu = un calque** qui reste jusqu'à la fin du plan, les calques rangés dans l'ordre où le jeu les pose
  (même règle que Pacific Strike : la scène n'efface pas) ;
- **plan en plein écran** (`full_screen` = 1 dans `SHTP`) : les images couvrent les 200 lignes, le lecteur de
  libRealSpace ne doit pas dessiner les bandes noires ;
  les cinématiques à fenêtre (0, 24)-(319, 151) gardent `full_screen` = 1 : les bandes noires de libRealSpace
  s'arrêtent à la ligne 146, la fenêtre du jeu va jusqu'à la ligne 151 ;
- palette : chunk `PALS` = (`MIDGAM02.PAK`, entrée 0) ;
- musique : numéro 12, celui que `WOGGameFlow::opSetMusicWOG` passe déjà à `Mixer.playMusic` ;
- l'arrêt de la musique est un dernier plan d'une image, musique 254.

`WOG_MID_02.IFF` : 3 plans (60 images à 12 images/s ; 200 images à 60 images/s ; 1 image).

Fichiers et choix par `WOGGameFlow` (règle retenue avec Rémi : un fichier par variante ou par morceau) :

| Cinématique | Fichiers | Choix |
|---|---|---|
| 1 | `WOG_MID_01.IFF` | |
| 1 | `WOG_MID_TEXT.IFF` | table des textes (sous-titres de l'introduction) |
| 2 | `WOG_MID_02.IFF` | |
| 8 | `WOG_MID_08_0.IFF` à `WOG_MID_08_41.IFF` | registre du déroulement |
| 9 | `WOG_MID_09_0.IFF` à `WOG_MID_09_4.IFF` | variante v (variables 760 à 763) |
| 12 | `WOG_MID_12_0.IFF` à `WOG_MID_12_4.IFF` | variante v |
| 13 | `WOG_MID_13_0.IFF` à `WOG_MID_13_4.IFF` | variante v |
| 3 | `WOG_MID_03.IFF` | après la conversation 186, avant la 187 |
| 4 | `WOG_MID_04_0.IFF` | après la conversation, variable 271 nulle |
| 4 | `WOG_MID_04_1.IFF` | après la conversation, variable 271 posée |
| 5 | `WOG_MID_05_A.IFF` | entre les conversations 189 et 188 |
| 5 | `WOG_MID_05_B.IFF` | après la conversation 188 |
| 6 | `WOG_MID_06_A.IFF` | avant la conversation |
| 6 | `WOG_MID_06_B.IFF` | après la conversation |
| 7 | `WOG_MID_07.IFF` |  |
| 10 | `WOG_MID_10_A.IFF` | avant la conversation 190 |
| 10 | `WOG_MID_10_B.IFF` | après la conversation 190 |
| 11 | `WOG_MID_11_0.IFF` | variante 0 |
| 11 | `WOG_MID_11_1.IFF` | variante 1 |
| 11 | `WOG_MID_11_2.IFF` | variante 2 |
| 11 | `WOG_MID_11_3.IFF` | variante 3 |
| 11 | `WOG_MID_11_4.IFF` | variante 4 |
| 11 | `WOG_MID_11_5.IFF` | variante 5 |
| 11 | `WOG_MID_11_6.IFF` | variante 6 |
| 14 | `WOG_MID_14.IFF` | après la conversation |

## 5. Reste à faire

- les textes et images qui dépendent de la partie : médailles de la 4 (variables 261 à 270), nom gravé sur la tombe
  de la 6 (`$S`, en majuscules, police de l'entrée 5 de `MIDGAM06.PAK`) ;
- le générique (`sub_58CB0`) ;
- dans la lecture : le fond de la conversation 186 (entrée 0 de `MIDGAM03`), l'arrêt de la musique après la
  conversation 187 (cinématique 3) ; les victoires au hasard des équipiers absents du chunk `KILL`.

## 6. Lecture dans libRealSpace

- `WOGAnimationPlayer` (`src/wings_of_glory`, sur le modèle de `PSAnimationPlayer`) : `init` charge `CONVFONT`
  (polices 0 et 1) et `./assets/WOG_MID_TEXT.IFF` (clé `WOG_MID_TEXT`) ; `loadFile` lit un `WOG_MID_*.IFF`. La lecture
  elle-même est celle de `SCAnimationPlayer` (couleur des textes, zone de texte, `BCOL`, sons convertis par
  `WOGSound::makeVoc`).
- `WOGGameFlow::opPlayMidgameWOG` appelle `playWOGMidgame(n, registre)`, qui met dans la file d'activités les fichiers
  et les conversations de la cinématique n (tableau du § 4 ; conversations du § 3 ter), lance le morceau des
  cinématiques 3, 4, 5 et 14 avant la première conversation, et choisit la variante : `planeVariant` (variables 760
  à 763, pour 9, 12 et 13), `midgame11Variant` (760 à 764 et 271), variable 271 (4 et 14), variable 271 et
  `WOGGameState.rank` comparé à « Captain » (6), registre (4 et 8). Générique (15) : trace « pas encore portée ».
- `WOGShot` (dérivé de `SCShot`, sur le modèle de `PSShot`) : les cinématiques 8, 9, 11, 12 et 13 sont lues directement
  dans les archives `MIDGAMnn.PAK`, sans fichier `WOG_MID_*.IFF`. Il enchaîne les suites d'images, l'image tenue, les
  fondus (2 balayages par niveau de couleur, 70 balayages par seconde), l'attente de la fin du morceau et l'arrêt de la
  musique. Échap, espace ou un clic passent la scène.

| Cinématique | Méthode de `WOGGameFlow` | Archive | Morceau |
|---|---|---|---|
| 8 | `queueNewspaper` | `MIDGAM08.PAK` | 8 |
| 9 | `queuePlaneImage` | `MIDGAM09.PAK` | 5 |
| 11 | `queueDeparture` (`WOGDepartureShot`) | `MIDGAM11.PAK` | 0 |
| 12 | `queuePlaneAnimation` | `MIDGAM12.PAK` | 0 |
| 13 | `queuePlaneImage` | `MIDGAM13.PAK` | 7 |

- `WOGDepartureShot` : bruit 0 de `MIDNOISE.PAK#10` à l'image 7 de la 2e suite, bruit 1 en boucle dès qu'il est fini, et la
  plaque de `LDEPLAK.SHP` en (82, 171) sur la dernière image. Les plaques portent le texte « LOADING MISSION » :
  `WOGGameFlow::flyMission` réaffiche la dernière image avant de charger le vol.
- `WOGMainMenu` : après 30 s sans choix, l'introduction (`WOG_MID_01.IFF`).
- Médailles : `SCGameFlow::applyMissionReport` est virtuelle ; `WOGGameFlow::applyMissionReport` ajoute à
  `WOGGameState.slots[0].value` (premier mot du bloc du joueur) les avions abattus par le joueur pendant le vol
  (`mission_report.kills[PLAYER][AIR_KILL]`, compté par `plane_down` ; correspondance avec les types 6, 25 et 27
  d'`EGLORY.EXE` non vérifiée). `WOGGameFlow::opGotoNextMission` arrête la musique, appelle `medalConversation`
  (tableau ci-dessus) et lance la cinématique 4 avec la conversation rendue, puis passe à la mission suivante.
