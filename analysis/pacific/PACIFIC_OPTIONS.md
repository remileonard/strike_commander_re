# Pacific Strike : le panneau d'options du vol et les écrans de sortie (PACIFIC.EXE)

Source : `analysis/pacific/annotated_segments/` (ovr259, ovr262, ovr263, ovr357, seg056, seg125), lu le 2026-12-06.
Positions à l'écran en pixels (écran de 320 × 200), décalages dans le bloc d'options en décimal. Les chaînes citées
avec `push seg seg008 / push offset loc_XXXX` sont dans le segment `seg008` du listing, décalé de 54F0h : la chaîne de
`loc_6210` est à l'octet 3360 de `seg008` (6210h − 54F0h).

Noms proposés :

| Nom proposé | Fonction | Rôle |
|---|---|---|
| `Options_FlightOptionsScreen_9EADA` | déjà nommée | panneau d'options du vol (touche ALT+O) |
| `Options_SwitchSetting_A08AE` | `sub_A08AE` | construit un réglage oui / non (un octet du bloc) |
| `Options_ListSetting_A09BD` | `sub_A09BD` | construit un réglage à liste de valeurs (un mot du bloc) |
| `Options_PresetAce_A0806` | `sub_A0806` | bouton Ace : pose plusieurs réglages d'un coup |
| `Options_PresetVeteran_A083E` | `sub_A083E` | bouton Veteran |
| `Options_PresetRookie_A0876` | `sub_A0876` | bouton Rookie |
| `Options_InitBlock_9E638` | `sub_9E638` | valeurs initiales du bloc d'options |
| `Flight_ExitToDosDialog_9AB56` | `sub_9AB56` | dialogue « Exit To DOS? » du vol (touche ALT+X) |
| `Gameflow_ExitToDosDialog_C61B7` | `sub_C61B7` | même dialogue hors vol, sur `gamebrd.shp` |
| `Mission_RunLoop_55100` | `sub_55100` | boucle d'une mission ; code de fin `byte_79B9B` |

## 1. Touches du vol (fonction pas encore nommée `sub_227FE`, seg056)

La table `word_22B57` associe six codes de touche (avec ALT) à leur traitement :

| Code | Touche | Effet |
|---|---|---|
| 24 | ALT+O | panneau d'options : `push 63B4h / call sub_739C4` → `Options_FlightOptionsScreen_9EADA` avec le bloc `dword_7CAE4` |
| 31 | ALT+S | non lu |
| 32 | ALT+D | inverse l'octet `[si+30h]` |
| 36 | ALT+J | non lu (appelle `sub_738BF` pour deux manettes) |
| 45 | ALT+X | `call sub_73879` → `Flight_ExitToDosDialog_9AB56` ; s'il rend vrai : `mov byte ptr [si+2Eh], 1` et `mov byte_77537, 1` (fin du jeu) |
| 50 | ALT+M | non lu |

Après le panneau d'options, si `byte_77718` est posé (bouton Calibrate Joystick), la fonction appelle `sub_738BF`
pour les deux manettes.

## 2. Le panneau d'options (`Options_FlightOptionsScreen_9EADA`, ovr263)

- Fond : `FONTS\OPTIONS.SHP`, une image de 320 × 200 (planchette avec les quatre titres GAMEPLAY OPTIONS, GRAPHICS
  OPTIONS, CONTROL OPTIONS, AUDIO OPTIONS et la ligne GAMEPLAY du bas). Chaîne `aOptions` (`push offset aOptions`,
  après `push offset aFONTS_1`).
- Police : `FONTS\FOPTIONS.SHP` (`push offset aFoptions`).
- Chaque réglage est une ligne de texte : libellé suivi de la valeur, posée en (x, y) (champs `[16h]`, `[18h]` et
  `[1Eh]` du widget à 0). Zone cliquable de la largeur donnée et de 10 pixels de haut.
- Réglage oui / non : octet du bloc ; non nul → « On », nul → « Off » (`Options_SwitchSetting_A08AE`, puis
  `sub_9E999` : `cmp byte ptr [bx], 0` / `push large dword_7771B`). Un clic inverse l'octet (`sub_9EAAF`).
