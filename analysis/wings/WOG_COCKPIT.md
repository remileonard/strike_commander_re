# Wings of Glory : le cockpit (EGLORY.EXE)

Source : `source/eglory.asm`, lu le 2026-12-05. Les adresses mémoire (AEAECh…) et les adresses de fonction restent en
hexadécimal ; les champs et les valeurs sont en décimal. Noms proposés :

| Nom proposé | Rôle |
|---|---|
| `Cockpit_Load_4EF9F` | charge le réticule, puis le fichier `OBJECTS\<cockpit>.IFF` (`FORM CKPT`) |
| `Cockpit_LoadInstruments_51A88` | lit le chunk `INST` : crée un objet par instrument (`ALTI`, `AIRS`, `COMP`, `TACH`, `VASI`, `FUEL`, `BANK`, `PROP`) |
| `Instrument_Load_544A0` | lecture commune d'un instrument : `INFO`, `3SPC`, `SHAP` |
| `Instrument_ResetLayout_51694` | remet la place de l'instrument sur son rectangle `INFO` |
| `Instruments_UpdateHalf_51768` | met à jour la moitié des instruments à chaque image (parité du compteur d'images) |
| `Instruments_DrawPanel_517E4` | dessine les instruments sur le tableau 2D (la moitié à chaque image, ou tous) |
| `Instruments_DrawToImages_518E4` | dessine chaque instrument dans son image propre (vue 4, cockpit 3D) |
| `Cockpit_Render_503D4` | dessin du cockpit 2D d'une image : tableau, instruments, réticule |
| `Cockpit_DrawPanel_50034` | pose l'image de la vue, les flammes des armes, l'animation `LDR1` / `LDR2` |
| `Cockpit_SetView_4E860` | passe à la vue n du cockpit (enregistrement n de `INFO`, § 2.1) |
| `Cockpit_Update_50728` | mise à jour d'une image (méthode 16 du cockpit) : tête, caméra, modèle 3D, instruments |
| `CockpitView_Load_4D564` | crée la vue cockpit (chunk `CKPT` de la liste des vues, type de vue 4) et le cockpit de l'avion du joueur |

## 1. Fichiers

Un fichier par avion du joueur (`WOGMission::cockpitName`) :

| Avion | Fichier |
|---|---|
| PUP | `OBJECTS\PUPCKPT.IFF` |
| CAMEL | `OBJECTS\CAMLCKPT.IFF` |
| SE5A | `OBJECTS\SE5ACKPT.IFF` |
| SPADXIII | `OBJECTS\SPADCKPT.IFF` |
| FOKKDR1 | `OBJECTS\DR1CKPT.IFF` |

Et le réticule : `objects\cockpits\croshair.shp` (chargé en tête de `Cockpit_Load_4EF9F`).

## 2. Chunks du `FORM CKPT` (ordre de lecture de `Cockpit_Load_4EF9F`)

| Chunk | Lecture constatée | Rangé à (octet du cockpit) |
|---|---|---|
| `INFO` | octet : nombre de vues n ; octet : rôle non établi ; puis n enregistrements de 29 octets (§ 2.1) | 340 ; 364 ; tableau à 356 |
| `ARTP` | PAK, une image par entrée, autant d'entrées que le nombre de `INFO` | tableau d'images à 348 |
| `VTMP` | bloc lu tel quel | 352 ; rôle non établi |
| `GUNF` | images de la flamme des mitrailleuses | 624 |
| `LGNF` | images de la flamme de la Lewis | 648 |
| `LDR1` | 9 images d'une animation (voir § 4) | 652 |
| `LDR2` | 9 images d'une animation (voir § 4) | 656 |
| `REAL` / `INFO` | 3 valeurs de 32 bits (octets 420, 424, 428) : position du modèle 3D par rapport à l'avion (§ 3.6) ; puis 4 de 16 bits (432, 436, 440, 444) ; la 3e valeur de 16 bits est écrasée : l'octet 440 reçoit l'opposé de la 4e (`neg eax` à 4F67Eh) ; puis 448 = −45 et 452 = 45 (4F674h, 4F664h). Rôle des valeurs de 16 bits non établi | 420 à 452 |
| `REAL` / `OBJS` | nom du modèle 3D du cockpit (`camlpitg` pour le Camel), créé comme un objet | 680 |
| `INST` | les instruments (§ 3) | liste à 124 |
| `FADE` | 9 valeurs de 32 bits et 6 octets ; deux pentes calculées (§ 6) | 532 à 584 |

Contenu de `CAMLCKPT.IFF` : `INFO`, `ARTP`, `VTMP`, `REAL` (`INFO`, `OBJS`), `GUNF`, `INST` (`ALTI`, `AIRS`, `TACH`, `COMP`,
`BANK`), `FADE`. Pas de `LGNF`, `LDR1`, `LDR2` sur le Camel.

### 2.1 Les vues du cockpit (`INFO`, `Cockpit_SetView_4E860`)

Un enregistrement de 29 octets par vue ; `Cockpit_SetView_4E860` lit l'enregistrement n (`shl ebx, 3 / sub / lea [eax + ebx*4]`
= 29 × n) :

