# Wings of Glory : le menu principal dans libRealSpace (branche r4nkine)

Ce document livre le menu principal de Wings of Glory pour `neowog_r4`. Il fait suite au chargement des archives
(`IMPL_WOG_CHARGEMENT.md`). Il a deux parties :

- § 1 à 3 : le menu tel que `WINGS_OF.EXE` le dessine et le traite ;
- § 4 à 7 : le code de libRealSpace, qui est une nouvelle classe, `WOGMainMenu`, dérivée de `SCMainMenu`.

![Menu principal dans libRealSpace](images/wog_lrs_menu.png)

*Écran de `WOGMainMenu` capturé par `wog_menu_test` sur les archives du jeu, sans sauvegarde. Continue Game et Load
Game ne sont donc pas posés : leurs emplacements gravés dans le panneau restent visibles.*

## 1. Le menu dans `WINGS_OF.EXE`

Le menu est une fonction pas encore nommée, `sub_68D43` (ovr187, 1 486 lignes). Elle dessine le menu et attend un
choix. Nom proposé : `MainMenu_Run_68D43`. Elle est appelée, par le relais d'overlay `sub_58B15`, par
`Gameflow_MainLoop_B155`, qui traite le choix rendu (§ 3).

| Élément | Fichier | Entrée | Position |
|---|---|---|---|
| fond (ciel, biplans) | `GAMEFLOW\MENUS.PAK` | 47 | (0, 0), 320 × 199 |
| panneau de bois | `GAMEFLOW\MENUS.PAK` | 7 | (66, 35), 189 × 156 |
| palette | `GAMEFLOW\MENUS.PAK` | 48, puis 6 par-dessus | — |
| musique | `MIDGAMES\AMUSIC.PAK` | morceau 17 (`Music_LoadTune_13AF4`) | — |

La fenêtre du menu est en (66, 35). Les six boutons sont des images de 115 × 13 placées à x = 37 dans la fenêtre,
soit x = 103 à l'écran. Ils n'ont pas de touche de raccourci : l'allocation de chaque bouton passe 48 seul, sans
code clavier dans le mot haut.

| Bouton | Image (entrée) | Animation d'appui (entrée) | y dans la fenêtre | y à l'écran | Valeur rendue | Posé |
|---|---|---|---|---|---|---|
| Continue Game | 0 | 8 | 26 | 61 | 1 | si `.\gensave.tmp` existe et se lit |
| Load Game | 1 | 9 | 45 | 80 | 2 | si un `saved\*.SAV` existe et se lit |
| New Game | 2 | 10 | 63 | 98 | 0 | toujours |
| Create Mission | 3 | 11 | 82 | 117 | 3 | toujours |
| Flight Recorder | 4 | 12 | 100 | 135 | 4 | toujours |
| View Objects | 5 | 13 | 117 | 152 | 5 | toujours |

La lecture des fichiers de sauvegarde est contrôlée par `sub_58AD6`, une fonction pas encore nommée qui n'a pas été
lue.

## 2. Déroulement de l'écran

1. Fond, panneau et boutons dessinés ; palette chargée.
2. Boucle d'attente, avec la valeur 6 au départ, qui veut dire « aucun choix ». La fin de l'attente sans choix dépend
   de l'octet `byte_603B1` :
   - s'il vaut 0, ou si `sub_13E26` rend faux : le menu s'arrête après plus de 30 secondes sans choix. L'horloge
     est `dword_5E7D3`, divisée par 60 (`div ebx` avec 60, puis `cmp eax, 30`) ;
   - sinon : il s'arrête quand `sub_13D5A` rend vrai.

   Le rôle de ces deux fonctions et de cet octet n'a pas été établi.
3. Un choix joue l'**animation d'appui** du bouton :
   - l'entrée 8 à 13 de `MENUS.PAK` (7 images) est dessinée à la place du bouton, en (103, y à l'écran) ;
   - chaque image reste au moins 3 tops (`Stopwatch_Elapsed_56336`, `cmp eax, 3`) ;
   - le bouton normal est ensuite redessiné.

   Dans les données, c'est un reflet qui traverse le bouton.
4. Load Game (2) ouvre le sélecteur `sub_BE70`, et Flight Recorder (4) ouvre le sélecteur `sub_C234`, avant de
   rendre la main. Ces deux fonctions ne sont pas encore nommées et n'ont pas été lues.
5. La musique est arrêtée en fondu (`sub_13C38` avec 1 000), puis la valeur est rendue.

## 3. Ce que fait chaque choix (`Gameflow_MainLoop_B155`)