- Réglage à liste : mot du bloc ; un clic passe à la valeur suivante (`sub_9E846` : `inc word ptr [bx]`) ; une valeur
  égale ou supérieure au nombre de choix revient à 0 et est récrite dans le bloc (`sub_9E789` : `cmp ax, [si+5Ch]` /
  `mov word ptr [si+5Ah], 0`).

### 2.1 Les réglages

Colonne de gauche en x = 50, colonne de droite en x = 172 (`add [bp+var_62], 7Ah`).

| Libellé | Position | Largeur | Type | Décalage dans le bloc | Choix |
|---|---|---|---|---|---|
| Unlimited Ammo | (50, 42) | 110 | oui / non | 41 | On, Off |
| Enemy AI: | (50, 52) | 110 | liste | 45 | Ace, Veteran, Rookie |
| Easy Gun Hits | (50, 62) | 110 | oui / non | 42 | On, Off |
| Palette Effects | (50, 72) | 110 | oui / non | 48 | On, Off |
| Midair Collisions | (50, 82) | 110 | oui / non | 38 | On, Off |
| Easy Landings | (50, 92) | 110 | oui / non | 37 | On, Off |
| Flight Model: | (50, 102) | 110 | liste | 35 | Ace, Veteran, Rookie |
| Auto Camera Switch: | (50, 112) | 113 | oui / non | 52 | On, Off |
| Flight Ctrl: | (50, 137) | 110 | liste | 31 | Keyboard, Mouse, Joystick, FS Pro, TM FCS |
| Panning Ctrl: | (50, 147) | 110 | liste | 33 | Keyboard, Mouse, Joystick, FS Pro, TM FCS, Fixed |
| Rudder Pedals | (50, 157) | 110 | oui / non | 40 | On, Off |
| Object Textures | (172, 42) | 110 | oui / non | 22 | On, Off |
| Object Shading | (172, 52) | 110 | oui / non | 21 | On, Off |
| Object Detail | (172, 62) | 110 | liste | 23 | Hi, Medium, Low |
| Show Weapon | (172, 72) | 110 | oui / non | 39 | On, Off |
| Sky Texture | (172, 82) | 110 | oui / non | 26 | On, Off |
| Water Texture | (172, 92) | 110 | oui / non | 27 | On, Off |
| Terrain Distance: | (172, 102) | 110 | liste | 29 | Far, Med, Near |
| Music | (172, 137) | 110 | oui / non | 53 | On, Off |
| Sound Effects | (172, 147) | 110 | oui / non | 54 | On, Off |
| Speech | (172, 157) | 110 | oui / non | 55 | On, Off |
| Engine Sound | (172, 167) | 110 | oui / non | 57 | On, Off |

Les libellés des choix commencent par une espace (« Ace » est la chaîne ` Ace`), collée au libellé du réglage.
Le libellé d'Object Detail se termine par une espace (`Object Detail `).

Après la boucle, Flight Ctrl et Panning Ctrl sont corrigés selon le matériel (`byte_7D3B8`, `sub_524B`) : non lu en
détail.

### 2.2 Les boutons

Boutons texte de 10 pixels de haut (`sub_74A8C`, libellé posé par `sub_74B18`). Chaque bouton pose un mot local au clic.

| Bouton | Position | Largeur | Mot posé | Effet |
|---|---|---|---|---|
| Calibrate Joystick | (48, 165) | 110 | `var_60` | `mov byte_77718, 1`, fin du panneau ; le calibrage est fait par l'appelant (§ 1) |
| Ace | (110, 180) | 50 | `var_60+2` | `Options_PresetAce_A0806` |
| Veteran | (160, 180) | 50 | `var_5C` | `Options_PresetVeteran_A083E` |
| Rookie | (210, 180) | 50 | `var_5C+2` | `Options_PresetRookie_A0876` |
| Save Options | (50, 190) | 70 | `var_58+2` | `sub_7395A` → `sub_9E3B4` (écriture des options, non lue) |
| Exit Options | (200, 190) | 70 | `var_6` | fin du panneau |