| Octet | Type | Usage constaté |
|---|---|---|
| 0 | u8 | rôle non établi (255 pour la vue 0 ; 63, 62, 61, 38 pour les autres) |
| 1 | i16 | passé avec le suivant à `sub_19FC4` sur la caméra du cockpit (octet 116), converti par `shl 8` ; rôle non établi |
| 3 | i32 | passé à `sub_19FC4` ; rôle non établi |
| 7 | i16 | rangé à l'octet 8 de la caméra |
| 9 | i16 | rangé à l'octet 10 de la caméra ; sert à un décalage vertical : (h / 2 − valeur) / (h / 2), h = octet 6 de la caméra |
| 11, 13, 15 | i16 × 3 | angles de la tête en degrés (`shl 8`, puis `sub_18484`) : matrice de la tête (octet 372 du cockpit) |
| 17, 21, 25 | i32 × 3 | position de l'œil, rangée aux octets 408, 412, 416 du cockpit |

`Cockpit_SetView_4E860` choisit aussi l'image de la vue (fonction 4F984h), range n dans les champs 344 et **688 (numéro
de la vue)**, et remet la place des instruments (`Instrument_ResetLayout_51694`, qui n'agit que pour la vue 0).

Valeurs des fichiers (en-tête de 2 octets, puis les enregistrements) :

| Avion | Vue | Octet 0 | Octets 1, 3 | Octets 7, 9 | Angles | Œil |
|---|---|---|---|---|---|---|
| CAMEL | 0 | 255 | 40, 921 | 160, 65 | 0, 0, 0 | 0, 0, 179 |
| CAMEL | 1 | 63 | 40, 921 | 130, 100 | 0, 0, 180 | 0, 2014, 399 |
| CAMEL | 2 | 62 | 40, 921 | 160, 70 | 0, 0, −90 | 0, 2014, 399 |
| CAMEL | 3 | 61 | 40, 921 | 160, 70 | 0, 0, 90 | 0, 2014, 399 |
| SE5A | 0 | 255 | 40, 921 | 160, 74 | 0, 0, 0 | 0, 0, 332 |
| SE5A | 1 | 63 | 40, 921 | 160, 100 | 0, 0, 180 | 0, 0, 399 |
| SE5A | 2 | 62 | 40, 921 | 160, 70 | 0, 0, −90 | 0, 0, 399 |
| SE5A | 3 | 61 | 40, 921 | 160, 70 | 0, 0, 90 | 0, 0, 399 |
| SE5A | 4 | 38 | 40, 921 | 160, 100 | 45, 0, 0 | 0, 0, 399 |

La vue 4 du SE5A est celle où la flamme de la Lewis est dessinée (§ 4, vue 688 égale à 4).

**La vue cockpit.** La liste des vues du jeu (fonction 1B9xxh) crée, pour le chunk `CKPT`, une vue de type 4
(`CockpitView_Load_4D564`, table de méthodes B8DF0h, méthode 24 = `mov al, 4`). Cette vue crée le cockpit de l'avion du
joueur (836 octets, table de méthodes B8EE8h à l'octet 112), dont le fichier est choisi par `sub_29BE0` (tests 760 à
766 : `pupckpt`, `camlckpt`, `se5ackpt`, `dr1ckpt`, `plnxckpt`, `spadckpt` par défaut) ; l'adresse du cockpit est rangée
à AF538h. « La vue vaut 4 » (fonction 18F4Ch) veut donc dire : la vue courante est la vue cockpit. À chaque image, la vue
cockpit appelle `Cockpit_Update_50728` (méthode 16 du cockpit), et le rendu d'une image appelle `Cockpit_Render_503D4`
(méthode 8) après le tracé du monde.

## 3. Instruments

### 3.1 Lecture commune (`Instrument_Load_544A0`)

| Chunk | Contenu |
|---|---|
| `INFO` | 6 valeurs de 16 bits : x1, y1, x2, y2 (rectangle à l'écran 320 × 200), cx, cy (centre de l'aiguille) |
| `3SPC` | 5 valeurs de 32 bits, rangées aux octets 176, 180, 184, 188 et 192 de l'instrument (5455E4h à 54617h) ; le jeu crée alors l'image propre de l'instrument (octet 220), de (x2 − x1 + 1) × (y2 − y1 + 1) pixels (largeur à l'octet 232, hauteur à 236, `sub_962C0`). Sans `3SPC`, le chargeur appelle `sub_94FC4` avec la valeur 7017h (rôle non lu). Lecture des 5 valeurs : pas encore trouvée (§ 3.6) |
| `SHAP` | image de fond de l'instrument |
| `XSHP` | image posée par-dessus l'aiguille (`ALTI`, `AIRS`, `TACH`) ; pour `BANK`, le chunk s'appelle `BALL` (la bille) |

