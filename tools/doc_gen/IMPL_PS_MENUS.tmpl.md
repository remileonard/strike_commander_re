# Pacific Strike : les menus dans libRealSpace

Ce document livre le portage du menu principal de Pacific Strike et des écrans qu'il ouvre. Le comportement du jeu
est décrit dans `PACIFIC_MENU.md` ; ici, le code de libRealSpace, fonction par fonction.

Les fichiers modifiés sont rangés sous leur chemin d'origine dans `tools/ps_midgame_ref/librealspace/src/`, avec ceux
de l'introduction et des fins (`IMPL_PS_MIDGAMES.md`) : c'est la même arborescence, à copier par-dessus libRealSpace.
`tools/ps_midgame_ref/build.sh` compile toute la bibliothèque avec ces fichiers, puis les deux essais.

Les noms de fonctions de `PACIFIC.EXE` cités dans les commentaires du code sont ceux proposés dans `PACIFIC_MENU.md`
§ 10 ; ils ne sont pas encore appliqués dans `known_functions.json`.

## 1. Fichiers

| Fichier | État | Rôle |
|---|---|---|
| `src/pacific_strike/PSMainMenu.h` | nouveau | menu principal, dérive de `SCMainMenu` |
| `src/pacific_strike/PSMainMenu.cpp` | nouveau | idem |
| `src/pacific_strike/PSRegister.h` | nouveau | plaque d'identité, dérive de `SCRegister` |
| `src/pacific_strike/PSRegister.cpp` | nouveau | idem |
| `src/pacific_strike/PSInstantAction.h` | nouveau | Instant Action : panneaux, cibles, avion |
| `src/pacific_strike/PSInstantAction.cpp` | nouveau | idem |
| `src/pacific_strike/PSMenuKeys.h` | nouveau | touches de raccourci des boutons |
| `src/pacific_strike/PSMenuKeys.cpp` | nouveau | idem |
| `src/pacific_strike/PSGameFlow.h` | modifié | `playIntro` retiré (l'introduction passe au menu) |
| `src/pacific_strike/PSGameFlow.cpp` | modifié | idem |
| `src/executables/ps/main.cpp` | modifié | lance `PSMainMenu` au lieu du déroulement |
| `src/realspace/RSFontManager.cpp` | modifié | `GetFont` charge une police absente de la liste |
| `src/strike_commander/SCMainMenu.h` | modifié | quatre méthodes rendues accessibles et redéfinissables |
| `src/strike_commander/SCCredit.h` | modifié | `play_music`, `show_score` |
| `src/strike_commander/SCCredit.cpp` | modifié | `begin`, `enterScore` |
| `src/strike_commander/SCObjectViewer.h` | modifié | `music_bank`, `music_track` |
| `src/strike_commander/SCObjectViewer.cpp` | modifié | `focus` |

`CMakeLists.txt` de `pacific_strike` prend tous les `.cpp` du dossier : il n'y a rien à y ajouter.

## 2. Ce qui est porté

| Écran | Porté | Pas encore porté |
|---|---|---|
| menu principal | fond, panneau, palette, police, six boutons et leurs touches, boutons Continue Game et Load Game selon les fichiers présents, introduction avant le premier affichage, retour à l'introduction après 2 000 tops (33 s) sans choix, morceau 6 | attente sur le fond seul (`sub_5EE45`) ; contrôle du contenu de `gensave.tmp` |
| Start New Game | état de la partie remis à zéro, plaque d'identité (3 champs, règles de saisie, grade), puis `PSGameFlow` | `sub_CC810` appelée à la fin de la plaque |
| Continue Game | bouton | chargement : format des sauvegardes non lu |
| Load Game | bouton | sélecteur `SaveLoad_ChooseFile_DEEAD` et chargement |
| Instant Action | trois panneaux, choix des cibles, choix de l'avion, vol de la mission | écran de préparation `MissionEdit_Run_DB462` ; réécriture de la mission avec l'avion choisi (`Gameflow_WriteInstantMission_CAEBB`, `sub_DC99A`) : la mission `INST-*.IFF` est volée telle quelle |
| View Objects | `SCObjectViewer` avec le morceau 7 : les boutons de `OBJVIEW.PAK` sont aux mêmes positions que dans Strike Commander | décor `OBJWORLD.IFF` et nom de l'objet (police de l'entrée 9) |
| Display Credits | morceau 5, `SCCredit` sur `MIDGAMES\CREDITS.IFF`, sans écran de score | fond gris `Screen_GrayBackdrop_60DA5` |

