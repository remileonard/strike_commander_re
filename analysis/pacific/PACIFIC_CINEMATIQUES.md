# Cinématiques et animations de Pacific Strike (PACIFIC.EXE)

Rédigé le 2026-11-28, à la demande de Rémi, pour préparer leur portage dans libRealSpace. Lu dans
`analysis/pacific/annotated_segments/` (ovr378, ovr384, ovr385, ovr397, seg142, seg154, ovr373, ovr392, ovr393).
Vérifié le même jour sur `PACIFIC.DAT` (fichiers, nombre d'images, `MAPDATA.IFF`, `STRING.IFF`) et par un rendu de
référence de chaque séquence (`tools/ps_midgame_render.py`, § 9).

Les noms en italique sont ceux attribués le 2026-11-28 dans `known_functions.json` (liste au § 8).
Toutes les positions sont en pixels de l'écran 320 × 200. Les couleurs sont des composantes VGA de 0 à 63. Les durées
sont en tops de l'horloge du jeu (`dword_7B29D`) ; 5 tops par image donnent les 12 images/s déclarées à la création de
la scène, ce qui correspond à une horloge à 60 Hz, comme dans OPTEST.

## 1. Inventaire

Pacific Strike n'a pas de grandes cinématiques écrites en code comme les `midgames` de Strike Commander (mid1 et les
autres, `MIDGAME_SYSTEM.md`). Ses animations hors vol sont six petites séquences :

| N° | Séquence | Lancée par | Fonction | Fichiers |
|---|---|---|---|---|
| 1 | départ (« Leaving … ») : la flotte quitte le port | `TRAVEL` (18) | *`Travel_PlayDeparture_D1EB9`* | `MIDGAMES\DEPART.PAK`, `MIDGAMES\MIDGAME.PAL` entrée 2, `FONTS\CONVFONT.SHP`, `GAMEFLOW\STRING.IFF` (`PLAC`, `DATE`) |
| 2 | carte du trajet | `TRAVEL` (18) | *`Travel_PlayRouteMap_D254D`* | `GAMEFLOW\MAPDATA.IFF`, `MIDGAMES\MIDMAP.PAK`, `FONTS\MAPFONT.SHP` |
| 3 | arrivée : la flotte arrive au mouillage | `TRAVEL` (18) | *`Travel_PlayArrival_D1A1C`* | `MIDGAMES\ARRIVE.PAK`, `MIDGAMES\MIDGAME.PAL` entrée 1 |
| 4 | dans le hangar, l'ascenseur monte l'avion vers le pont d'envol | `LAUNCH_MISSION` (22) | *`Deck_PlayLaunch_D9A80`* | `MIDGAMES\BACKGRND.PAK`, `MIDGAMES\ELEVATOR.PAK`, `MIDGAMES\<avion>.PAK`, `MIDGAMES\SKYWISE.PAK`, `GAMEFLOW\OPTSHPS.PAK`, `GAMEFLOW\STRTSPCH.PAK` |
| 5 | l'ascenseur redescend l'avion dans le hangar | fin d'un vol (§ 5.3) | *`Deck_PlayReturn_DA5B0`* | mêmes fichiers que 4, sans `OPTSHPS` ni `STRTSPCH` |
| 6 | funérailles en mer | `PLAY_ENDING` (2), argument hors de 1 à 5 | `Gameflow_PlayFuneral_E4EBB` → *`Funeral_Play_E4C5A`* | `MIDGAMES\FUNERAL.PAK`, `MIDGAMES\FUNERAL.PAL`, `GAMEFLOW\STRTSPCH.PAK` |
| 7 | introduction | menu principal, une seule fois (§ 11) | *`Intro_Play_D6C6E`* | `MIDGAMES\INTRO.PAK`, `MIDGAMES\INTRO.PAL`, `GAMEFLOW\STRTSPCH.PAK`, `GAMEFLOW\STRTTEXT.IFF`, conversations 182 et 183 |

`PLAY_SHOT` (8, `Gameflow_PlayShot_C7A2C`, `OPTIONS.IFF` : `ESTB`, `SHOT`…) affiche les plans fixes du déroulement ; il
n'a pas été relu ici (§ 7).

Les noms de fichiers sont formés par `Path_BuildComposite` à partir d'une table de dossiers et d'extensions
(*`PathTable_GetEntry_C54EE`* : rend le texte n de la table). D'après
les fichiers présents dans `PACIFIC.DAT` : dossier 1 = `GAMEFLOW`, 3 = `FONTS`, 4 = `MIDGAMES` ; extension 80 = `.PAK`,
81 = `.IFF`, 83 = `.SHP`, 84 = `.PAL`.