Longueurs de l'aiguille : lx = cx − x1 − 2 et ly = cy − y1 − 2 (`add eax, -2` à 54712h et 54727h). `BANK` remplace
ly par cy − y1 − 1 (`dec eax` à 521D1h).

Exemple, altimètre du Camel : `INFO` = 106, 167, 145, 198, 125, 182 ; `3SPC` = −81, 283, 7, 46, 46.

### 3.2 Aiguille

Les six instruments à aiguille tracent une ligne de couleur 10 du centre (cx, cy) à :

```
x = cx + lx × sin(angle)
y = cy − ly × cos(angle)
```

(15628h appelle le sinus 15DC8h, 155F4h le cosinus 15E0Eh ; coordonnées d'écran, y vers le bas : angle 0 = vers le haut,
angle croissant = sens des aiguilles d'une montre.) Sur le tableau 2D : fond `SHAP` posé en (x1, y1), aiguille, puis
`XSHP` s'il existe.

### 3.3 Angle de chaque instrument (méthode de mise à jour)

| Instrument | Grandeur | Angle de l'aiguille |
|---|---|---|
| `ALTI` | altitude en pieds (× 3,277), en milliers | 360 − (milliers de pieds × 22,5 + 11,25) |
| `AIRS` | vitesse en nœuds (× 1,941), bornée à 160 | V² × 69 / 5120 |
| `VASI` | vitesse verticale en pieds par seconde (× 3,277) | ft/s × 115 / 256 − 90, ramené entre 0 et 360 ; descente : au moins 90 ; montée : 90 si l'angle est entre 90 et 270 |
| `TACH` | valeur rangée à AF530h (§ 3.4) | 180 + min(valeur × 307 / 256, 312) |
| `FUEL` | carburant (champ 244) / champ 240 de la dynamique de l'avion | rapport × 360 |
| `COMP` | angle calculé par la fonction 16940h depuis l'orientation (méthode 64 de l'objet) | −angle, ramené entre 0 et 360 |
| `BANK` | angle calculé par la fonction 18BC4h depuis l'orientation (méthode 128 de l'objet) | borné entre −20 et 20 ; la bille `BALL` est posée en (cx + lx × sin, cy − ly × cos) (cockpit 3D) et en (cx − ly × sin − 1, cy − ly × cos) (tableau 2D) |
| `PROP` | — | image n de `SHAP` tirée au hasard (`rand & 25`, puis divisé par 8 : 0 à 3), dessinée seulement si l'option rangée à BCC6Fh est active |