Avant le premier affichage, le jeu joue le logo `MIDGAMES\ORIGIN.PAK` (`sub_7CEC0`), puis l'introduction. Celle-ci
est `MIDGAMES\MIDGAM02.PAK` (`sub_7D36A`) si `byte_5B471` est posé, et `MIDGAMES\MIDGAM01.PAK` avec les voix
`NOISE\MIDNOISE.PAK` sinon (`sub_78A05`, 6 544 lignes). Ces trois fonctions ne sont pas encore nommées.

| Valeur | Bouton | Suite |
|---|---|---|
| 0 | New Game | voir la liste sous le tableau ; puis le déroulement de la campagne |
| 1 | Continue Game | chargement de `.\gensave.tmp` (`sub_BFE1`), arrêt de la musique, déroulement |
| 2 | Load Game | si le sélecteur a donné un fichier : état de la partie `[partie+252]` = 3 (chargement) ; sinon retour au menu |
| 3 | Create Mission | voir la liste sous le tableau |
| 4 | Flight Recorder | si le sélecteur a donné une bande : mission 254, état 1, code de sortie 2 (rejeu) ; sinon retour au menu |
| 5 | View Objects | visionneuse `sub_25873` (`GAMEFLOW\OBJWORLD.IFF`), puis retour au menu |
| 6 | (délai écoulé) | introduction rejouée (`MIDGAM02` ou `MIDGAM01` selon `byte_5B471`), puis retour au menu |

**New Game (0).** Dans l'ordre :

1. `sub_66770` ;
2. si `[partie+251]` ≠ 1 : `sub_685E0`, un écran qui charge `GAMEFLOW\WWISHPS.PAK`, `GAMEFLOW\WWIPALS.PAK` et la
   police `FONTS\FORMFONT.SHP`.

**Create Mission (3).** Si `sub_1368D` rend vrai :

1. une chaîne est copiée dans `[partie+167]` ;
2. mission 254, état 1 (vol) ;
3. `sub_860F0`(7).

Les fonctions de ce paragraphe ne sont pas encore nommées ; seuls leurs fichiers et leurs appels ont été relevés.

Noms proposés, non appliqués :

| Adresse | Segment | Nom proposé |
|---|---|---|
| `sub_68D43` | ovr187 | `MainMenu_Run_68D43` |
| `sub_685E0` | ovr187 | `NewGame_Screen_685E0` |
| `sub_25873` | seg052 | `ObjectViewer_Run_25873` |
| `sub_BE70` | seg020 | `SaveLoad_ChooseGame_BE70` |
| `sub_C234` | seg020 | `FlightRecorder_ChooseTape_C234` |
| `sub_BFE1` | seg020 | `Game_Load_BFE1` |
| `sub_7CEC0` | ovr226 | `Intro_PlayOriginLogo_7CEC0` |
| `sub_7D36A` | ovr226 | `Intro_PlayMidgame02_7D36A` |
| `sub_78A05` | ovr225 | `Intro_PlayMidgame01_78A05` |

## 4. Ce qui est porté

| Élément | Porté | Pas encore porté |
|---|---|---|
| menu | fond, panneau, palette, six boutons et leurs conditions, animation d'appui, morceau 17, délai de 30 s | contrôle du contenu des sauvegardes (`sub_58AD6`) ; arrêt sur la fin de la musique (`byte_603B1`) ; fondu de la musique |
| choix | aiguillage des six valeurs | les écrans et actions de chaque choix (§ 3) : un message dans la console |
| délai | le délai repart | l'introduction (`MIDGAM01.PAK`, `MIDGAM02.PAK`) et le logo `ORIGIN.PAK` |

## 5. Essai : `wog_menu_test`

```bash
sh tools/wog_ref/build.sh <libRealSpace, branche r4nkine> <r4nkine/include> <sortie>
xvfb-run -a -s "-screen 0 1024x768x24" <sortie>/wog_menu_test <dossier des 7 archives> <dossier des images>
```

L'essai compile toute la bibliothèque avec le moteur ordinaire de libRealSpace, sans `r4game` (R4nkine n'est pas
construit ici). Il monte les 7 archives avec `WOGAssetManager`, enregistre `WOGMainMenu` par
`SCMainMenu::registerType`, ouvre le menu dans une fenêtre SDL et enregistre l'écran.

Résultat :

@@RESULT@@

## 6. Code : `WOGMainMenu`

@@FILE wings_of_glory/WOGMainMenu.h@@

@@FILE wings_of_glory/WOGMainMenu.cpp@@

## 7. Code : `neowog_r4`

Après le chargement, `main` enregistre `WOGMainMenu` (`SCMainMenu::registerType<WOGMainMenu>()`), comme
`neops_r4` le fait pour `PSMainMenu`, puis ouvre le menu.

@@FILE executables/neowog_r4/main.cpp@@