Calibrate Joystick est posé à (−2, −2) de la position de la ligne suivante de la colonne (x = 50 − 2, y = 167 − 2).
Le mot `var_58` (sans bouton relevé) appelle `Options_LoadDefaults_9E583` : aucun bouton du panneau ne le pose dans
la partie lue.

### 2.3 Ace, Veteran, Rookie

| Décalage | Réglage | Ace | Veteran | Rookie |
|---|---|---|---|---|
| 35 (mot) | Flight Model | 0 | 1 | 2 |
| 37 | Easy Landings | 0 | 1 | 1 |
| 38 | Midair Collisions | 1 | 1 | 0 |
| 41 | Unlimited Ammo | 0 | 0 | 1 |
| 42 | Easy Gun Hits | 0 | 1 | 1 |
| 43 | sans réglage affiché | 0 | 1 | 1 |
| 44 | sans réglage affiché | 0 | 1 | 1 |
| 45 (mot) | Enemy AI | 0 | 1 | 2 |
| 47 | sans réglage affiché | 0 | 1 | 1 |
| 48 | Palette Effects | 1 | 1 | 0 |
| 49 | sans réglage affiché | 1 | 1 | 0 |

### 2.4 Valeurs initiales du bloc (`Options_InitBlock_9E638`)

Le bloc commence à `dword_7CAE4` (`mov dword_7CAE4, 0`). Valeurs non nulles posées :