Facteurs d'unités (posés en C91Ch à C94Ah) : 3,277 (mètres vers pieds), 1852 (mètres par mille marin), 1,941 (m/s vers
nœuds), 1367 (rôle non établi).

### 3.4 Valeur du compte-tours (fonction 789ECh, joueur seulement)

Cible = cran de gaz × 15 × gain rangé à BEE30h, plus 50 si le résultat est positif. La valeur (AF530h, 65 au départ)
va vers la cible à 40 unités par seconde (pas de temps × 40).

### 3.5 Mise à jour et dessin

- Le mot rangé à AEAECh est le compteur d'images : `Instruments_UpdateHalf_51768` met à jour un instrument sur deux,
  selon la parité de ce compteur.
- `Instruments_DrawPanel_517E4` dessine de même un instrument sur deux, ou tous quand l'octet 686 du cockpit est posé
  (après un changement de vue).
- Cockpit 3D : `Instruments_DrawToImages_518E4` est appelée par le rendu d'une image (fonction 18F4Ch) quand la vue
  courante est la vue cockpit (méthode 24 de l'objet vue : 4) et que l'octet 525 du cockpit est posé ; chaque instrument dessine alors fond,
  aiguille et `XSHP` dans son image propre.

### 3.6 L'objet instrument et le cockpit 3D

L'instrument est un objet de 284 octets (`push 0x11c` avant l'allocation, 51AB9h). Champs constatés :

| Octet | Contenu |
|---|---|
| 0 | le cockpit |
| 4 | sous-objet (constructeur `sub_96148`) dont les octets 8 à 20 reçoivent le rectangle `INFO` ; relié par la méthode 4 à l'objet rangé à l'octet 56 du cockpit |
| 60 | sous-objet de même type, rectangle `INFO` aux octets 64 à 76 ; relié par la méthode 4 au cockpit ; fond et aiguille du tableau 2D y sont tracés |
| 116 | octet : instrument à dessiner |
| 136 à 156 | `INFO` : x1, y1, x2, y2, cx, cy |
| 168, 172 | centre de l'aiguille sur le tableau (copie de cx, cy par `Instrument_ResetLayout_51694`), utilisé par la méthode 28 |
| 176 à 192 | `3SPC` |
| 196 | table des méthodes |
| 200 | image `SHAP` |
| 204 | angle de l'aiguille |
| 208, 212 | longueurs de l'aiguille lx, ly |
| 220 | image propre de l'instrument (pixels, puis rectangle, largeur 232, hauteur 236) |
| 280 | image `XSHP` |

Table des méthodes (octet 196) : B91A0h pour l'instrument de base, puis une table par type, posée après celle de
base par le constructeur (altimètre B91F0h, anémomètre B9210h, compas B929Ch…). Méthodes constatées :

