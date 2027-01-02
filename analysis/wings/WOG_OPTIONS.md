# Wings of Glory : le panneau d'options et l'écran de sortie du vol (EGLORY.EXE)

Source : `source/eglory.asm`, lu le 2026-12-06. Les adresses (BCC40h…) restent en hexadécimal, les positions et les
numéros en décimal. Noms proposés :

| Nom proposé | Rôle |
|---|---|
| `FlightOptions_Run_08740` | panneau d'options : fond et images de `FONTS\OPTMENU.PAK`, éléments posés sur la structure des options |
| `FlightOptions_Choices_6EC68` | construit un groupe de choix exclusifs (une case cochée parmi plusieurs) |
| `FlightOptions_Button_6B6A8` | construit un élément cliquable (interrupteur ON / OFF, bouton) |
| `FlightExit_Run_0B098` | écran de sortie : `FONTS\RESTART.SHP` |

Le panneau est ouvert par la fonction 3D28h (touches du vol) avec la structure des options `BCC40h` (`push 0xbcc40`
avant `call FlightOptions_Run_08740`). Les fichiers `MAINOPT.SHP`, `DETLOPT.SHP`… des archives ne sont cités par aucune
chaîne d'`EGLORY.EXE`.

## 1. `FONTS\OPTMENU.PAK`

| Entrée | Contenu |
|---|---|
| 0 | fond plein écran 320 × 200 : tous les libellés du panneau ; le jeu d'images annonce 27 818 octets sur 28 607 |
| 1 | 90 images : 0 à 44 = élément décoché ou OFF, 45 à 89 = le même élément coché ou ON (n + 45) ; 42, 43, 44 = boutons, 87, 88, 89 = boutons enfoncés |

## 2. Groupes de choix (`FlightOptions_Choices_6EC68`)

Paramètres : position (x, y) à l'écran, largeur, hauteur 4, octet de la structure (décalage depuis `BCC40h`), nombre de
choix, puis 7 valeurs par choix : décalage x, décalage y, largeur, hauteur, image décochée, image cochée, 0. Un choix
d'images 0 et 0 n'est pas affiché (variante selon le matériel).

| Groupe | Position | Octet | Choix (décalage x, largeur, images) |
|---|---|---|---|
| TERRAIN DETAIL | (104, 13) | 16 | voir le tableau suivant |
| NUMBER OF CLOUDS | (104, 21) | 22 | id. |
| NUMBER OF TREES | (104, 29) | 20 | id. |
| HAZING | (251, 21) | 18 | FAR (0, 0), 22, 5 / 50 ; NEAR (0, 8), 29, 6 / 51 |
| OBJECT DETAIL | (76, 39) | 14 | HIGH 0, 27, 7 / 52 ; MEDIUM 32, 40, 8 / 53 ; LOW 77, 26, 9 / 54 |
| ENEMY SKILL LEVEL | (99, 104) | 44 | choix 0 : 96, 25, 27 / 72 (ACE) ; choix 1 : 45, 43, 26 / 71 (VETERAN) ; choix 2 : 0, 38, 25 / 70 (ROOKIE) |
| FLIGHT | (46, 144) | 24 | KEYBOARD 0, 49, 34 / 79 ; MOUSE 55, 35, 35 / 80 ; JOYSTICK 96, 48, 36 / 81 ; FS PRO 150, 35, 37 / 82 ; THRUSTMASTER 191, 71, 38 / 83 |
| PANNING | (7, 162) | 30 | six choix aux décalages 0, 55, 96, 150, 191, 268 ; seul NONE (268, 29, 39 / 84) a des images |
| RUDDER | (57, 171) | 26 | KEYBOARD 0, 49, 34 / 79 ; RUDDER PEDALS 56, 74, 40 / 85 |
| THROTTLE | (57, 180) | 28 | KEYBOARD 0, 49, 34 / 79 ; FLIGHTSTICK 56, 64, 41 / 86 |

Les cinq choix des trois lignes de détail :