## 3. Essai : `ps_menu_test`

```bash
sh tools/ps_midgame_ref/build.sh <dossier libRealSpace> <dossier de sortie>
# dossier de l'essai : PACIFIC.DAT et assets/PS_*.IFF
xvfb-run -a -s "-screen 0 1024x768x24" <sortie>/ps_menu_test <dossier de l'essai> <dossier des images>
```

L'essai ouvre une fenêtre SDL sous Xvfb, déroule les activités image par image comme `GameEngine::run`, envoie les
touches avec xdotool et enregistre l'écran de chaque étape. Résultat sur PACIFIC.DAT : 18 vérifications, 0 erreur.

@@RESULTS@@

| Menu principal (sans sauvegarde) | Plaque après SMITH, JOHN7 (le 7 refusé), ACE |
|---|---|
| ![](images/ps_lrs_menu.png) | ![](images/ps_lrs_plaque.png) |

| Instant Action | Choix des cibles | Choix de l'avion |
|---|---|---|
| ![](images/ps_lrs_ia_panneaux.png) | ![](images/ps_lrs_ia_cibles.png) | ![](images/ps_lrs_ia_avion.png) |

## 4. Classes existantes modifiées

### 4.1 `RSFontManager::GetFont`

`RSFontManager::init` ne charge qu'une liste de polices de Strike Commander ; `MMSML.SHP` et `TAGFONT.SHP` n'y sont
pas, et `GetFont` rendait alors un pointeur nul (en ajoutant une entrée vide à la table). La police absente est
maintenant lue dans les données à la première demande, de la même façon que `init`, puis gardée.