| Décalage | Adresse | Valeur | Réglage |
|---|---|---|---|
| 4 | `byte_7CAE8` | 2 | rôle non établi |
| 14 | `byte_7CAF2` | 2 | rôle non établi |
| 21 | `byte_7CAF9` | 1 | Object Shading |
| 22 | `byte_7CAFA` | 1 | Object Textures |
| 25 | `byte_7CAFD` | 1 | rôle non établi |
| 29 (mot) | `word_7CB01` | 4 | Terrain Distance (hors de la liste : revient à Far à l'affichage) |
| 31 (mot) | `word_7CB03` | 2 | Flight Ctrl = Joystick |
| 33 (mot) | `word_7CB05` | 2 | Panning Ctrl = Joystick |
| 35 (mot) | `word_7CB07` | 1 | Flight Model = Veteran |
| 38 | `byte_7CB0A` | 1 | Midair Collisions |
| 48 | `byte_7CB14` | 1 | Palette Effects |
| 49 | `byte_7CB15` | 1 | rôle non établi |
| 50 | `byte_7CB16` | 0 | caméra de l'arme (touche F10) |
| 51 | `byte_7CB17` | 0 | caméra de la victime (touche F9) |
| 52 | `byte_7CB18` | 1 | Auto Camera Switch |

Les autres décalages valent 0. `Options_LoadDefaults_9E583` lit 37 octets de `optdflt.cfg` dans le bloc à partir du
décalage 21 ; ce fichier n'est pas dans `PACIFIC.DAT`.

## 3. « Exit To DOS? » (ALT+X, `Flight_ExitToDosDialog_9AB56`, ovr259)

- Cadre : `FONTS\BLKBRD.SHP` (chaîne de `loc_6210` + `.shp`), une image de 179 × 79, posée en (66, 37)
  (`push large 250042h` avant `call sub_6A514`).
- Police : `FONTS\CSMLGP.SHP` (chaîne de `loc_601E`).
- Texte « Exit To DOS? » (chaîne de `loc_6025`) en (112, 59) (`push large 3B0070h` avant `call sub_74BA9`).
- Bouton « Yes » : (56, 56) du groupe posé en (66, 37), 30 × 11, touche de code 21 (Y) ; pose `var_8`.
- Bouton « No » : (96, 56) du groupe, 30 × 11, touche de code 49 (N) ; pose `var_6`.
- La fonction rend `var_8` : vrai pour Yes, et le vol s'arrête avec la fin du jeu (§ 1).

`Gameflow_ExitToDosDialog_C61B7` (ovr357) est le même dialogue hors vol : cadre `FONTS\GAMEBRD.SHP`, groupe en
(66, 117), texte « Exit to DOS? » en (112, 139), mêmes boutons.

## 4. La fin d'une mission (`Mission_RunLoop_55100`, seg125)

Le code de fin est `byte_79B9B`. La boucle tourne tant que `MAIN_GAME_TICK_54FD2` rend vrai et que le code vaut 0.

| Valeur | Posée par |
|---|---|
| 1 | fonction pas encore nommée `sub_86B4A` (ovr237), appelée par l'atterrissage `sub_8597B` |
| 2 | la boucle, quand `byte_7769E` est posé et que `sub_7321A` rend vrai pour le joueur |
| 3 | la boucle : joueur détruit (`byte_77698`, avec le drapeau 600 posé), ou `byte_7769E` posé sans `sub_7321A` |
| 5 | fonction pas encore nommée `sub_BE97E` (ovr344, écrit le code dans un chunk `EXIT`), quand l'objet testé est `dword_79C02` |
| toute valeur | instruction du script de mission (`mov al, [di+8] / mov byte_79B9B, al`, seg125) |

Valeur 6 : la boucle appelle `sub_752B7` et recommence la mission (`cmp byte_79B9B, 6` / `jmp loc_5510B`).

Dans le vol, la touche Échap (code 1) n'est testée que pour écourter les séquences (atterrissage `sub_8597B`,
séquences d'ovr245 et ovr246).

## 5. Données de `PACIFIC.DAT` non nommées par `PACIFIC.EXE`

`FONTS\RESTART.SHP` (10 001 octets, 11 images) est l'écran EXIT GAME de Strike Commander : bandeau CONFIGURATION
(image 0), fond (image 1), RESTART (2, 3), ABORT (4, 5), CONTINUE (6, 7), plaque verticale EXIT (8, 9) et plaque sans
texte (10). `FONTS\OPTION.SHP` (29 images) est aussi présent. Aucune chaîne `restart` ni `option.shp` dans les données
de `PACIFIC.EXE` (recherche sans casse sur tous les segments du listing).

## 6. Dans libRealSpace

- `PSFlightOptions` (`src/pacific_strike/PSFlightOptions.h/.cpp`, dérivée de `SCFlightOptions`) : panneau du § 2
  (fond, police, 19 réglages, 5 boutons, Ace / Veteran / Rookie du § 2.3). Calibrate Joystick, Flight Ctrl, Panning Ctrl et
  Rudder Pedals sont retirés du panneau et le titre CONTROL OPTIONS est effacé du fond (demande de Rémi : les commandes se
  règlent dans le panneau R4nkine, CTRL+F11) ; Save Options écrit les réglages dans la section `[PacificStrike]` de `config.ini`, relue au démarrage
  (`PSState::saveFlightOptions`, `loadFlightOptions`), à la place d'`options.cfg`.
- Écran de sortie (touche Échap, fin d'une éjection ou d'un crash) : celui de `SCFlightOptions`, avec le
  `RESTART.SHP` des données de Pacific Strike (§ 5) ; RESTART, ABORT et CONTINUE gardent le comportement de
  Strike Commander. Ce choix vient de libRealSpace : le dialogue n'existe pas dans `PACIFIC.EXE` (§ 4).
- `PSState::flight_options` : bloc de 64 octets indexé par les décalages du § 2.1, valeurs du § 2.4
  (`resetFlightOptions`), mots lus et écrits par `flightOption` / `setFlightOption`.
- `PSStrike::createFlightOptions` rend un `PSFlightOptions`.
- `PSStrike::refreshFlightSettings` (au début du vol et à la fermeture du panneau) applique Unlimited Ammo, Easy Landings,
  Show Weapon, Flight Model et Enemy AI ; `PSMission::applyFlightOptions` applique Enemy AI aux profils, et Music, Sound Effects,
  Speech et Engine Sound. Le son du moteur est décrit plus bas.
  `PSMission::applyFlightOptions` applique aussi Easy Gun Hits et Midair Collisions, `PSCockpit::refreshOptions` Palette Effects.
- `PSStrike::refreshGraphicSettings`, appelée par `refreshFlightSettings`, applique les réglages graphiques à `SCRenderer` :

| Réglage | Champ de `SCRenderer` | Valeurs |
|---|---|---|
| Object Textures | `show_textured` | On, Off |
| Object Shading | `object_gouraud` | On = teinte dégradée, Off = une teinte par face |
| Object Detail | `lodLevel` | modèle le plus fin autorisé : Hi = 0, Medium = 1, Low = 2 |
| Terrain Distance | `max_view_distance` | Far = 160 000 m, Med = 100 000 m, Near = 40 000 m |

  Object Detail suit `Appearance::lodFor` des sources C (`Poly_SelectDetailLevel_29AD4`) : le niveau choisi par la distance, sans
  descendre sous la valeur du réglage quand l'objet a ce niveau. Dans `PACIFIC.EXE`, Terrain Distance donne la taille de la grille
  de terrain (valeur du réglage + 11, `sub_367B1`) ; les trois distances ci-dessus sont un choix de libRealSpace.
- `PSMission::hitPoints` applique Flight Model aux dégâts reçus par le camp 1 (sources C : `TypeJetH::shellHit`,
  `TypeShip::shellHit`, `Damage::hit`) :

| Coup reçu | Ace | Veteran | Rookie | Minimum |
|---|---|---|---|---|
| obus sur un avion | × 1 | ÷ 2 | ÷ 2 | aucun |
| obus sur un navire | ÷ 2 | ÷ 4 | ÷ 16 | 1 |
| autre coup (bombe, fusée, torpille, contact) | × 2 | × 1 | ÷ 2 | 1 |

  Le listing de `PACIFIC.EXE` donne × 1, ÷ 2, ÷ 4 pour la dernière ligne (`sub_3A6E6`) ; ce sont les valeurs des sources C qui sont
  portées. Dans les sources C, un navire d'un autre camp reçoit toujours la moitié des points d'un obus (minimum 1) : non porté.
- `resetFlightOptions` pose en plus Water Texture (valeur du niveau de détail haut, `Options::setDetail` des sources C) et les quatre sons à On.
- Son du moteur (`PSPlane::updateEngineSound`), d'après `Voices::engine` (`VOICES.CPP` des sources C de Pacific Strike) :
  un son en boucle par cran de gaz (cran = gaz ÷ 10). Dans le poste de pilotage du joueur, numéro du son dans
  `DSOUNDFX.PAK` = 27 + cran ; vu de l'extérieur, 38 + cran. Au cran 0, aucun son. Le son change en même temps que le cran.
  Il s'arrête quand Engine Sound ou Sound Effects est coupé, quand l'avion est abattu et quand il est désactivé.
  Écart : `Voices::engine` ne joue que le moteur de l'avion suivi par la caméra ; libRealSpace joue celui de chaque avion, placé
  dans l'espace, sauf avec `engine_nearest_only` dans la section `[Sound]` de `config.ini` (seulement le plus proche).
- Water Texture et Sky Texture (`View::bounds` et `drawPlane`, `CAMVIEW.CPP` des sources C ; `Render_SkyAndSeaBackground_2D6FC`),
  posés par `refreshGraphicSettings` dans `PSArea::water_texture` et `PSArea::sky_texture`, dessinés par `R4Renderer` :

| Réglage | On | Off |
|---|---|---|
| Water Texture | image `water1` sur la mer quand la caméra est sous 4 000 m, couleur unie au-dessus | couleur unie |
| Sky Texture | plan de nuages : image 18 d'`ACCPACK.PAK` (256 × 256), à 8 500 m d'altitude, répétée tous les 32 768 m | dôme de ciel de libRealSpace |

  La couleur unie de la mer est la couleur 166 de la palette. Le plan de nuages est dessiné derrière le terrain et suit la caméra,
  l'image restant fixe par rapport à la carte. Comme dans `drawPlane`, il descend avec la distance jusqu'à la ligne d'horizon,
  atteinte à 320 000 m. Il s'efface progressivement entre 80 000 et 240 000 m dans le bas presque blanc du dôme de ciel (choix de
  libRealSpace). Avec Sky Texture = On, les nuages du réglage `clouds_enabled` ne sont pas dessinés.
  Dans les sources C, Sky Texture = Off remplit l'écran de part et d'autre de la ligne d'horizon, avec un dégradé tramé des
  couleurs 240 à 255 le long de cette ligne (`drawHorizon`, `STR5A8B.ASM`) : non porté.