| Choix | Décalage x | Largeur | Images |
|---|---|---|---|
| 0 % | 0 | 17 | 0 / 45 |
| 25 % | 22 | 21 | 1 / 46 |
| 50 % | 48 | 22 | 2 / 47 |
| 75 % | 75 | 21 | 3 / 48 |
| 100 % | 101 | 26 | 4 / 49 |

FLIGHT existe en quatre variantes, RUDDER et THROTTLE en deux (un seul choix KEYBOARD) : le choix dépend du matériel
détecté (fonction 2BA58h et octet B372Dh), non relu.

## 3. Interrupteurs (`FlightOptions_Button_6B6A8`)

Position et taille à l'écran ; octet de la structure dans le champ 92 de l'élément, image OFF dans le champ 100, image ON
dans le champ 104.

| Libellé | Position | Taille | Octet | Adresse | Images |
|---|---|---|---|---|---|
| SHOW WEAPONS | (76, 47) | 70 × 4 | 12 | BCC4Ch | 10 / 55 |
| SHOW SHADOWS | (153, 47) | 72 × 4 | 13 | BCC4Dh | 11 / 56 |
| STALLS | (119, 57) | 98 × 4 | 32 | BCC60h | 12 / 57 |
| GUN JAMS | (226, 57) | 82 × 4 | 38 | BCC66h | 13 / 58 |
| EASY GUN HITS | (7, 66) | 103 × 4 | 36 | BCC64h | 14 / 59 |
| UNLIMITED AMMO | (119, 66) | 98 × 4 | 35 | BCC63h | 15 / 60 |
| EASY LANDINGS | (226, 66) | 82 × 4 | 33 | BCC61h | 16 / 61 |
| MID AIR COLLISIONS | (7, 75) | 103 × 4 | 34 | BCC62h | 17 / 62 |
| BIGGER BULLETS | (119, 75) | 98 × 4 | 37 | BCC65h | 18 / 63 |
| SUN GLARE | (226, 75) | 82 × 4 | 46 | BCC6Eh | 19 / 64 |
| BIGGER ENGINE | (7, 84) | 103 × 4 | 39 | BCC67h | 20 / 65 |
| YAW\ROLL COUPLE | (118, 84) | 99 × 4 | 41 | BCC69h | 21 / 66 |
| WING SHEARING | (226, 84) | 82 × 4 | 40 | BCC68h | 22 / 67 |
| ROTARY ENGINE | (8, 93) | 102 × 4 | 42 | BCC6Ah | 23 / 68 |
| CENTER OF GRAVITY PLACEMENT | (119, 93) | 189 × 4 | 43 | BCC6Bh | 24 / 69 |
| AUTO SWITCH | (82, 115) | 72 × 4 | 4 | BCC44h | 28 / 73 |
| VICTIM CAM | (163, 115) | 69 × 4 | 3 | BCC43h | 29 / 74 |
| WEAPON CAM | (240, 115) | 71 × 4 | 2 | BCC42h | 30 / 75 |
| MUSIC | (40, 125) | 44 × 4 | 5 | BCC45h | 31 / 76 |
| DIGITAL FX | (98, 125) | 64 × 4 | 6 | BCC46h | 32 / 77 |
| ENGINE NOISE | (176, 125) | 74 × 4 | 7 | BCC47h | 33 / 78 |

### 3.1 Effet de chaque réglage dans libRealSpace

Chaque réglage est relié à celui qui existe déjà dans `config.ini`, commun aux autres jeux et au panneau Ctrl+F11. Il est
relu au début de la mission et à l'ouverture du panneau, appliqué à sa fermeture ; `SAVE` écrit `config.ini`.