`MIDGAMES` contient aussi `INTRO.PAK` / `INTRO.PAL` (8 entrées, l'introduction, § 11) et `ENDGAME.PAK` / `ENDGAME.PAL`
(10 entrées, la fin du jeu, pas encore lue) : chaque entrée y est elle-même une archive PAK de suites d'images.

## 2. Ce qui est commun

### 2.1 Le moteur

C'est une version réduite du moteur des cinématiques d'OPTEST (`MIDGAME_SYSTEM.md` § 3), dans seg154 :

| Élément | Fonction | Rôle |
|---|---|---|
| scène | *`Scene_Create_60273`*(scène, images/s, couleur de fond, fenêtre) | groupe de calques (`LayerGroup_Construct_66650`) ; les cinématiques passent 12 images/s et la couleur 255 = pas d'effacement |
| image de scène | *`Scene_Render_D0660`*(scène, recopie) | dessine chaque calque, recopie la surface de dessin, fait avancer les calques, note la touche de sortie dans la scène |
| calque animé | `AnimLayer_Construct_66FB9`(ressource, x, y) | une entrée de PAK = une suite d'images, une image par image de scène |
| fin d'animation | `AnimLayer_IsFinished_6703E` | vrai quand le rang de l'image atteint le nombre d'images, donc après que la dernière a été dessinée |
| ajout, retrait | `LayerGroup_Add_6656E`, *`LayerGroup_Remove_665AB`* | le retrait détruit le calque |
| calque fixe | `Layer_Construct_66985`, `ImageLayer_Construct_66A16` | une image d'une ressource |

Toutes les séquences 1, 3, 4, 5 et 6 suivent le même schéma : **les entrées du PAK sont jouées l'une après l'autre** ;
quand l'animation en cours est finie, elle est retirée et la suivante est ajoutée ; après la dernière, la séquence
s'arrête. Chaque image de scène dessine l'image courante puis passe à la suivante ; toutes les images d'une entrée sont
montées, une par image de scène.

**Les images sont des retouches.** La scène est créée sans effacement (couleur 255) : chaque image s'ajoute sur la
précédente. Dans les données, l'image 0 de la première entrée est l'image complète, les suivantes ne couvrent que ce qui
change (par exemple `DEPART.PAK` entrée 0 : 43 200 points, puis 17 229 et 17 249). Un portage doit garder l'écran
d'une image à l'autre.

Le nombre d'images d'une forme est lu par *`Shape_ImageCount_6AB8C`* : premier décalage ÷ 4 − 1, soit le nombre d'images. Dans OPTEST, la fonction de même rôle
s'appelle `Struct_GetElementCountMinusOne_33352` ; ici, la valeur rendue est bien le nombre d'images, pas le dernier
rang.

### 2.2 La touche de sortie

*`Input_SkipRequested_C6D91`* rend vrai pour Échap, Espace ou un clic. **Échap pose en plus `byte_7D13E`**, qui fait
sauter toutes les étapes suivantes : `Gameflow_Travel_D3E8B` ne lance la carte puis l'arrivée que si `byte_7D13E` vaut
0, et les deux séquences du pont ne font rien s'il est posé. Espace ou un clic n'arrêtent que la séquence en cours.

### 2.3 Les fondus de palette

Mêmes fonctions que dans OPTEST (`MIDGAME_SYSTEM.md` § 7), dans ovr392 et ovr393 :

| Fonction | Rôle |
|---|---|
| *`Palette_StepTowardTarget_DFBEF`*(destination, cible, octets, clé) | une étape de fondu : chaque composante avance de 1 vers la cible, de sorte que toutes arrivent ensemble ; le nombre d'étapes est le plus grand écart (au plus 63). Rend 0 quand c'est fini. La **clé** identifie le fondu en cours (pile de 5 fondus) : un appel avec une autre clé commence un nouveau fondu |
| *`Palette_FadeStep_DF98D`*(palette, cible, clé) | la même chose sur une palette |
| *`Palette_FadeToColor_DFA0A`*(palette, couleur, pas, premier, nombre) | fondu complet, bloquant, vers une couleur unie (clé 99) |
| *`Palette_FadeFromColor_DFAD1`*(palette, couleur, pas, premier, nombre) | fondu complet, bloquant, d'une couleur unie vers la palette |
| *`Palette_ReadFromDAC_DF73D`* | lit la palette affichée |

### 2.4 Les voix

*`Voice_PlayResource_5EF3D`*(ressource, 2, 0) joue un son numérique déjà chargé, *`Voice_IsPlaying_5EFBF`* dit s'il
joue encore, *`Voice_Stop_5EFE1`* l'arrête. *`StartSpeech_Play_D5289`*(banque, rang) joue le rang d'une banque de
`STRTSPCH`. Tous ne font rien quand la parole est coupée (`byte_7CB1B` = 0).

## 3. `TRAVEL` : départ, carte, arrivée

`Gameflow_Travel_D3E8B` : demande le morceau 8, remet `byte_7D13E` à 0, puis :
```
Travel_PlayDeparture
si pas Échap : Travel_PlayRouteMap(argument de TRAVEL)
si pas Échap : Travel_PlayArrival
```

### 3.1 Départ (*`Travel_PlayDeparture_D1EB9`*)

1. Palette affichée : 256 couleurs noires. Cible : `MIDGAME.PAL` entrée 2.
2. Toutes les entrées de `DEPART.PAK` deviennent des calques animés en (0, 24) ; la première est ajoutée.
3. Texte écrit une fois, avec la police `CONVFONT`, dans la zone (0, 159) – (319, 199) :
   ```
   Leaving %S:            %S = PLAC[variable 86]
   (deux retours à la ligne)
   %S %d, 19%d            DATE[variable 82], variable 81, variable 83
   ```
   `PLAC` et `DATE` sont des chunks de `STRING.IFF` (textes de 20 octets ; `Strings_Get_CA536`). Exemple attendu :
   « Leaving Pearl Harbor: » puis « December 7, 1941 ». `DATE` : 12 mois, de `January` (0) à `December` (11) ; `PLAC` :
   `Pearl Harbor`, `Marshall Islands`, `Japanese waters`, `the Coral Sea`, `Midway Island`, `the Central Pacific`,
   `the Marianas`, `the Philippines`, `the Solomons` (0 à 8), puis 11 fois `Leaving Enyo System`. Réglages de la police et de la zone
   (valeurs 45, 32 et 2 passées à la police et au cadre) : rôle non établi.
4. Boucle, une image tous les 5 tops (12 images/s) :
   ```
   image de scène
   deux étapes de fondu vers la cible (clé 11) ; si l'une a changé quelque chose : palette envoyée
   animation finie : retirée, la suivante est ajoutée ; après la dernière : fin
   touche de sortie : fin
   ```
5. Fin : le fondu en cours est terminé sans être affiché, puis fondu complet vers la couleur (38, 27, 24).

![Départ : images 0, 13, 26 et 40](images/ps_mid_depart.png)

`DEPART.PAK` : 14 entrées (13 de 3 images, la dernière de 2), soit 41 images de 320 × 135 posées en y = 24 : environ
3,4 secondes à 12 images/s. Le texte, en y = 159 et au-dessous, n'est pas couvert par l'animation.

### 3.2 Carte du trajet (*`Travel_PlayRouteMap_D254D`*)

La carte n est le `FORM MAPS` de `MAPDATA.IFF` dont l'`INFO` vaut n (format au § 3.4). Si elle n'existe pas, la séquence
ne fait rien.

**L'image.** La carte fait 640 × 480 et se compose des 6 premières entrées de `MIDMAP.PAK` (l'entrée 6 est la palette) :

| Entrée | Position sur la carte |
|---|---|
| 0 | (0, 0) |
| 1 | (320, 0) |
| 2 | (0, 200) |
| 3 | (320, 200) |
| 4 | (0, 400) |
| 5 | (320, 400) |

L'écran montre une fenêtre de 320 × 200 dont le coin (vx, vy) est borné à vx de 0 à 320 et vy de 0 à 280.

**Le déroulement.** Les points `LINE` forment le trajet. Pour chaque segment (point i → point i + 1) :
```
point i marqué « atteint »
t = 0
tant que t < longueur du point i :
    fenêtre : vx et vy avancent de 1 pixel vers (point courant − (160, 100)) si l'écart dépasse 1, puis sont bornés
    image : les 6 morceaux, les étiquettes et les segments déjà parcourus, puis le segment i tracé jusqu'à t
    point courant = bout du tracé
    1re image seulement : fondu complet depuis la couleur (38, 27, 24) vers la palette de la carte
    touche de sortie : fin de la séquence
    t = t + vitesse du point i
tant que la fenêtre a bougé à la dernière image : même image, la fenêtre continue vers le point courant
```
Après le dernier segment : dernière image (tout le trajet), affichée 30 tops (une demi-seconde) ou jusqu'à une touche.

![Carte 0 en entier (640 × 480), trajet tracé, sans les textes](images/ps_mid_map0.png)

