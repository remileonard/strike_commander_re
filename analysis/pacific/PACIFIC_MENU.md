# Pacific Strike — menu principal (PACIFIC.EXE)

Ce document décrit le menu principal de Pacific Strike tel que `PACIFIC.EXE` le dessine et le traite :
fichiers chargés, disposition, boutons et touches, conditions d'affichage, retour à l'introduction quand
personne ne choisit rien, et ce que fait chaque choix. Il termine par ce qui manque dans libRealSpace.

Toutes les adresses sont celles de `PACIFIC.EXE` (`--exe pacific`). Les fonctions citées n'ont pas
encore de nom dans `analysis/pacific/known_functions.json` : le § 7 donne les noms proposés, **non
appliqués** (à valider par Rémi). Dans le texte, chaque fonction est désignée par son nom proposé,
suivi une fois de son adresse.

![Menu principal, avec les six boutons](images/ps_menu_complet.png)

*Image de référence produite par `tools/ps_menu_render.py --tout` avec les données du jeu (fond,
panneau, palette et police lus dans les fichiers ; voir les approximations au § 8).*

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
| `var_9` | le fichier de reprise existe et se lit (`sub_757F9`, qui appelle `sub_C78B3`) | Continue Game |
| `var_A` | au moins un fichier `*.sav` est trouvé (recherche de fichiers `sub_22A2`, puis `sub_22D5`) | Load Game |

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
- **Couleur du texte :** 45.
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

1. **Fond seul.** Le fond est dessiné. Si `word_79D77` vaut 0, le menu attend jusqu'à 1 000 unités d'horloge tant que `sub_5EE45` est vrai, ou jusqu'à l'appui sur une touche. L'unité de cette horloge n'a pas été établie ici.
2. **Panneau et musique.** Le panneau s'affiche et la musique 6 est demandée (`Music_SetPendingTune_5ED30`).
3. **Boucle d'événements.** Elle passe par `sub_74CE9`, avec un choix initial de 6, qui veut dire « rien ».
4. **Personne ne choisit.** Après 2 000 unités d'horloge sans choix, le menu :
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

Écrans appelés, d'après les chaînes qu'ils utilisent. Leur corps n'a **pas** été lu en détail.

| Écran | Chaînes et appels relevés |
|---|---|
| `NewGame_EnterPilotName` (1 090 lignes) | police « tagfont », gabarit `%X%Y%S_` (texte suivi d'un curseur `_`), `%X%YLIEUTENANT_JG` (grade), mise en majuscules (`CRT_Strupr_2EE0`) |
| `InstantAction_Setup` (565 lignes) | « Choose Plane », « Play », « Exit », images « inst-mg », « inst-m1 », « inst-m2 » (et leurs variantes en « j ») |
| `ObjectViewer_Run` | musique (`Music_Stop_5ED8F`, `Music_SetPendingTune_5ED30`), appels de méthodes d'objets |
| `SaveLoad_ChooseFile` | appelle `Screen_GrayBackdrop` ; c'est le sélecteur déjà cité pour l'instruction `LOAD_GAME` du déroulement (`README.md`) |
| `Credits_Run` | chaîne « credits » |

`NewGame_EnterPilotName` semble donc être la saisie du nom du pilote sur une plaque d'identité, avec le grade de lieutenant (junior grade). C'est une interprétation tirée de ses chaînes seulement, pas de son code.

## 6. États de la partie écrits par le menu

L'octet d'état est `[partie+1254]`. Les valeurs ci-dessous sont celles du tableau des instructions de déroulement de `README.md`, complété par le § 1.

| Valeur | Sens | Écrite par le menu pour |
|---|---|---|
| 1 | partir en vol | Instant Action |
| 3 | charger une partie | Load Game |
| 5 | reprendre la partie (devient 3 dans la boucle principale) | Continue Game |

## 7. Noms proposés (non appliqués)

| Adresse | Segment | Nom proposé | Base du nom |
|---|---|---|---|
| `sub_61606` | seg143 | `Game_MainLoop_61606` | boucle d'états de la partie, appelle le menu et le vol |
| `sub_6140D` | seg143 | `MainMenu_DispatchChoice_6140D` | lu |
| `sub_C9750` | ovr362 | `MainMenu_Run_C9750` | lu |
| `sub_C84D5` | ovr360 | `NewGame_ResetFlags_C84D5` | appels seulement |
| `sub_CCC2F` | ovr366 | `NewGame_EnterPilotName_CCC2F` | chaînes seulement |
| `sub_E10EB` | ovr394 | `InstantAction_Setup_E10EB` | chaînes seulement |
| `sub_CFD84` | ovr370 | `ObjectViewer_Run_CFD84` | rôle dans le menu, corps non lu |
| `sub_DEEAD` | ovr391 | `SaveLoad_ChooseFile_DEEAD` | rôle dans le menu et dans `LOAD_GAME` |
| `sub_C4440` | ovr352 | `Credits_Run_C4440` | chaîne « credits » |
| `sub_60DA5` | seg143 | `Screen_GrayBackdrop_60DA5` | appels seulement : copie d'écran de 64 000 octets et `Palette_BuildGrayscale_60CD9` |

Les relais d'overlay `sub_758B5`, `sub_75E44` et `sub_755FA` prendraient le nom de leur cible, comme les autres relais.

## 8. Image de référence : `tools/ps_menu_render.py`

```bash
python3 tools/ps_menu_render.py --donnees <dossier DATA extrait de PACIFIC.DAT> analysis/pacific/images/ps_menu.png
python3 tools/ps_menu_render.py --donnees <DATA> --tout analysis/pacific/images/ps_menu_complet.png
```

- **Ce qui est lu dans le code :**
  - les fichiers et les entrées ;
  - la position du panneau ;
  - la ligne de séparation ;
  - les positions des textes et la couleur 45.
- **Ce qui est approché, faute d'avoir lu le moteur de texte :**
  - l'avance d'un caractère (largeur de son image + 1) ;
  - la largeur de l'espace (4) ;
  - le fait que les pixels des caractères soient repeints en couleur 45 ;
  - le placement vertical des caractères (le titre paraît coupé en haut).

  L'image est faite pour reconnaître l'écran, pas pour être comparée pixel par pixel.

![Menu sans sauvegarde](images/ps_menu.png)

## 9. libRealSpace

- **Point de départ actuel :** `src/executables/ps/main.cpp` ne porte pas encore de menu principal (commentaire « Pas encore de menu principal porté : la campagne démarre directement sur le gameflow »). L'introduction y est jouée par `PSGameFlow::playIntro` (`IMPL_PS_MIDGAMES.md`).
- **Classe de base existante :** Strike Commander a déjà `SCMainMenu`, dont plusieurs méthodes sont virtuelles (`OnStartNewGame`, `OnTrainingMission`, `LoadGame`). Comme `PSAnimationPlayer` dérive de `SCAnimationPlayer`, un menu de Pacific Strike pourrait dériver de `SCMainMenu`. Il ne changerait que :
  - les fichiers (`OPTSHPS.PAK` 85 et 86, `OPTPALS.PAK` 17, police `MMSML.SHP`) ;
  - les six boutons du § 4 et leurs touches ;
  - le retour à l'introduction après le délai.

  Rien n'a été écrit : c'est une proposition à valider.
- **Écrans pas encore lus en détail :** avant de porter Start New Game et Instant Action, il faut lire `NewGame_EnterPilotName` et `InstantAction_Setup`.