| Méthode | Rôle |
|---|---|
| 4 | remet les zones de dessin à la taille de l'écran (`sub_51730`) ; appelée sur tous les instruments par `sub_52420` |
| 8 | ne fait rien ; appelée sur tous les instruments par `sub_52474` |
| 12 | mise à jour de l'angle (§ 3.3) |
| 16 | dessin sur le tableau 2D : fond (`sub_5435C`, avec un drapeau qui dépend de la vue, champ 688), aiguille de couleur 10 (méthode 28), `XSHP` |
| 28 | tracé de l'aiguille sur le tableau depuis le centre des octets 168 et 172, couleur passée en argument |
| 20 | `sub_5482C` : fait dessiner l'instrument dans son image propre (octet 220) par la méthode 24 |
| 24 | dessin dans une image donnée : fond en (0, 0), aiguille, `XSHP` |

**Placement du modèle 3D** (`Cockpit_Update_50728`, quand l'octet 525 est posé) : le modèle reçoit l'orientation de
l'avion (méthode 68 du modèle), puis sa position = position de l'avion + vecteur `REAL` / `INFO` (octets 420, 424, 428)
tourné par l'orientation de l'avion (`sub_16428`, 51140h à 5117Ch). La caméra, elle, est à la position de l'avion + œil
de la vue (octets 408 à 416) tourné de même (51042h à 510ACh) ; son orientation combine la matrice de la tête (octet
372) et celle de l'avion. En cockpit 3D, la matrice de la tête est refaite à chaque image depuis deux angles, octets
460 et 456 du cockpit (`sub_1815C`, puis `sub_17DB8`, 50E54h à 50E8Dh).

**Le cockpit 3D dans `Cockpit_Render_503D4`** : quand l'octet 525 est posé, la fonction ne dessine ni tableau ni
instruments ; elle n'appelle que la méthode 16 du sous-objet de l'octet 140 du cockpit (table B9450h) et `sub_58D44`.

**Ordre du rendu d'une image** (fonction 18F4Ch) : le monde est projeté (`sub_21270`, scène rangée à BCDF8h ; le
modèle `REAL` / `OBJS` du cockpit 3D y a été ajouté à l'entrée dans le cockpit) ; puis, si la vue courante est la vue cockpit (type 4) et que l'octet
525 du cockpit est posé, `Instruments_DrawToImages_518E4` appelle la méthode 20 de chaque instrument ; puis la liste des
primitives de l'image (rangée à BD2ACh) est tracée à l'écran de 320 × 200 (`sub_2273C`, `sub_2265C`). Les images des
instruments sont donc à jour avant le tracé des primitives.

**Ce qui n'est pas trouvé.** Aucune lecture des octets 176 à 192 ni des pixels de l'image propre (octet 220) n'a
été trouvée hors du chargeur et des méthodes ci-dessus (la méthode 24 n'est appelée que par la méthode 20) : recherches faites sur les accès `[registre + 0xb0]` à
`[registre + 0xc0]`, `[registre + 0xdc]`, les `lea` de ces adresses, et les fonctions qui parcourent la liste des
instruments. Le listing ne laisse que 112 lignes d'octets non décodés dans la zone du code, aucune autour du code du
cockpit. Le modèle 3D est créé par la fonction générique de création d'objet (`sub_40D3C`) et ajouté à la scène comme
un objet ordinaire (`sub_21038`). Le lien entre les images des instruments et le modèle 3D reste donc à trouver.

**Constaté dans les fichiers** (pas dans le code) : les valeurs de `3SPC` sont les mêmes sur les cinq cockpits (à
une unité près), alors que les rectangles `INFO` changent d'un avion à l'autre :

| Instrument | `3SPC` (CAMEL, DR1, SE5A) | `3SPC` (PUP, SPAD) |
|---|---|---|
| `ALTI` | −81, 283, 7, 46, 46 | −81, 284, 8, 47, 47 |
| `AIRS` | 61, 283, 5, 42, 42 | 61, 284, 5, 43, 43 |
| `TACH` | 35, 283, −75, 32, 32 | 35, 284, −75, 33, 33 |
| `COMP` | −59, 283, −75, 32, 32 | −59, 284, −75, 33, 33 |
| `BANK` | −23, 283, 0, 63, 63 | −24, 283, 0, 64, 64 |

Le modèle `CAMLPITG.IFF` ne nomme aucun instrument : 11 textures `TXMP` (`PUPCPTL3`, `AWING`, `CAMPWSTR`,
`CAMPWGB`, `CAMPNPT5`, `CAMPNPT3`, `CAMPWGSP`, `CAMPNPT1`, `CAMPNPT6`, `PUPCKP2`, `PUPCPTAL`) et une texture animée
`TXMA` (`CAMPGUN`).

## 4. Tableau 2D (`Cockpit_Render_503D4` et `Cockpit_DrawPanel_50034`)

- Image de la vue : celle du champ 360, choisie dans le tableau `ARTP` par la fonction 4F984h.
- Tableau de face (octet 685 posé) : flamme des mitrailleuses `GUNF`, image n° état (octet 632 : 2, puis 1, puis 3, puis
  0) ; flamme de la Lewis `LGNF` (état dans l'octet 660) ; animation `LDR1` / `LDR2` : image (compteur ÷ 9) de la
  liste n° (compteur ÷ 9), compteur avancé modulo 18 (champ 676).
- Vue 1 (champ 688) : deux images de `ARTP` choisies selon deux angles de la tête (champs 60 et 68 d'un objet de vue) :
  tranches 4, 8 et 12 degrés (images 1 à 7, puis 8 à 14).
- Vues 2 et 3 : une image choisie selon un angle de la tête, tranches 5 et 10 degrés (images 1 à 5).
- Réticule `croshair.shp` : centré sur le point rangé à BD378h et BD37Ah, quand le tableau de face est affiché ou que
  le numéro de vue du cockpit (champ 688) vaut 4.
- Instruments : `Instruments_DrawPanel_517E4` quand le tableau de face est affiché et que l'octet 528 est posé.

**Déclenchement des flammes** (tir du joueur, fonction 42FA0h et 42CACh) :

| Arme | Effet sur le cockpit | Conditions |
|---|---|---|
| mitrailleuse synchronisée (masque 2048) | état de `GUNF` (octet 632) mis à 2 | état à 0, octet 528 posé, tableau de face affiché (octet 685), hors cockpit 3D (octet 525 à 0) |
| `LEWIS` (masque 8192) | état de `LGNF` (octet 660) mis à 2 | état à 0, octet 528 posé, vue (champ 688) égale à 4, hors cockpit 3D |
| `LEWIS` | compteur des images `LDR1` / `LDR2` (champ 676) augmenté de 1 | à chaque tir : animation du chargeur de la Lewis, 18 images |

**Entrée dans le cockpit 3D** (fonction 4BEC0h) : si le tableau de face n'est pas affiché, la vue repasse à 0 (fonction
4EA80h) ; le modèle `REAL` / `OBJS` (champ 680) est ajouté à la scène (fonction 21038h) ; états des flammes à 0 ;
octet 525 posé ; champ 344 et vue (champ 688) à −1.

## 5. Reste à lire

- L'usage des 5 valeurs de `3SPC` et la façon dont les images des instruments rejoignent le tracé du cockpit 3D (§ 3.6).
- La fonction 4F984h (choix de l'image de la vue) ; ce qui appelle `Cockpit_SetView_4E860` (touches).
- Le rôle de `VTMP`, de `REAL` / `INFO` et de `FADE` dans le dessin.

## 6. `FADE`

Lecture (`Cockpit_Load_4EF9F`, à partir de 4F7B5h) : valeurs de 32 bits rangées à 532, (variable), 540, (variable),
(variable), 548, (ignorée), 560, puis octets 566, 567, 568, valeurs de 32 bits 576 et 580, octets 570, 571, 572.
Calculés : 536 = valeur 5 / (valeur 2 − valeur 1) ; 544 = valeur 5 / (valeur 4 − valeur 3) ; 560 vaut 5 s'il est
inférieur ou égal à 0 ; 584 = −(valeur 576) / (valeur 580). Usage : non lu.