`t` est une fraction en 1/4096 : le tracé va du point i à point i + t/4096 × (point i + 1 − point i) ; un segment
déjà parcouru est tracé avec t = 4096. **Il n'y a pas d'attente entre deux images** dans cette boucle, ni dans la recopie vers l'écran (fonction pas encore
nommée `sub_69806`, simple copie de rectangle) : la vitesse dépend de la machine (un pas par image dessinée). Dans les
données, `vitesse` va de 8 à 90 : un segment dure de 46 à 512 images. À 30 images/s, cela donne de 1,5 à 17 secondes
par segment. Pour le portage, une cadence fixe est à choisir.

**Le tracé** (*`TravelMap_DrawSegment_D160F`*) : droite de Bresenham, épaisseur 3 (des traits de 3 pixels
perpendiculaires au plus grand axe), couleur = octet `couleur` du point i.

**Une étiquette** (*`TravelMap_DrawLabel_D1840`*), pour un `LABL` ou un point `LINE` :
- si `repère` ≠ 0 : un carré de 2 × 2 à la position, dans la couleur du point ;
- le texte, avec `MAPFONT`, à y + 5 et à x décalé selon `alignement` : 1 → x − (nombre de caractères) ; 2 → x −
  (nombre de caractères × 5 / 2) ; autre → x.

*`TravelMap_DrawAll_D18E3`* dessine toutes les étiquettes `LABL`, puis, pour chaque paire de points `LINE` atteints,
le segment complet, l'étiquette du premier point, et celle du second si son `repère` ≠ 0 ou si `étiquette suivante`
du premier ≠ 0.

### 3.3 Arrivée (*`Travel_PlayArrival_D1A1C`*)

`ARRIVE.PAK` : 14 entrées, 40 images (dont une seule dans la dernière entrée).

1. Palette affichée lue, puis deux fondus complets : vers (15, 33, 45), puis vers (46, 40, 27). Palette de travail :
   256 couleurs (46, 40, 27), envoyée. Cible : `MIDGAME.PAL` entrée 1.
2. Toutes les entrées d'`ARRIVE.PAK` deviennent des calques animés en (0, 24).
3. Même boucle que le départ (5 tops par image, deux étapes de fondu par image, clé 10, palette envoyée après chaque
   étape qui change quelque chose), sans texte.
4. Fin : le fondu en cours est terminé sans être affiché.

![Arrivée : images 0, 13, 26 et 39](images/ps_mid_arrive.png)

### 3.4 Format de `MAPDATA.IFF` (lu par la carte)

```
FORM WRLD
  FORM MAPS          une carte
    INFO             u8 : numéro de la carte
    LABL             une étiquette par chunk (au plus 30)
    LINE             un point du trajet par chunk (au plus 30, au moins 2)
```

`LABL` :

| Champ | Type | Nom proposé |
|---|---|---|
| 1 | u16 | x (pixels de la carte) |
| 2 | u16 | y |
| 3 | texte terminé par 0 | texte |
| 4 | u8 | alignement |
| 5 | u8 | repère |
| 6 | u8 | couleur |

`LINE` :

| Champ | Type | Nom proposé |
|---|---|---|
| 1 | u16 | x |
| 2 | u16 | y |
| 3 | texte terminé par 0 | texte |
| 4 | u8 | alignement |
| 5 | u8 | repère |
| 6 | u8 | étiquette suivante |
| 7 | u16 | longueur (fin de t ; 4096 = le segment entier) |
| 8 | u8 | couleur |
| 9 | u16 | vitesse (pas de t par image) |

Les noms des champs 4 à 9 viennent de leur emploi au dessin (§ 3.2). Dans les données : 25 cartes (`INFO` 0 à 24),
`longueur` vaut 4096 partout, `couleur` vaut 12 pour tous les `LINE` et 0 pour tous les `LABL`, `alignement` vaut 0,
1 ou 2, `repère` 0, 1 ou 2. Exemple, la carte 0 :

| Point | x | y | Texte | Alignement | Repère | Étiquette suivante | Vitesse |
|---|---|---|---|---|---|---|---|
| 0 | 503 | 196 | | 0 | 0 | 1 | 16 |
| 1 | 445 | 413 | deliver reinforcements | 2 | 2 | 0 | 50 |
| 2 | 439 | 350 | refuel | 2 | 2 | 0 | 30 |
| 3 | 401 | 252 | deploy fleet | 2 | 2 | 0 | 50 |
| 4 | 354 | 252 | | 2 | 1 | 0 | 30 |

Erreurs du jeu : plus de 30 `LABL` (49 153), plus
de 30 `LINE` (49 154), moins de 2 `LINE` (49 155).

## 4. Le pont : départ en mission (*`Deck_PlayLaunch_D9A80`*)

Appelée en fin de `LAUNCH_MISSION` avec le rang de l'avion du joueur (`Gameflow_ChooseAircraft_CAAF2`). Fichier de
l'avion :

| Rang | Drapeau | Fichier |
|---|---|---|
| 0 | 2100 | `F4F` |
| 1 | 2200 | `F4F` |
| 2 | 2103 | `HELLCAT` |
| 3 | 2201 | `HELLCAT` |
| 4 | 2104 | `CORSAIR` |
| 5 | 2106 | `TBD` |
| 6 | 2101 | `SBD5` |
| 7 | 2102 | `TBF` |
| 8 | 2105 | `SB2C` |

