# Pacific Strike — menu principal (PACIFIC.EXE)

Ce document décrit le menu principal de Pacific Strike tel que `PACIFIC.EXE` le dessine et le traite :
fichiers chargés, disposition, boutons et touches, conditions d'affichage, retour à l'introduction quand
personne ne choisit rien, et ce que fait chaque choix. Les écrans ouverts par le menu suivent : plaque d'identité
d'une nouvelle partie (§ 6), Instant Action (§ 7), visionneuse d'objets et générique (§ 8). Le portage dans
libRealSpace est dans `IMPL_PS_MENUS.md`.

Toutes les adresses sont celles de `PACIFIC.EXE` (`--exe pacific`). Les fonctions citées n'ont pas
encore de nom dans `analysis/pacific/known_functions.json` : le § 7 donne les noms proposés, **non
appliqués** (à valider par Rémi). Dans le texte, chaque fonction est désignée par son nom proposé,
suivi une fois de son adresse.

![Menu principal, avec les six boutons](images/ps_menu_complet.png)

*Image de référence produite par `tools/ps_menu_render.py --tout` avec les données du jeu (fond,
panneau, palette et police lus dans les fichiers ; voir les approximations au § 11).*

## 1. Place du menu dans le déroulement

- **Boucle principale du jeu** — `Game_MainLoop` (`sub_61606`, seg143, fonction pas encore nommée).
  À chaque tour, elle :
  1. appelle `Gameflow_RunPartState_61233` ;
  2. met l'état de la partie `[partie+1254]` à 4 ;
  3. si `Gameflow_RunPartState_61233` a demandé le menu, appelle `MainMenu_DispatchChoice` (`sub_6140D`).
- **Ce qui se passe après le menu :**
  1. si le menu a mis l'état à 5 (« Continue Game »), l'état devient 3, c'est-à-dire le même traitement qu'un chargement :
     ```asm
     cmp byte ptr [si+4E6h], 5
     jnz short loc_616BC
     mov byte ptr [si+4E6h], 3
     ```
  2. le script de déroulement tourne (`Gameflow_RunScript_604D4`) ;
  3. la boucle continue tant que l'état vaut 4, et part en vol quand il vaut 1.
- **Instant Action :** la mission vaut 254 (`[partie+1262]`). Dans ce cas, la boucle principale n'appelle pas `sub_75885`, qu'elle appelle avant le vol dans les autres cas :
  ```asm
  cmp byte ptr [si+4EEh], 0FEh
  ```
  `sub_75885` est une fonction pas encore nommée ; son rôle n'a pas été lu.