- Non fait : le dialogue « Exit To DOS? » (§ 3), le son du navire suivi par la caméra (son 49 de `DSOUNDFX.PAK`).

## 7. Touches du pilote (sources C : `STR11ED.CPP`, `STR3E12.CPP`, `STR1F27.CPP`, `SYSTEM.CPP`)

Dans `STR11ED.CPP`, les noms `shiftKey`, `ctrlKey` et `altKey` sont décalés : les masques et les codes lus donnent CTRL, ALT et SHIFT
(les mêmes masques portent leur vrai nom dans `SYSTEM.CPP`).

| Touche | Effet dans le jeu | libRealSpace |
|---|---|---|
| G | groupe de canons suivant : 1, 2, 4 ou 6 canons, puis l'autre groupe | `PSStrike::keyWeaponModeToggle` |
| SHIFT+G | tous les canons | `PSStrike::keyWeaponModeToggle` |
| W | bombe, roquette ou torpille suivante, jamais un canon | `PSStrike::keyMfdWeapons` |
| ALT+W | armes visibles ou non sous l'avion | `PSStrike::keyMfdWeapons` |
| CTRL+W | bit 4 des commandes, rôle non établi | sans effet |
| SHIFT+W | bit 5 des commandes, rôle non établi | sans effet |
| T | ennemi suivant, du plus proche au plus loin, à 15 km au plus | `PSStrike::keyTargetNearest` |
| CTRL+T | ennemi précédent | `PSStrike::keyTargetNearest` |
| ALT+T | allié suivant | `PSStrike::keyTargetNearest` |
| SHIFT+T | abandonne la cible | `PSStrike::keyTargetNearest` |
| R | menu radio | `PSStrike::keyMfdRadar` |
| B | freins au sol ; aérofrein en vol si l'avion en a un | `PSStrike::keyToggleBrakes` |
| CTRL+B | saut en parachute, en vol seulement | `PSStrike::keyToggleBrakes` |
| L | train, en vol seulement | `PSStrike::keyLandingGear` |
| F | volets | `PSStrike::keyToggleFlaps` |
| ` | gaz à 0 | `PSStrike::afterInput` |
| N | carte de navigation | `SCStrike::keyShowNavMap` |
| A | pilote automatique | celui de Strike Commander |
| CTRL+M | compensation automatique | non porté |
| SHIFT+TAB | accélération du temps × 1, × 2, × 4 | non porté |
| TAB | temps × 6 tant que la touche est tenue | non porté |
| F2 | poursuite, « Chase Camera » | `PSStrike::keyViewBehind`, `PSPursuitCamera` |
| F6 | vue externe du joueur, puis objet en vol suivant à moins de 15 km, nom affiché 2 s | `PSStrike::keyViewExternal`, `PSExternalCamera` |
| CTRL+F6 | en vue externe, objet au sol suivant à moins de 15 km | `PSStrike::keyViewExternal` |
| F7 | poste du mitrailleur (chunk `TCPT`) : SBD, TBD, TBF, Helldiver ; F1 pour revenir au pilotage | `PSStrike::keyViewTarget`, `PSStrike::steerTurret` |
| F8 | vue cible, « Target View » ; un nouvel appui échange les deux objets | `PSStrike::keyViewWeapons`, `SCPadlockCamera` |
| F9 | caméra de la victime oui / non (option 51) | `PSStrike::keyMfdTargetCamera`, `PSVictimCamera` |
| F10 | caméra de l'arme oui / non (option 50) | `PSStrike::keySpecKey1`, `PSWeaponCamera` |

Tir des canons (`Slot::launch`, classe 13) : à chaque image du jeu, les canons choisis tirent en tournant sur les canons du groupe, chacun
avec son délai de recharge. Avec 2 canons choisis sur 4, les deux autres tirent à l'image suivante.