(Le rang 8 et son drapeau viennent du retour au hangar, § 5.3 ; `Gameflow_ChooseAircraft_CAAF2` n'a pas été relu
jusqu'à ce rang.) `SKYWISE.PAK` ne contient qu'une palette.

Nombre d'images, entrée par entrée :

| Fichier | Entrées | Images |
|---|---|---|
| `BACKGRND.PAK` | 4 | 6, 8, 6, 5 (25) |
| `ELEVATOR.PAK` | 2 | 17, 9 (26) |
| `F4F.PAK` | 3 | 6, 10, 10 (26) |
| `HELLCAT.PAK` | 2 | 7, 19 (26) |
| `CORSAIR.PAK` | 3 | 5, 6, 15 (26) |
| `TBD.PAK` | 3 | 5, 9, 12 (26) |
| `SBD5.PAK` | 2 | 6, 20 (26) |
| `TBF.PAK` | 3 | 6, 8, 12 (26) |
| `SB2C.PAK` | 3 | 5, 7, 14 (26) |

`BACKGRND` finit donc le premier : la montée dure 25 images, environ 2,9 secondes.

**Préparation.**
1. Voix : l'entrée 4 de `STRTSPCH` est elle-même une archive ; ses entrées 0, 1 et 2 sont chargées.
2. Échap déjà posé : rien d'autre.
3. Palette : `SKYWISE.PAK` entrée 0, envoyée telle quelle (pas de fondu).
4. Calques animés en (0, 0) : toutes les entrées de `BACKGRND.PAK` (au plus 10 ; erreur 8 738), de l'avion, et
   d'`ELEVATOR.PAK` (au plus 10 ; erreur 8 739). La première de `BACKGRND` est ajoutée à la scène ; l'avion et
   l'ascenseur sont dessinés à part.
5. Voix 0 jouée.
6. 14 calques fixes en (0, 0), pris dans `OPTSHPS.PAK` (*`Deck_BuildParkedLayers_D9630`*) : les autres appareils et
   personnages du pont, selon les drapeaux et variables de la partie (§ 4.1).

**Boucle**, une image tous les 7 tops (environ 8,6 images/s), avec n = numéro de l'image :
```
image de scène (BACKGRND)
calques du pont 0 à 13 dessinés
si n ≥ 14 : avion dessiné
ascenseur dessiné, puis avancé
si n < 14 : avion dessiné
avion avancé
fin de l'animation de BACKGRND, de l'avion ou de l'ascenseur : la suivante ; après la dernière d'une des trois : fin
touche de sortie : fin
```
L'avion passe donc devant l'ascenseur pendant les 13 premières images, puis derrière (le plateau traverse le plafond
du hangar).

![Montée de l'avion (F4F) : images 0, 5, 10, 15, 20 et 24, calques du pont non dessinés](images/ps_mid_launch.png)

**Calque 13** : un mécanicien (entrée 6 d'`OPTSHPS.PAK`, 12 images). Il est dessiné deux fois par image, avec son
image 0 puis avec l'image k (k = 5 au départ). À chaque image, si un tirage de 0 à 99 dépasse 85, k devient un nombre de
1 à 10 tiré au hasard.

**Fin.** Sans touche : attente de la fin de la voix 0, voix 1, attente de sa fin. Avec une touche : voix arrêtée. La
voix 2 est chargée mais n'est pas jouée par cette fonction.

### 4.1 Les 14 calques du pont

Le rang est celui de l'avion du joueur. « Drapeau 2127 » est demandé pour les calques 0 à 6.

| Calque | Entrée d'`OPTSHPS.PAK` | Condition |
|---|---|---|
| 0 | 19 | drapeau 2121, drapeau 2127, rang ≠ 6 |
| 1 | 40 | drapeau 2125, drapeau 2127, rang ≠ 8 |
| 2 | 39 | drapeau 2123, drapeau 2127, rang ni 2 ni 3 |
| 3 | 20 | drapeau 2120, drapeau 2127, rang ni 0 ni 1 |
| 4 | 41 | drapeau 2126, drapeau 2127, rang ≠ 5 |
| 5 | 18 | drapeau 2122, drapeau 2127, rang ≠ 5 |
| 6 | 42 | drapeau 2124, drapeau 2127, rang ≠ 4 |
| 7 | 24 | variable 111 ≠ 0, drapeau 2110 non posé |
| 8 | 25 | variable 112 ≠ 0, drapeau 2111 non posé |
| 9 | 26 | variable 116 ≠ 0, drapeau 2112 non posé |
| 10 | 29 | variable 115 ≠ 0, drapeau 2115 non posé |
| 11 | 28 | variable 114 ≠ 0, drapeau 2114 non posé |
| 12 | 27 | variable 113 ≠ 0, drapeau 2113 non posé |
| 13 | 6 | toujours |

Contenu des images (rendu ci-dessous) : calques 0 à 6 = avions rangés dans le hangar, 7 à 12 = chariots d'armes,
13 = le mécanicien. Les conditions sur le rang retirent l'avion du même type que celui du joueur, qui est sur
l'ascenseur. Chaque calque est une image unique de 320 × 200 posée en (0, 0).

![Les 14 calques du pont, chacun seul sur le fond assombri (calques 0 à 4 en haut)](images/ps_mid_deck_layers.png)

## 5. Le pont : retour au hangar (*`Deck_PlayReturn_DA5B0`*)

### 5.1 Ce qu'elle fait

Mêmes fichiers que le départ, sans voix ni calques du pont. Échap déjà posé : rien.

1. Palette `SKYWISE.PAK` entrée 0, envoyée.
2. **Enregistrement, hors écran et sans attente** : pour chaque entrée de `BACKGRND.PAK`, jouée jusqu'à sa fin :
   ```
   image de scène
   tant que ni l'avion ni l'ascenseur n'est fini : ascenseur dessiné et avancé, puis avion dessiné et avancé
   image copiée dans le tampon m (320 × 200), m = m + 1
   ```
   26 tampons sont alloués ; le nombre d'images enregistrées n'est pas borné dans le code. Avec les données,
   `BACKGRND.PAK` donne 25 images : tampons 0 à 24.
3. **Lecture à l'envers** : tampons 24, 23, …, 0, un tous les 4 tops (15 images/s), à l'écran, soit 1,7 seconde.

C'est donc l'animation de montée jouée à l'envers : l'avion redescend dans le hangar.

### 5.2 Le dessin

Pas de bascule devant/derrière comme au départ : l'ascenseur est toujours dessiné avant l'avion.

### 5.3 Quand elle est jouée

Par la boucle du déroulement (*`Gameflow_RunPartState_61233`*, seg143, appelée avec l'état `[partie+1254]`) : dans l'état 1 (vol), après le vol, si le résultat rangé en `[partie+1261]` vaut 1
et que la mission `[partie+1263]` n'est pas la mission 1 (`PRLH-M1`, qui part d'un aérodrome à terre). Le rang de
l'avion est choisi par les mêmes drapeaux 2100 à 2106 ; ce que le résultat 1 représente n'a pas été lu.

## 6. Funérailles (`Gameflow_PlayFuneral_E4EBB`)

1. Palette `FUNERAL.PAL` entrée 0, chargée par *`Palette_LoadSetFromFile_D532A`* puis envoyée.
2. Échap déjà posé : rien d'autre.
3. *`Funeral_Play_E4C5A`* : toutes les entrées de `FUNERAL.PAK` (au plus 20, *`Funeral_LoadFrames_E4BD0`*) en calques
   animés en (0, 24), jouées l'une après l'autre, **une image tous les 10 tops** (6 images/s). Données : 6 entrées de
   11, 10, 12, 8, 7 et 7 images, soit 55 images, environ 9 secondes.
4. Voix : `STRTSPCH` banque 3 rang 5 au début ; à la première image où elle ne joue plus, banque 3 rang 6.
5. Fin : dernière animation finie ou touche de sortie ; la voix est arrêtée si elle joue encore.

![Funérailles : images 0, 18, 36 et 53](images/ps_mid_funeral.png)

## 7. `PLAY_SHOT`

`Gameflow_PlayShot_C7A2C` (826 lignes) n'a été lu que pour ses fichiers et chunks (2026-11-05). libRealSpace le joue
avec `SCShot`, commun aux deux jeux (`PSGameFlow::initInstructions` reprend `SCGameFlow::opShot`). S'il y a des écarts à
l'écran, c'est la prochaine fonction à lire.

## 8. Noms attribués (2026-11-28)

| Fonction | Nom | Rôle |
|---|---|---|
| `sub_D1EB9` | `Travel_PlayDeparture_D1EB9` | séquence de départ (§ 3.1) |
| `sub_D254D` | `Travel_PlayRouteMap_D254D` | carte du trajet (§ 3.2) |
| `sub_D1A1C` | `Travel_PlayArrival_D1A1C` | séquence d'arrivée (§ 3.3) |
| `sub_D160F` | `TravelMap_DrawSegment_D160F` | trace un segment jusqu'à t, rend le bout |
| `sub_D1840` | `TravelMap_DrawLabel_D1840` | repère et texte d'un point |
| `sub_D18E3` | `TravelMap_DrawAll_D18E3` | étiquettes et segments parcourus |
| `sub_D1570` | `TravelMap_ClampToView_D1570` | borne un point à la fenêtre |
| `sub_D9A80` | `Deck_PlayLaunch_D9A80` | avion monté sur le pont (§ 4) |
| `sub_D9630` | `Deck_BuildParkedLayers_D9630` | 14 calques du pont (§ 4.1) |
| `sub_DA5B0` | `Deck_PlayReturn_DA5B0` | avion redescendu au hangar (§ 5) |
| `sub_E4BD0` | `Funeral_LoadFrames_E4BD0` | charge les entrées de `FUNERAL.PAK` |
| `sub_E4C5A` | `Funeral_Play_E4C5A` | joue les funérailles (§ 6) |
| `sub_61233` | `Gameflow_RunPartState_61233` | un pas de la boucle du déroulement selon `[partie+1254]` (lu en partie) |
| `sub_60273` | `Scene_Create_60273` | crée une scène |
| `sub_D0660` | `Scene_Render_D0660` | une image de scène |
| `sub_665AB` | `LayerGroup_Remove_665AB` | retire et détruit un calque |
| `sub_C6D91` | `Input_SkipRequested_C6D91` | Échap, Espace ou clic |
| `sub_C54EE` | `PathTable_GetEntry_C54EE` | texte n de la table des dossiers et extensions |
| `sub_D532A` | `Palette_LoadSetFromFile_D532A` | charge n palettes d'un fichier |
| `sub_DF73D` | `Palette_ReadFromDAC_DF73D` | lit la palette affichée |
| `sub_DF98D` | `Palette_FadeStep_DF98D` | une étape de fondu |
| `sub_DFBEF` | `Palette_StepTowardTarget_DFBEF` | étape de fondu sur n octets, pile de 5 fondus |
| `sub_DFA0A` | `Palette_FadeToColor_DFA0A` | fondu vers une couleur |
| `sub_DFAD1` | `Palette_FadeFromColor_DFAD1` | fondu depuis une couleur |
| `sub_5EF3D` | `Voice_PlayResource_5EF3D` | joue un son chargé |
| `sub_5EFBF` | `Voice_IsPlaying_5EFBF` | le son joue encore |
| `sub_5EFE1` | `Voice_Stop_5EFE1` | arrête le son |
| `sub_D5289` | `StartSpeech_Play_D5289` | joue un rang d'une banque de `STRTSPCH` |
| `sub_6AB8C` | `Shape_ImageCount_6AB8C` | nombre d'images d'une forme |
| `sub_D6C6E` | `Intro_Play_D6C6E` | l'introduction (§ 11) |
| `sub_D61AC` | `Intro_PlayTitles_D61AC` | scène 0 : les deux titres |
| `sub_D649D` | `Intro_PlayPanorama_D649D` | scène 1 : panorama de Pearl Harbor |
| `sub_D56C6` | `Intro_PlayScene2_D56C6` | scène 2 |
| `sub_D5D0D` | `Intro_PlayScene3_D5D0D` | scène 3 |
| `sub_D5868` | `Intro_PlayScene4_D5868` | scène 4 |
| `sub_D5EAF` | `Intro_PlayScene5_D5EAF` | scène 5 |
| `sub_D68B6` | `Intro_PlayFinale_D68B6` | dernière scène (entrées 7 et 6) |
| `sub_D5BA8` | `Intro_PlayEntry7_D5BA8` | entrée 7 seule ; appelant non trouvé |
| `sub_D5548` | `Intro_PlayAnimations_D5548` | joue une suite d'animations dans la fenêtre du haut, 8 tops par image |
| `sub_D53FA` | `IntroPak_LoadScene_D53FA` | charge les animations d'une entrée-archive |
| `sub_D54F6` | `Intro_PreloadScenes_D54F6` | charge d'avance les 8 scènes s'il y a assez de mémoire |
| `sub_D50D3` | `Intro_LoadSpeech_D50D3` | charge les 19 voix |
| `sub_D52F4` | `Intro_PlaySpeech_D52F4` | joue une des 19 voix |
| `sub_D4FA0` | `Intro_LoadSubtitles_D4FA0` | lit les sous-titres de `STRTTEXT.IFF` |
| `sub_60CD9` | `Palette_BuildGrayscale_60CD9` | palette affichée et sa version en gris |

## 9. Vérifications sur les données et rendu de référence

Faites le 2026-11-28 sur `PACIFIC.DAT` :
- noms et dossiers des fichiers (§ 1) ; extension 84 = `.PAL` ;
- `MIDGAME.PAL` : 3 palettes complètes (entrées 0 à 2 ; l'entrée 0 n'est pas employée par ces séquences) ;
  `FUNERAL.PAL` et `SKYWISE.PAK` : une palette ; `MIDMAP.PAK` : 6 images de 320 × 200, puis la palette ;
- nombre d'images de chaque fichier (§ 3, § 4, § 6) ;
- `MAPDATA.IFF` (§ 3.4) et `STRING.IFF` (§ 3.1) ;
- `STRTSPCH.PAK` : 5 banques de 11, 4, 5, 8 et 3 sons ; la banque 3 a bien des rangs 5 et 6, la banque 4 des rangs 0 à 2.
  Les sons sont des entrées compressées de type 5, que `PakArchive` de libRealSpace sait déjà lire ; leur contenu n'a
  pas été écouté.

`tools/ps_midgame_render.py --donnees <DATA> <séquence> <sortie>` reproduit les séquences 1, 3, 4, 5 et 6 en GIF, à leur
cadence, avec la palette finale (sans les fondus, les textes ni les voix), et la carte n en entier (`map n`). C'est
l'outil qui a produit les images de ce document. Il a confirmé la lecture : retouches successives, toutes les images
montrées, 25 images au pont, montée de l'avion à l'aller et descente au retour.

## 10. libRealSpace aujourd'hui

`PSGameFlow::opTravel`, `PSGameFlow::opPlayEnding` et `PSGameFlow::opLaunchMission` écrivent « pas encore porté » ; le
retour au hangar n'a pas d'équivalent. `SCAnimationPlayer` joue les plans `MIDGAME_SHOT` (fonds, personnages, sprites,
fondus) des cinématiques de Strike Commander ; les séquences 1, 3, 4, 5 et 6 sont des suites d'animations plein écran
avec une palette et des fondus, et entrent dans ce modèle. La carte du trajet (2) est un dessin à part (fenêtre qui
défile, tracé progressif, textes) ; aucune classe actuelle ne fait ce dessin.

## 11. Introduction (*`Intro_Play_D6C6E`*)

### 11.1 Quand elle est jouée

Par la fonction pas encore nommée `sub_C9750` (ovr362, 1 052 lignes, qui porte les textes du menu principal : à lire
avec le menu), avant l'affichage du menu : seulement si Échap n'a pas été posé et une seule fois par lancement du jeu
(`byte_7A178` passe à 1). L'introduction efface le drapeau 2128.

### 11.2 Données

`INTRO.PAK` : 8 entrées, chacune une archive PAK dont chaque entrée est une suite d'images (entrées compressées comme
le reste de `PACIFIC.DAT`). `INTRO.PAL` : 8 palettes complètes, une par entrée.

| Entrée | Suites | Images | Contenu |
|---|---|---|---|
| 0 | 2 | 1 et 1 | deux images plein écran : « Origin presents », puis « Pacific Strike » |
| 1 | 2 | 1 et 1 | deux moitiés de 320 × 128 d'un panorama de Pearl Harbor (640 × 128) |
| 2 | 2 | 26 | pont d'un porte-avions japonais, avions au départ |
| 3 | 11 | 46 | décollage vu depuis le pont |
| 4 | 8 | 36 | avions en formation |
| 5 | 12 | 43 | navires à quai, attaque |
| 6 | 5 | 42 | avions mitraillés sur un terrain |
| 7 | 2 | 36 | un chasseur arrive face à la caméra |

`STRTSPCH.PAK` : *`Intro_LoadSpeech_D50D3`* charge 19 voix : banque 0 rangs 0 à 10 → voix 0 à 10, banque 3 rangs 0 à 7
→ voix 11 à 18. *`Intro_PlaySpeech_D52F4`*(n) arrête la voix en cours et joue la voix n, si la parole est active.

`STRTTEXT.IFF` : `FORM BEGN`, un chunk `TEXT` par sous-titre (au plus 20), lus par *`Intro_LoadSubtitles_D4FA0`* :

| Texte | Contenu |
|---|---|
| 0 | December 7, 1941.  A day that will live in infamy. |
| 1 | On this last Sunday of peace, our sailors and airmen are caught without warning. |
| 2 | Spies have told the Japanese where to find the American ships. |
| 3 | Moored in the harbor, the great ships are defenseless. |
| 4 | Undetected, the Japanese fleet floats into American waters. |
| 5 | At last in position, the Japanese launch their surprise attack! |
| 6 | Wave after Wave of enemy bombers take off... |
| 7 | Their target... |
| 8 | PEARL HARBOR! |

(Dans le fichier, les textes 1 à 5 portent des retours à la ligne doubles.)

**Sous-titres ou voix, jamais les deux** : les sous-titres ne sont chargés et écrits que si la parole est coupée ou
sans pilote (`byte_7D180` = 0). Ils sont écrits avec `CONVFONT` dans la zone (0, 152) – (319, 199), effacée avant
chaque texte ; les images sont dessinées dans la fenêtre (0, 0) – (319, 151).

### 11.3 Le déroulement

```
police CONVFONT ; si pas de parole : cadre des sous-titres, STRTTEXT.IFF
voix chargées
préchargement des 8 scènes si la mémoire libre dépasse 3 500 000 octets (deux touches pendant le chargement l'arrêtent)
8 palettes d'INTRO.PAL
étape 0 : morceau 0, scène 0
étape 1 : scène 1
étape 2 : scène 2
étape 3 : scène 3
étape 4 : scène 4
étape 5 : scène 5
étape 6 : conversation 182
étape 7 : rien
étape 8 : dernière scène
étape 9 : conversation 183
après chaque étape, si les scènes ont été préchargées : 50 tops de pause (pas après les étapes 7 et 8)
une touche de sortie dans une scène : fin de l'introduction ; voix arrêtée
```
Les conversations 182 et 183 sont des conversations de `CONV.PAK` (au bar : « This exercise is so authentic... »,
« This means war! »…), jouées par `Gameflow_PlayConversation_C781E`.

### 11.4 Les scènes

**Scène 0, les titres (*`Intro_PlayTitles_D61AC`*).** Écran noir. Image 0 dessinée, fondu du noir vers la palette 0
(clé 3), puis vers le noir (clé 4). Image 1, fondu vers la palette 0 (clé 5), voix 0, fondu complet vers le noir.
Attente de la fin de la voix. Chaque étape de ces fondus envoie la palette en 4 morceaux, chacun après une attente du
balayage vertical : la durée dépend de l'écran (environ 4 / 70 s par étape à 70 Hz, au plus 63 étapes).

**Scène 1, le panorama (*`Intro_PlayPanorama_D649D`*).** Palette 1 envoyée, puis *`Palette_BuildGrayscale_60CD9`* lit
la palette affichée et en fait une version en gris : gris = (R × 11 + G × 59 + B × 30) / 100. Écran noir. Les deux
moitiés défilent : moitié 0 en (c − 320, 24), moitié 1 en (c, 24), c de 320 à 0, une image tous les 4 tops (321 images,
environ 21 secondes). Pendant le défilement :

| c | Événement |
|---|---|
| 305 | voix 1 |
| 304 et moins | fondu du noir vers le gris, une étape par image, jusqu'à sa fin |
| 270 | sous-titre 0 |
| 240 | voix 4 |
| 210 | sous-titre 1 |
| 200 | voix 5 |
| 169 et moins | fondu vers la palette en couleur, une étape par image |
| 150 | sous-titre 2 |
| 135 | voix 9 |
| 70 | sous-titre 3 |
| 60 | voix 10 |

Le panorama apparaît donc en noir et blanc et se colore dans sa seconde moitié.

**Scènes 2 à 5.** Toutes les suites de l'entrée en calques animés en (0, 24), jouées l'une après l'autre, une image
tous les 8 tops (7,5 images/s), palette envoyée d'un coup :

| Scène | Fonction | Entrée et palette | Voix | Sous-titre | Événements |
|---|---|---|---|---|---|
| 2 | *`Intro_PlayScene2_D56C6`* | 2 | 2 | 4 | |
| 3 | *`Intro_PlayScene3_D5D0D`* | 3 | 3 | 5 | |
| 4 | *`Intro_PlayScene4_D5868`* | 4 | 6 | 6 | image 27 : sous-titre 7 ; image 35 : voix 7 |
| 5 | *`Intro_PlayScene5_D5EAF`* | 5 | 8 | 8 | image 31 : voix 18 |

Chaque scène attend la fin de sa voix avant de rendre la main.

**Dernière scène (*`Intro_PlayFinale_D68B6`*).** Suites de l'entrée 7 puis de l'entrée 6, en (0, 24), 8 tops par
image ; palette 7, voix 11 ; image 27 : voix 12 ; image 36 : palette 6 (l'entrée 7 a 36 images : le changement tombe au
début de l'entrée 6) ; image 58 : voix 13.

![Introduction : titres, panorama en gris puis en couleur, scènes 2 à 5, dernière scène](images/ps_intro.png)

Rendu complet : `tools/ps_midgame_render.py --donnees <DATA> intro <sortie.gif>` (sans conversations, sous-titres ni
voix ; fondus rejoués ; environ 62 secondes).

### 11.5 Écarts possibles avec libRealSpace

Aucune classe de libRealSpace ne joue cette introduction aujourd'hui (rien ne lit `INTRO.PAK` ni `STRTTEXT.IFF`). Les
scènes 2 à 5 et la dernière sont des suites d'animations comme celles du § 2 ; les titres et le panorama demandent des
fondus de palette et un défilement.


## 12. Fin du jeu (`Gameflow_PlayEndText_E3517`)

### 12.1 Quand elle est jouée

`PLAY_ENDING` avec un argument n de 1 à 5 (`Gameflow_PlayEndingOrFuneral_C798D`). Les données de `GAMEFLOW.IFF`
emploient 1, 2, 4 et 5 (§ 3 du README) : la fin 3 n'est appelée par aucun script lu, et son fichier de textes
`ENDTEXT3.IFF` ne contient que des noms de travail (« Bomb Scene 1 », « GraveYard scene »…).

### 12.2 Données

- `MIDGAMES\ENDGAME.PAK` : 10 entrées, chacune une archive de suites d'images (comme `INTRO.PAK`) ;
  `MIDGAMES\ENDGAME.PAL` : 10 palettes, une par entrée.
- `GAMEFLOW\ENDTEXTn.IFF` : `FORM BEGN`, un chunk `TEXT` par sous-titre, lus par la fonction pas encore nommée
  `sub_E16DE` (proposée *`Ending_LoadSubtitles_E16DE`*, même lecture que `Intro_LoadSubtitles_D4FA0`).
- Les sous-titres sont toujours écrits ici (pas seulement sans parole comme dans l'introduction), avec `CONVFONT`,
  dans la zone (0, 157) – (319, 199), par la fonction pas encore nommée `sub_E16A0` (proposée
  *`Ending_ShowSubtitle_E16A0`* : efface la zone, écrit le texte n).

| Entrée | Suites | Contenu |
|---|---|---|
| 0 | 3 | cérémonie devant le drapeau japonais, officiers |
| 1 | 3 | signature de la reddition sur le pont d'un navire |
| 2 | 4 | carte de l'invasion, explosions |
| 3 | 4 | deux fonds de nuages et un B-29 qui traverse |
| 4 | 7 | Hiroshima : flash sur les collines |
| 5 | 5 | entrepôt de caisses (trois plans qui glissent, puis animations) |
| 6 | 2 | le mont Fuji et des navires (fond fixe et trois images de navires) |
| 7 | 6 | drapeau japonais qui flotte |
| 8 | 2 | ciel et croix, puis cimetière militaire |
| 9 | 5 | caisse « RESTRICTED » / « TOP SECRET » |

### 12.3 Les 5 fins

```
fin 1 : morceau 11 ; Ending_PlaySkyPan(depuis le noir) ; Ending_PlayEntry1 ; Ending_PlayWeaponSealed
fin 2 : morceau 15 ; Ending_PlayBomber ; arrêt de la musique ; Ending_PlayEntry4 ; morceau 12 ;
        Ending_PlaySkyPan(depuis le blanc) ; Ending_PlayEntry1
fin 3 : morceau 10 ; Ending_PlayEntry4 ; morceau 12 ; Ending_PlaySkyPan(depuis le blanc) ; Ending_PlayEntry1
fin 4 : morceau 12 ; Ending_PlaySkyPan(depuis le noir) ; Ending_PlayEntry2 ; Ending_PlayEntry1 ; morceau 16 ;
        Ending_PlayEntry8Rise
fin 5 : morceau 14 ; Ending_PlayPearlHarborPan ; morceau 13 ; Ending_PlayEntry7 ; Ending_PlayEntry0
puis, pour toutes : attente de la fin de la musique ou d'une touche, arrêt de la musique, 100 tops
```

### 12.4 Les scènes

Les noms sont proposés (fonctions pas encore nommées, § 12.5). « Animations » = suites de l'entrée jouées l'une
après l'autre en (0, 24), 8 tops par image (`Intro_PlayAnimations_D5548`).

| Scène | Entrée et palette | Déroulement | Sous-titres |
|---|---|---|---|
| `Ending_PlaySkyPan_E2AE4` | 6 | 100 images de 9 tops ; fond en (0, 24) ; images 2, 1, 0 de la suite 1 en (320 − f, 110), (325 − 2f, 105), (320 − 3f, 125) ; fondu depuis le noir ou le blanc, 3 étapes par image ; fondu vers le noir à la fin | 0 à l'image 10, 1 à l'image 55 |
| `Ending_PlayEntry1_E1DC9` | 1 | 1re image en (0, 24), fondu depuis le noir, 160 tops, puis animations | 2 |
| `Ending_PlaySealedAway_E2229` | 9 puis 5 | entrée 9 : 1re image, fondu, 120 tops, animations, 90 tops, fondu vers le noir ; entrée 5 dans la fenêtre (0, 24) – (319, 145) : suites 2, 1, 0 en (0, k − 40), (0, 2k + 17), (0, 2k + 24), k de 0 à 63, 9 tops ; puis animations des suites 2 à 4 | 3, puis 4 |
| `Ending_PlayBomber_E2825` | 3 | 10 tops par image ; fonds en (v − 299, 24) et (v + 20, 24), v + 3 par image ; suites 2 et 3 en (120 − w, 84), w + 2 par image ; fin avec la dernière suite | 5 |
| `Ending_PlayEntry4_E1FFD` | 4 | 1re image, fondu depuis le noir, 100 tops, écran effacé, voix `STRTSPCH` banque 3 rang 8, animations | 12 |
| `Ending_PlayEntry2_E1C1D` | 2 | animations, fondu vers le noir | |
| `Ending_PlayEntry8Rise_E3243` | 8 | fenêtre (0, 24) – (319, 144) ; 80 images de 9 tops : fond en (0, 24 − k), et à partir de k = 29 l'image 1 en (60, 200 − 2k) ; puis 180 tops | 10 |
| `Ending_PlayPearlHarborPan_E2F72` | `INTRO.PAK` entrée 1, `INTRO.PAL` 1 | le panorama de l'introduction, c de 320 à 0, 6 tops ; fondu depuis le noir à partir de c = 304 | 7 à c = 300, 8 à c = 200, 9 à c = 100 |
| `Ending_PlayEntry7_E2DBF` | 7 | animations, fondu vers le noir | 6 |
| `Ending_PlayEntry0_E1998` | 0 | animations à 9 tops par image ; après l'image 24, 30 tops | 11 |

`STRTSPCH.PAK` banque 3 n'a que les rangs 0 à 7 : le rang 8 demandé par `Ending_PlayEntry4_E1FFD` n'existe pas
dans les données. `ENDTEXT3.IFF` n'a pas de texte 12.

![Fin 1](images/ps_ending1.png)
![Fin 2](images/ps_ending2.png)
![Fin 3](images/ps_ending3.png)
![Fin 4](images/ps_ending4.png)
![Fin 5](images/ps_ending5.png)

### 12.5 Noms proposés (non appliqués)

| Fonction | Nom proposé |
|---|---|
| `sub_E16DE` | `Ending_LoadSubtitles_E16DE` |
| `sub_E16A0` | `Ending_ShowSubtitle_E16A0` |
| `sub_E1833` | `EndgamePak_LoadScene_E1833` |
| `sub_E2AE4` | `Ending_PlaySkyPan_E2AE4` |
| `sub_E1DC9` | `Ending_PlayEntry1_E1DC9` |
| `sub_E2229` | `Ending_PlaySealedAway_E2229` |
| `sub_E2825` | `Ending_PlayBomber_E2825` |
| `sub_E1FFD` | `Ending_PlayEntry4_E1FFD` |
| `sub_E1C1D` | `Ending_PlayEntry2_E1C1D` |
| `sub_E3243` | `Ending_PlayEntry8Rise_E3243` |
| `sub_E2F72` | `Ending_PlayPearlHarborPan_E2F72` |
| `sub_E2DBF` | `Ending_PlayEntry7_E2DBF` |
| `sub_E1998` | `Ending_PlayEntry0_E1998` |

## 13. L'introduction et la fin dans le format des cinématiques de libRealSpace

### 13.1 Les fichiers

`tools/ps_midgame_iff.py --donnees <DATA> --voix analysis/pacific/midgames_iff/voix_strtspch.json <dossier>` écrit,
dans le format lu par `SCAnimationArchive` et joué par `SCAnimationPlayer` (même format que `resources/MID_1.IFF`),
les fichiers rangés dans `analysis/pacific/midgames_iff/` :

| Fichier | Plans | Durée | Contenu | Ensuite |
|---|---|---|---|---|
| `PS_INTRO_1.IFF` | 14 | 53,8 s | titres, panorama, scènes 2 à 5, pauses de 50 tops | conversation 182 |
| `PS_INTRO_2.IFF` | 2 | 10,4 s | dernière scène | conversation 183 |
| `PS_ENDING_1.IFF` | 8 | 55,7 s | fin 1 | |
| `PS_ENDING_2.IFF` | 6 | 39,3 s | fin 2 | |
| `PS_ENDING_3.IFF` | 5 | 33,5 s | fin 3 | |
| `PS_ENDING_4.IFF` | 6 | 46,1 s | fin 4 | |
| `PS_ENDING_5.IFF` | 5 | 47,1 s | fin 5 | |

Les conversations 182 et 183 se jouent avec le lecteur de conversations, entre les deux fichiers et après le second.
`plans.json` donne chaque plan : images, cadence, palettes, musique, fondu, voix et leur image de départ.
`voix_strtspch.json` : durée de chaque voix de `STRTSPCH.PAK` (banque/rang), mesurée après décompression par
`SpeechDecompressor` de libRealSpace.

### 13.2 Règles de conversion

- **Images qui s'ajoutent.** Dans le jeu, les scènes n'effacent pas l'écran : chaque image d'une suite se dessine
  sur les précédentes. Dans le fichier, l'écran est effacé à chaque image (`full_screen` = 0) et chaque image déjà
  dessinée reste un calque (`BKGD`) jusqu'à la fin du plan, dans l'ordre du jeu.
- **Cadence.** Celle du jeu quand 60 en est un multiple (4 tops → 15 images/s, 6 → 10, 10 → 6) ; sinon (8 et 9
  tops) 60 images/s et chaque image répétée 8 ou 9 fois.
- **Fondus depuis le noir** : champ `fade_in` de `SHTP` (4 pour les titres, 5 pour le panorama de
  l'introduction, 3 pour le ciel et le panorama de la fin 5, 1 pour les « 1re image en fondu »).
- **Attente de la voix** (scènes de l'introduction) : « attendre les sons » = 1.
- **Palettes** : `PALS` avec l'entrée de `INTRO.PAL` ou `ENDGAME.PAL` ; un plan d'attente garde celle du plan
  précédent.
- **Musique** : numéro de morceau du jeu dans `SHTP` (0 pour l'introduction, 10 à 16 pour les fins ; 254 = arrêt).

### 13.3 Ce que libRealSpace doit savoir lire

1. **Archive dans une archive.** `INTRO.PAK`, `ENDGAME.PAK` et les banques de voix de `STRTSPCH.PAK` sont des
   archives dont chaque entrée est une archive. Le fichier écrit le nom `..\..\DATA\MIDGAMES\INTRO.PAK#3` :
   « entrée 3 d'INTRO.PAK, lue comme une archive » ; le numéro d'entrée du calque (ou du son) est alors la suite
   dans cette archive. À lire dans `SCAnimationArchive::FindOrLoadPakArchive`.
2. **Sous-titres.** Les `TEXE` ont la clé `STRTTEXT` ou `ENDTEXTn` et le numéro du chunk `TEXT` dans
   `GAMEFLOW\STRTTEXT.IFF` ou `GAMEFLOW\ENDTEXTn.IFF` (`FORM BEGN`). Police 1 (`CONVFONT`), couleur 45 (valeur passée
   à la police par le jeu ; rôle non établi), y = 160 (supposé). Comme les fichiers de Strike Commander avec
   `--sous-titres`, la voix et le texte sont tous deux présents, alors que l'introduction du jeu n'affiche les
   sous-titres que sans parole.
3. **Polices, palettes et sons de Pacific Strike** chargés par `SCAnimationPlayer` à la place de ceux de Strike
   Commander (`MIDGAMES.IFF`, `CONVFONT`).

### 13.4 Limites (non exprimées dans le format)

- fondus vers le noir, fondu depuis le blanc (ciel des fins 2 et 3) et depuis le sable ou d'autres couleurs ;
- le panorama de l'introduction passe du gris à la couleur : le fichier le montre en couleur, avec un fondu depuis le
  noir ;
- la pause de 50 tops entre les étapes de l'introduction dépend du préchargement : elle est écrite ;
- la voix banque 3 rang 8 de la fin 2 et de la fin 3 n'existe pas dans les données ; elle est écrite telle que le
  jeu la demande ;
- la fin de chaque fin (attente de la fin de la musique, puis 100 tops) n'est pas écrite.

Rendu de contrôle : `--rendu` écrit un GIF par fichier, dessiné seulement à partir des plans (palette finale de
chaque plan, sans fondus) ; les images de la fin du jeu ci-dessus en viennent.