- **Dispatcher du choix** — `MainMenu_DispatchChoice` (`sub_6140D`, seg143) :
  1. appelle le menu lui-même, `MainMenu_Run` (`sub_C9750`, ovr362, par le relais d'overlay `sub_758B5`) ;
  2. exécute le choix rendu (§ 5) ;
  3. rappelle le menu tant que le choix ne fait pas quitter la boucle du menu.

## 2. Avant le dessin : sauvegardes et introduction

`MainMenu_Run` commence par deux vérifications, qui décident si deux boutons sont affichés :

| Variable | Mise à 1 quand | Bouton qu'elle fait apparaître |
|---|---|---|
| `var_9` | le fichier de reprise existe et porte la bonne signature (`Campaign_CheckSaveSignature_C78B3`) | Continue Game |
| `var_A` | au moins un fichier `*.sav` portant la bonne signature est trouvé (recherche de fichiers `sub_22A2`, puis `sub_22D5`) | Load Game |

- **Chemin du fichier de reprise :** il est construit par `Path_BuildComposite` à partir de trois entrées de la table des chemins : 0, 51 et 88.
- **Introduction :** elle est jouée avant le menu (`Intro_Play_D6C6E`, par le relais `sub_75E44`) si les deux octets `byte_7D13E` et `byte_7A178` valent 0. Le menu met ensuite `byte_7A178` à 1, si bien que l'introduction ne repasse pas au tour suivant.

## 3. Fichiers et disposition

| Élément | Fichier | Entrée | Position à l'écran |
|---|---|---|---|
| Fond (pont du porte-avions, avions en vol) | `GAMEFLOW\OPTSHPS.PAK` | 85 | (0, 0), 320 × 200 |
| Panneau (tableau gris à cadre de bois) | `GAMEFLOW\OPTSHPS.PAK` | 86 | (60, 30), 200 × 140 |
| Palette (256 couleurs) | `GAMEFLOW\OPTPALS.PAK` | 17 | — |
| Police | `FONTS\MMSML.SHP` (chaîne « mmsml ») | image n = caractère n | — |

- **Fenêtre du menu :** rectangle (60, 30)-(259, 169) de l'écran. Le texte est écrit dans une surface (0, 0)-(199, 139) propre au panneau, donc en coordonnées relatives au coin du panneau.
- **Texte :** les caractères sont dessinés avec leurs propres couleurs (pixels de `MMSML.SHP`). La valeur 45 passée
  à la police n'est pas une couleur : c'est le caractère « - », dont la largeur devient celle de l'espace
  (méthode 6 de la table de méthodes de la police, `GlyphObject_MeasureChar_692A4` : bord droit de l'image + 1 ;
  rangée en `[police+20]`).
- **Ligne de séparation :** de (10, 20) à (189, 20), couleur 15.
- **Titre :** « Pacific Strike » en (55, 10).

Textes, dans l'ordre où ils sont écrits (coordonnées dans le panneau) :

| Texte | x | y | Affiché |
|---|---|---|---|
| Pacific Strike | 55 | 10 | toujours |
| Start New Game | 47 | 30 | toujours |
| Instant Action | 50 | 47 | toujours |
| View Objects | 56 | 64 | toujours |
| Display Credits | 50 | 81 | toujours |
| Continue Game | 47 | 98 | si `var_9` |
| Load Game | 50 | 115 | si `var_A` |

## 4. Boutons et touches

- **Création :** chaque bouton est un objet de 36 octets (`CRT_Malloc16_Retry`), construit par `sub_74A8C` à x = 11 avec une taille de 210 × 15. Il est rangé dans la liste de la fenêtre par `sub_74C8A`.
- **Valeur rendue :** elle est à l'offset 34 du bouton (`[bouton+34]`).
- **Touche de raccourci :** c'est le code clavier (scancode) passé dans le mot haut de l'argument de `CRT_Malloc16_Retry`. Par exemple, `push large 1F0024h` donne 31, la touche S, et une taille de 36.

| Bouton | y | Valeur rendue | Touche | Affiché |
|---|---|---|---|---|
| Start New Game | 23 | 0 | S | toujours |
| Instant Action | 43 | 3 | I | toujours |
| View Objects | 59 | 4 | V | toujours |
| Display Credits | 75 | 5 | D | toujours |
| Continue Game | 91 | 1 | C | si `var_9` |
| Load Game | 107 | 2 | L | si `var_A` |

Déroulement de l'écran :

1. **Fond seul.** Le fond est dessiné. Si `word_79D77` vaut 0, le menu attend jusqu'à 1 000 tops d'horloge (17 s)
   tant que `sub_5EE45` est vrai, ou jusqu'à l'appui sur une touche. L'horloge est `dword_7B29D`, celle des
   cinématiques : 60 tops par seconde (`PACIFIC_CINEMATIQUES.md` § 1). Le rôle de `sub_5EE45` n'a pas été lu.
2. **Panneau et musique.** Le panneau s'affiche et la musique 6 est demandée (`Music_SetPendingTune_5ED30`).
3. **Boucle d'événements.** Elle passe par `sub_74CE9`, avec un choix initial de 6, qui veut dire « rien ».
4. **Personne ne choisit.** Après 2 000 tops sans choix (33 s), le menu :
   - met `var_55` à 1 ;
   - remet `byte_7D13E` et `byte_7A178` à 0 ;
   - rend 6.

   Le dispatcher rappelle alors le menu ; comme les deux octets valent 0, **l'introduction est rejouée** avant que le menu soit redessiné. C'est la démonstration en boucle de l'écran-titre.

## 5. Ce que fait chaque choix

`MainMenu_DispatchChoice` force le choix à 0 (Start New Game) si l'octet `[partie+1253]` vaut 1. Le rôle de cet octet n'a pas été établi.

| Choix | Bouton | Action |
|---|---|---|
| 0 | Start New Game | voir la liste 1 sous le tableau ; sortie de la boucle du menu |
| 1 | Continue Game | le chemin du fichier de reprise est copié dans `[partie+1168]` ; état `[partie+1254]` = 5, ce qui donne le traitement d'un chargement (§ 1) ; sortie |
| 2 | Load Game | sélecteur de fichier `SaveLoad_ChooseFile` (`sub_DEEAD`) ; si un fichier est choisi, état = 3 (chargement) et sortie ; sinon retour au menu |
| 3 | Instant Action | voir la liste 2 sous le tableau |
| 4 | View Objects | visionneuse d'objets 3D `ObjectViewer_Run` (`sub_CFD84`), puis effacement de l'écran ; retour au menu |
| 5 | Display Credits | voir la liste 3 sous le tableau ; retour au menu |
| 6 | (aucun, délai écoulé) | retour au menu, introduction rejouée (§ 4) |

**1. Start New Game.** Dans l'ordre :

1. `NewGame_ResetFlags` (`sub_C84D5`) remet à zéro des drapeaux de partie (deux `GameVar_ClearFlag_56520`, plus `sub_5660A` et `sub_5629F`) ;
2. si `[partie+1253]` ≠ 1, `NewGame_EnterPilotName` (`sub_CCC2F`) est appelée.

**2. Instant Action.** Dans l'ordre :

1. l'écran de préparation `InstantAction_Setup` (`sub_E10EB`) s'ouvre ;
2. s'il rend vrai :
   - l'écran est effacé ;
   - la mission `[partie+1262]` = 254 ;
   - l'état passe à 1 (vol) ;
   - le programme sort de la boucle du menu ;
3. sinon, `byte_7D13E` = 1, ce qui évite de rejouer l'introduction, et le menu revient.

**3. Display Credits.** Dans l'ordre :

1. l'écran est passé en fond gris (`Screen_GrayBackdrop`, `sub_60DA5`) ;
2. le bloc `[partie+1976]` est libéré ;
3. l'écran est effacé ;
4. la musique 5 est demandée ;
5. le générique `Credits_Run` (`sub_C4440`, chaîne « credits ») est lancé, par le relais `sub_755FA`.

Le sélecteur `SaveLoad_ChooseFile` est celui de l'instruction `LOAD_GAME` du déroulement (`README.md`) ;
la fenêtre et le format des sauvegardes sont décrits dans `README.md` § 3.9.

## 6. Nouvelle partie : la plaque d'identité

`NewGame_EnterPilotName` (`sub_CCC2F`, ovr366, 1 090 lignes) fait remplir une plaque d'identité militaire. Lu le
2026-11-28 pour le portage, sauf la fonction appelée à la fin (`sub_CC810`, pas encore nommée, pas lue).

![Plaque d'identité dans libRealSpace](images/ps_lrs_plaque.png)

*Écran de `PSRegister` dans libRealSpace, capturé par `ps_menu_test` après la saisie de SMITH, JOHN et ACE.*

| Élément | Valeur |
|---|---|
| image | `GAMEFLOW\OPTSHPS.PAK` entrée 47, écran entier |
| palette | `GAMEFLOW\OPTPALS.PAK` entrée 7 |
| police | `FONTS\TAGFONT.SHP` (chaîne « tagfont ») |
| zone de texte | (65, 50)-(123, 91) |

Les quatre champs de la plaque (`Widget_ComputeAndStoreBounds_D0EE2`, 4 mots rangés tels quels : 67, y haut, 63,
y bas) :

| Champ | Étiquette sur la plaque | x | y haut | y bas | Rangé en (dseg) |
|---|---|---|---|---|---|
| 0 | LAST | 67 | 55 | 60 | 3988 |
| 1 | FIRST | 67 | 64 | 69 | 4008 |
| 2 | CALLSIGN | 67 | 74 | 79 | 4028 |
| 3 | RANK | 67 | 84 | 89 | — |

Saisie, touche par touche (codes clavier du jeu) :

| Touche | Moment | Effet |
|---|---|---|
| lettre | appui | mise en majuscule ; acceptée seulement de A à Z, si le champ a moins de 19 lettres et si le texte allongé fait au plus 50 pixels de large |
| Retour arrière (14) | appui | champ non vide : dernière lettre retirée ; champ vide : retour au champ précédent, dont le texte redevient modifiable |
| Tab (15) | relâchement | champ non vide : champ suivant ; sur l'indicatif, reste sur l'indicatif |
| Entrée (28) | relâchement | champ non vide : champ suivant ; sur l'indicatif, fin de la saisie |

- **Affichage :** les champs déjà remplis, puis le champ en cours suivi d'un curseur « _ » (gabarit `%X%Y%S_`).
- **Fin :** espaces de fin retirés, noms mis en majuscules (`CRT_Strupr_2EE0`), grade « LIEUTENANT_JG » écrit dans le
  4ᵉ champ, noms copiés en dseg 3988, 4008 et 4028, puis `sub_CC810`.

## 7. Instant Action

Trois écrans, lus le 2026-11-28 (positions, valeurs et touches) ; les écrans que la mission traverse ensuite ne le
sont pas (fin du § 7).

### 7.1 Les trois panneaux

`InstantAction_Setup` (`sub_E10EB`, ovr394) : image `OPTSHPS.PAK` entrée 137 (écran entier), palette `OPTPALS.PAK`
entrée 19, police `MMSML.SHP`.

![Instant Action](images/ps_lrs_ia_panneaux.png)

| Bouton | x | y | Largeur | Hauteur | Valeur | Touche | Suite |
|---|---|---|---|---|---|---|---|
| LAND ATTACK | 10 | 7 | 93 | 181 | 4 | L | choix des cibles, missions `INST-M2` |
| SHIP ATTACK | 114 | 7 | 90 | 181 | 5 | S | choix des cibles, missions `INST-M1` |
| GAUNTLET | 215 | 7 | 92 | 181 | 0 | G | choix de l'avion |
| (sortie) | 0 | 195 | 319 | 199 | 3 | Échap | retour au menu, valeur fausse |

Le 4ᵉ bouton est rangé avec ces deux derniers nombres comme les autres boutons (largeur, hauteur) ; ils débordent de
l'écran.

### 7.2 Le choix des cibles

`InstantAction_ChooseTargets` (`sub_DFF70`, ovr394, fonction pas encore nommée) : fenêtre en (88, 35), image
`OPTSHPS.PAK` entrée 139, image 0 ; les images 1 et 2 (36 × 23) sont attachées aux deux boutons du haut et dessinées
en (163, 69) et (113, 69).

![Choix des cibles](images/ps_lrs_ia_cibles.png)

| Bouton | x | y | Largeur | Hauteur | Valeur | Touche | Image attachée |
|---|---|---|---|---|---|---|---|
| USA TARGETS | 71 | 34 | 50 | 25 | 1 | U | 1 en (163, 69) |
| JAPANESE TARGETS | 32 | 34 | 50 | 25 | 2 | J | 2 en (113, 69) |
| (sortie) | 42 | 76 | 100 | 20 | 3 | Échap | — (retour au menu principal) |

(x et y comptés depuis le coin de la fenêtre.) Mission préparée selon la valeur rendue (`InstantAction_Setup`) :

| Panneau | Cibles | Fichier | 3ᵉ argument de `sub_DB462` |
|---|---|---|---|
| LAND ATTACK | USA (1) | `inst-m2j` | 1 |
| LAND ATTACK | japonaises (2) | `inst-m2` | 1 |
| SHIP ATTACK | USA (1) | `inst-m1j` | 2 |
| SHIP ATTACK | japonaises (2) | `inst-m1` | 2 |

Les fichiers en « j » sont donc ceux où les cibles sont américaines. La mission passe ensuite par l'éditeur
de mission (`sub_DB462`, ovr389, nom proposé `MissionEdit_Run_DB462`), puis par la réécriture de la mission
(`sub_DC99A`). Lus le 2027-01-01 dans les sources C reconstruites (`PACIFIC\OV7628.CPP`) ; le choix de l'emport des
avions américains ennemis (`sub_DC811`) a été vérifié dans l'assembleur.

### 7.2 bis L'éditeur de mission

Même écran que `MEDIT_SCREEN` (`MEDIT.PAK`, police `SM-FONT`), carte dessinée en (−28, −14), sans les deux lignes de
réserve. Il a deux pages : les patrouilles du joueur et les patrouilles ennemies.

| Bouton | x | Images de l'entrée 3 | Effet |
|---|---|---|---|
| EXIT (touche Q) | 23 | 0 et 1 | retour au menu principal |
| CLEAR | 53 | 4 et 5 | vide la page affichée |
| JAPAN | 84 | 10 et 11 | page des patrouilles ennemies |
| USA | 113 | 8 et 9 | page des patrouilles du joueur |
| PLAY | 143 | 12 et 13 | vol ; refusé sans avion pour le joueur (« Player Not Allocated! ») |

Chaque camp a trois patrouilles, 4 avions au plus par patrouille et 6 en tout. Les deux pages proposent les 24 avions
(`PLAN` puis `JPLN`). Le premier avion ajouté côté joueur est le sien.

Côté ennemi, l'objectif vient de `JOBJ` et le niveau de chaque pilote de `JPIL` :

| Objectif | Patrouilles au plus | Variables |
|---|---|---|
| Defend Main Trgt. | 1 | 235 |
| Attack Carrier | 2 | 230 et 231 |
| Intercept | 3 | 232, 233 et 234 |

La variable reçoit le nombre d'avions de la patrouille ; les scènes de la mission s'en servent pour activer les objets.
À l'acceptation, les 36 derniers objets de la mission sont réécrits : 24 ennemis (un groupe de 4 par patrouille, dans
l'ordre du tableau), puis les 12 du joueur et de ses ailiers. Le profil ennemi est `JAP-R`, `JAP-V` ou `JAP-A` selon le
niveau. L'emport japonais vient de `JWPN` ; l'emport américain est le nom de `WEAP` suivi de la lettre de la mission.

### 7.3 Le choix de l'avion (Gauntlet)

`InstantAction_ChoosePlane` (`sub_E079D`, ovr394, fonction pas encore nommée) : fenêtre (60, 30), panneau
`OPTSHPS.PAK` entrée 86 comme le menu, palette `OPTPALS.PAK` entrée 17, police `MMSML.SHP`, flèches de
`GAMEFLOW\SAVELOAD.PAK` (entrée 1 en haut, entrée 0 en bas). Le fond du menu (entrée 85) n'est pas redessiné par
cette fonction : dans le jeu, c'est l'écran laissé par la fenêtre du menu (déduction, pas vérifiée).

![Choix de l'avion](images/ps_lrs_ia_avion.png)

Textes (coordonnées dans la fenêtre) : « Choose Plane » en (55, 10), ligne (10, 20)-(189, 20) couleur 15, nom de
l'avion en (51, 64) (gabarit `%X%Y%J%S`, 3ᵉ valeur 2), « Play » en (16, 118) (même gabarit, 3ᵉ valeur 4), « Exit » en
(155, 118). Le sens de la 3ᵉ valeur n'a pas été lu.

| Bouton | x | y | Largeur | Hauteur | Valeur | Touche | Effet |
|---|---|---|---|---|---|---|---|
| flèche du haut (`SAVELOAD.PAK` 1) | 90 | 42 | 15 | 10 | 10 | — | avion précédent ; désactivée au rang 0 |
| flèche du bas (`SAVELOAD.PAK` 0) | 90 | 88 | 15 | 10 | 9 | — | avion suivant ; désactivée au rang 23 |
| (Entrée) | 46 | 59 | 10 | 10 | 99 | Entrée | vol |
| Exit | 150 | 113 | 100 | 20 | 8 | Échap | retour au menu principal, valeur fausse |
| Play | 16 | 118 | 80 | 20 | 99 | P | vol |

- **Liste des avions :** chunks `PLAN` (10 noms de 20 octets) puis `JPLN` (15 noms) de `STRING.IFF`, lus l'un à la
  suite de l'autre (`Strings_Get_CA536`) ; le rang va de 0 à 23, si bien que le dernier nom de `JPLN`
  (« A6M-5 - Kamikaze ») n'est jamais proposé. L'écran part du rang 0.
- **Vol :** `InstantAction_LaunchGauntlet` (`sub_DFE10`, fonction pas encore nommée) : rangs 0 à 9 (avions
  américains) → mission `inst-mg`, réécrite par `Gameflow_WriteInstantMission_CAEBB` avec l'avion choisi ; rangs 10
  et plus (japonais) → `inst-mgj`, par `sub_DAFB0` et `sub_DC99A`. Dans les deux cas un compteur par avion est
  augmenté, plafonné à 4 ; son rôle n'a pas été établi.

## 8. Visionneuse d'objets et générique

- **Visionneuse** (`ObjectViewer_Run`, `sub_CFD84`, et sa construction `sub_CE943`, ovr370, pas encore nommée) :
  musique 7, fichiers `GAMEFLOW\OBJWORLD.IFF`, `GAMEFLOW\OBJVIEW.IFF` et `GAMEFLOW\OBJVIEW.PAK` (entrées 9 = police,
  0 = panneau du bas, 4 = boutons). Les boutons occupent les mêmes positions que dans la visionneuse de Strike
  Commander (`SCObjectViewer` : sortie en (272, 170), rotations en (178, 167) et (236, 167)). Le corps n'a pas été
  lu au-delà des fichiers et des boutons.
- **Générique** (`Credits_Run`, `sub_C4440`, ovr352) : lit `MIDGAMES\CREDITS.IFF` (chunks `INFO`, palettes, polices,
  lignes) avec les mêmes valeurs par défaut que le générique d'OPTEST (`SCCredit`, `RSCredits` : 10 images/s,
  hauteurs 8, écarts 10, 10, 15 et 10, x 150 et 170). La fonction ne cite aucune chaîne de score.

## 9. États de la partie écrits par le menu

L'octet d'état est `[partie+1254]`. Les valeurs ci-dessous sont celles du tableau des instructions de déroulement de
`README.md`, complété par le § 1.

| Valeur | Sens | Écrite par le menu pour |
|---|---|---|
| 1 | partir en vol | Instant Action |
| 3 | charger une partie | Load Game |
| 5 | reprendre la partie (devient 3 dans la boucle principale) | Continue Game |

## 10. Noms proposés (non appliqués)

| Adresse | Segment | Nom proposé | Base du nom |
|---|---|---|---|
| `sub_61606` | seg143 | `Game_MainLoop_61606` | boucle d'états de la partie, appelle le menu et le vol |
| `sub_6140D` | seg143 | `MainMenu_DispatchChoice_6140D` | lu |
| `sub_C9750` | ovr362 | `MainMenu_Run_C9750` | lu |
| `sub_C84D5` | ovr360 | `NewGame_ResetFlags_C84D5` | appels seulement |
| `sub_CCC2F` | ovr366 | `NewGame_EnterPilotName_CCC2F` | lu (§ 6) |
| `sub_E10EB` | ovr394 | `InstantAction_Setup_E10EB` | lu (§ 7.1) |
| `sub_DFF70` | ovr394 | `InstantAction_ChooseTargets_DFF70` | lu (§ 7.2) |
| `sub_E079D` | ovr394 | `InstantAction_ChoosePlane_E079D` | lu (§ 7.3) |
| `sub_DFE10` | ovr394 | `InstantAction_LaunchGauntlet_DFE10` | lu (§ 7.3) |
| `sub_DB462` | ovr389 | `MissionEdit_Run_DB462` | lue (§ 7.2 bis) |
| `sub_CFD84` | ovr370 | `ObjectViewer_Run_CFD84` | fichiers et boutons seulement |
| `sub_CE943` | ovr370 | `ObjectViewer_Construct_CE943` | fichiers et boutons seulement |
| `sub_DEEAD` | ovr391 | `SaveLoad_ChooseFile_DEEAD` | rôle dans le menu et dans `LOAD_GAME` |
| `sub_C4440` | ovr352 | `Credits_Run_C4440` | fichiers et chunks |
| `sub_60DA5` | seg143 | `Screen_GrayBackdrop_60DA5` | appels seulement : copie d'écran de 64 000 octets et `Palette_BuildGrayscale_60CD9` |

Les relais d'overlay `sub_758B5`, `sub_75E44` et `sub_755FA` prendraient le nom de leur cible, comme les autres relais.

## 11. Image de référence : `tools/ps_menu_render.py`

```bash
python3 tools/ps_menu_render.py --donnees <dossier DATA extrait de PACIFIC.DAT> analysis/pacific/images/ps_menu.png
python3 tools/ps_menu_render.py --donnees <DATA> --tout analysis/pacific/images/ps_menu_complet.png
```

- **Ce qui est lu dans le code :** les fichiers et les entrées, la position du panneau, la ligne de séparation, les
  positions des textes, la largeur des caractères et celle de l'espace (§ 3).
- **Ce qui est approché, faute d'avoir lu le moteur de texte jusqu'au bout :** 1 pixel entre deux caractères, et le
  haut des caractères posé sur le y donné.

![Menu sans sauvegarde](images/ps_menu.png)

## 12. libRealSpace

Le menu et ses écrans sont portés : `IMPL_PS_MENUS.md` (fichiers modifiés dans `tools/ps_midgame_ref/`, essai
`ps_menu_test`). Continue Game et Load Game sont portés (`README.md` § 3.9). L'éditeur de mission est
porté directement dans libRealSpace (`PSMissionEditorShot`, dérivé de `PSMissionPlanShot`) ; `PSInstantPlan` garde les
patrouilles choisies et les applique au chargement de la mission, y compris l'avion choisi pour Gauntlet.

Deux différences avec l'éditeur lu dans les sources :
- la patrouille ennemie affichée n'est pas comptée dans les objectifs déjà pris : changer de page ne change donc pas son
  objectif ;
- un avion ennemi n'est pas ajouté quand aucun objectif n'est libre pour lui (une troisième patrouille de Baka).