| Réglage | Section | Clé |
|---|---|---|
| WEAPON CAM | `Cameras` | `weapon_camera` |
| VICTIM CAM | `Cameras` | `victim_view` |
| AUTO SWITCH | `Cameras` | `auto_switching` |
| MUSIC | `Sound` | `music` |
| DIGITAL FX | `Sound` | `digital_fx` |
| ENGINE NOISE | `Sound` | `engine` |
| SHOW WEAPONS | `Gameplay` | `show_weapons` |
| STALLS | `Gameplay` | `stalls` |
| EASY LANDINGS | `Gameplay` | `easy_landings` |
| MID AIR COLLISIONS | `Gameplay` | `midair_collisions` |
| UNLIMITED AMMO | `Gameplay` | `unlimited_ammo` |
| EASY GUN HITS | `Gameplay` | `easy_gun_hits` |
| ENEMY SKILL LEVEL | `Gameplay` | `difficulty` |
| SUN GLARE | `Cockpit` | `sun_glare` |
| SHOW SHADOWS | `R4nkine` | `shadows` |
| OBJECT DETAIL | `Game` | `object_detail` |
| NUMBER OF TREES | `R4nkine` | `forests` : `off` à 0 % |
| NUMBER OF TREES | `R4nkine` | `forest_density` : 0,25 à 1 |
| NUMBER OF CLOUDS | `Game` | `clouds_enabled` : faux à 0 % |
| TERRAIN DETAIL | `R4nkine` | `buildings` : vrai à 100 % seulement |

Les réglages sans équivalent sont dans la section `WingsOfGlory` : part des nuages, niveau de TERRAIN DETAIL, HAZING,
BIGGER BULLETS, GUN JAMS, BIGGER ENGINE, WING SHEARING, YAW\ROLL COUPLE, ROTARY ENGINE, CENTER OF GRAVITY PLACEMENT et le
texte des conversations.