@@FUNC realspace/RSFontManager.cpp|RSFont* RSFontManager::GetFont(@@

### 4.2 `SCMainMenu`

`OnViewObject`, `OnLoadGame`, `OnContinue` et `findLatestSave` étaient privées : elles passent en `protected`, et les
trois premières deviennent virtuelles, pour que `PSMainMenu` les redéfinisse. Le fichier `.cpp` ne change pas.

@@BLOCK strike_commander/SCMainMenu.h|protected:|SCState &GameState = SCState::getInstance();@@

### 4.3 `SCCredit`

Deux réglages : `play_music` (le menu de Pacific Strike demande lui-même le morceau 5 avant le générique) et
`show_score` (le générique de `PACIFIC.EXE` ne cite aucune chaîne de score). Les deux valent vrai par défaut : Strike
Commander ne change pas.

@@BLOCK strike_commander/SCCredit.h|    bool the_end_only|    bool show_score{ true };@@

@@FUNC strike_commander/SCCredit.cpp|void SCCredit::begin(void) {@@

@@FUNC strike_commander/SCCredit.cpp|void SCCredit::enterScore(void) {@@

### 4.4 `SCObjectViewer`

Musique de la visionneuse réglable ; par défaut banque 0, morceau 25, comme avant.

@@BLOCK strike_commander/SCObjectViewer.h|    float zoomFactor;|    uint32_t music_track{ 25 };@@

@@FUNC strike_commander/SCObjectViewer.cpp|void SCObjectViewer::focus(void) {@@

### 4.5 `PSGameFlow` et `main.cpp`

Dans le jeu, l'introduction est jouée par le menu principal (`MainMenu_Run_C9750`), pas par le déroulement :
`PSGameFlow::playIntro` (`IMPL_PS_MIDGAMES.md`) devient `PSMainMenu::playIntro`, sans autre changement, et
disparaît de `PSGameFlow`. `main` crée le menu au lieu du déroulement.

@@FUNC executables/ps/main.cpp|int main(@@

## 5. Nouvelles classes

### 5.1 `PSMenuKeys`

Chaque bouton du jeu porte le code clavier de sa touche. Une action de clavier est créée par touche, au-dessus de
`InputAction::CUSTOM_ACTION_START`, liée une seule fois même si plusieurs menus la demandent.

@@FILE pacific_strike/PSMenuKeys.h@@

@@FILE pacific_strike/PSMenuKeys.cpp@@

### 5.2 `PSMainMenu`

Dérive de `SCMainMenu`. `runFrame` met en file l'introduction au premier passage, puis la fait jouer activité par
activité (comme `SCGameFlow` avec `pending_activities`) ; ensuite il traite les boutons et les touches et dessine le
menu. À chaque retour au menu (`focus`), les fichiers de sauvegarde sont recherchés de nouveau et le délai repart,
comme quand `MainMenu_DispatchChoice_6140D` rappelle `MainMenu_Run_C9750`. `unFocus` n'arrête pas la musique : le
générique garde le morceau 5 demandé par le menu.

@@FILE pacific_strike/PSMainMenu.h@@

@@FILE pacific_strike/PSMainMenu.cpp@@

### 5.3 `PSRegister`

Dérive de `SCRegister` (plaque de Strike Commander) ; il en garde l'état de la partie (`player_name`,
`player_firstname`, `player_callsign`) et remplace l'écran et la saisie. Les lettres arrivent par la saisie de texte
de `InputActionSystem`, Retour arrière, Tab et Entrée par ses touches spéciales.

@@FILE pacific_strike/PSRegister.h@@

@@FILE pacific_strike/PSRegister.cpp@@

### 5.4 `PSInstantAction`

Une activité pour les trois écrans d'Instant Action. Les boutons sont tenus par la classe (et non par
`IActivity::buttons`) pour leurs touches et pour les images attachées aux boutons du choix des cibles.

@@FILE pacific_strike/PSInstantAction.h@@

@@FILE pacific_strike/PSInstantAction.cpp@@

## 6. Écarts connus avec le jeu

- **Tab et Entrée sur la plaque :** le jeu agit au relâchement de la touche, libRealSpace à l'appui (les touches
  spéciales de `InputActionSystem` n'arrivent qu'à l'appui).
- **Hauteur des textes :** `FrameBuffer::printText` pose le texte comme les autres menus portés depuis OPTEST
  (`SCTrainingMenu`) ; le placement vertical exact du moteur de texte du jeu n'a pas été lu.
- **Choix des cibles :** les images 1 et 2 de l'entrée 139 sont montrées pendant l'appui sur le bouton ; leur moment
  d'affichage dans le jeu n'a pas été lu.
- **Choix de l'avion :** une flèche désactivée n'est pas dessinée ; dans le jeu, la flèche passe par la méthode de
  désactivation du bouton, dont l'effet à l'écran n'a pas été lu. Le fond du menu est redessiné sous le panneau.
- **Visionneuse :** `SCObjectViewer` dessine le plan de l'entrée 8 de `OBJVIEW.PAK` ; la visionneuse de Pacific Strike
  charge `OBJWORLD.IFF` et ne charge pas l'entrée 8 (`ObjectViewer_Construct_CE943`).
- **Code existant non reformaté :** dans `SCObjectViewer.cpp` et `RSFontManager.cpp`, quelques lignes anciennes ne
  suivent pas les règles de style (blocs sur une ligne, `if` sans accolade) ; elles sont laissées telles quelles.