| Réglage | Effet |
|---|---|
| TERRAIN DETAIL 0 % | sol d'une couleur unie (couleur 74 de la palette) |
| TERRAIN DETAIL 25 % | une couleur par nature du sol, sans texture |
| TERRAIN DETAIL 50 % | seules les textures propres aux cases ; herbe, eau et texture 101 en couleur |
| TERRAIN DETAIL 75 % | toutes les textures, sans les maisons ni les tranchées |
| TERRAIN DETAIL 100 % | tout |
| NUMBER OF CLOUDS | part des nuages de la carte, par quarts |
| NUMBER OF TREES | part des arbres, par quarts |
| HAZING | FAR : brume réglée dans libRealSpace ; NEAR : distances de la brume × 0,65 |
| OBJECT DETAIL | niveau de détail le plus fin des objets (`lodLevel` 0, 1 ou 2) |
| SHOW WEAPONS | armes dessinées sous les avions |
| SHOW SHADOWS | ombres du rendu R4nkine |
| ENEMY SKILL LEVEL | ACE, VETERAN ou ROOKIE : attributs des pilotes ennemis divisés par 1, 2 ou 4, puis vitesses de l'IA recalculées |
| STALLS | décrochage |
| EASY LANDINGS | atterrissage facile |
| GUN JAMS | enrayage |
| BIGGER ENGINE | puissance augmentée |
| WING SHEARING | casse de la structure |
| YAW\ROLL COUPLE | couplage lacet / roulis (`option_coupling`) |
| ROTARY ENGINE | couple du moteur (`option_engine_torque`) |
| CENTER OF GRAVITY PLACEMENT | effet gyroscopique (`option_gyroscopic`) |
| UNLIMITED AMMO | munitions illimitées |
| EASY GUN HITS | ON : pour la cible sélectionnée par le joueur, à partir de 500 × rayon ÷ 16 mètres (340 m pour l'Albatros D.III), une balle du joueur touche dès qu'elle traverse la sphère de l'avion ; OFF : elle doit toujours traverser un volume du chunk `EXTE` |
| BIGGER BULLETS | dégâts des balles du joueur × 3 au lieu de × 2 ; celles des avions alliés comptent toujours × 2, celles des ennemis × 1 (`Tracer::impactDamage`) |
| MID AIR COLLISIONS | choc entre l'avion du joueur et un autre avion : dégâts des deux côtés, son 14 |
| SUN GLARE | éblouissement face au soleil depuis le poste de pilotage |
| AUTO SWITCH | retour automatique de la caméra |
| VICTIM CAM | vue de la victime |
| WEAPON CAM | caméra d'arme |
| MUSIC | musique |
| DIGITAL FX | tous les bruitages du vol ; OFF coupe aussi ENGINE NOISE |
| ENGINE NOISE | moteurs |

FLIGHT, PANNING, RUDDER et THROTTLE sont retirés du panneau de libRealSpace et leurs titres effacés du fond (lignes 134 à 186).

Écarts avec les sources relues :

- **EASY GUN HITS** : aucun effet trouvé dans les sources ; l'effet décrit plus haut est un choix de libRealSpace.
- **SUN GLARE** : niveau, angle et couleur viennent du chunk `FADE` du cockpit. L'angle est écrit 15 dans certains fichiers
  et 15 × 256 dans les autres : lu comme 15 degrés dans les deux cas. Les voiles noir et rouge du même chunk ne sont pas
  reliés.

## 4. Boutons du bas

| Bouton | Position | Taille | Images |
|---|---|---|---|
| SAVE | (14, 188) | 46 × 11 | 42 / 87 |
| RETURN TO MISSION | (71, 188) | 131 × 11 | 43 / 88 |
| EXIT MISSION | (213, 188) | 91 × 11 | 44 / 89 |

## 5. Écran de sortie (`FlightExit_Run_0B098`, `FONTS\RESTART.SHP`)

`RESTART.SHP` annonce 28 512 octets sur 29 300. Images :

| Image | Contenu |
|---|---|
| 0 | cadre, posé en (78, 52) |
| 1 | « You have died. » |
| 2 | « You have landed. » |
| 3 | « You have been captured. » |
| 4 | « EXIT GAME? » |
| 5 | RESTART (6 enfoncé) |
| 7 | ABORT (8 enfoncé) |
| 9 | CONTINUE (10 enfoncé) |
| 11 | VIEW TAPE (12 enfoncé) |
| 13 | SAVE TAPE (14 enfoncé) |
| 15 | CANCEL (16 enfoncé) |
| 17 | « YOUR SCORE: », posé en (114, 88) avec le drapeau 765 |

Le titre (image 1, 2, 3 ou 4 selon le mode) est posé en (99, 59). Boutons de 80 × 12, posés à (36, y) du cadre, soit à
l'écran :

| Bouton | Position à l'écran | Condition |
|---|---|---|
| RESTART | (114, 88) | sans le drapeau 765 |
| ABORT | (114, 102) | — |
| CONTINUE | (114, 116) | — |
| VIEW TAPE | (114, 130) | — |
| CANCEL | (114, 144) | l'une ou l'autre : condition non lue |
| SAVE TAPE | (114, 144) | l'une ou l'autre : condition non lue |

## Choix de la cible du joueur (2027-01-02)

Source : `PLAYPIL.CPP` (touche T) et `WeaponSet::update` (43058h), qui appelle `Scene::pick` (2198Ch). Code : `WOGStrike::keyTargetNearest`.

| Touche | Cible |
|---|---|
| T | avion, ballon ou Zeppelin ennemi suivant, du plus proche au plus lointain |
| Maj+T | le précédent |
| Alt+T | avion allié suivant |
| Ctrl+T | objet au sol ennemi suivant, placé par la mission |
| Ctrl+Alt+T | plus de cible |

La portée est celle du chunk `INFO` de `WEAP` : 80000 m pour tous les avions. Le joueur commence la mission sans cible.

Écart voulu : dans la source, Ctrl+T passe par tous les objets au sol, quel que soit leur camp et décor compris. `WOGMission::isMissionPart` écarte les objets du terrain.

Camps dans `WOGMission` : un objet de mission prend le camp écrit dans le fichier de mission ; un objet du terrain est neutre (0), sauf un canon (`FLAKGUN`), ennemi (255), comme le dit le chunk `ALGN` de son fichier.
