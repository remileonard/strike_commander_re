# Wings of Glory : le chargement dans libRealSpace (branche r4nkine)

Ce document livre la première étape du portage de Wings of Glory dans libRealSpace : **lire les fichiers du jeu**.
Un nouvel exécutable, `neowog_r4`, suit le modèle de `neops_r4` et `neosc_r4` : R4nkine fait le rendu, `r4game`
fournit l'écran, le VGA, le chargeur et l'horloge. Il monte les archives du jeu et vérifie les fichiers principaux.
Aucun écran du jeu n'est encore porté.

Règle suivie : le code existant n'est modifié que pour rendre des fonctions virtuelles ; le reste est dans de
nouvelles classes. Les fichiers sont rangés sous leur chemin d'origine dans `tools/wog_ref/librealspace/`, à copier
par-dessus la branche r4nkine de libRealSpace.

## 1. Les archives du jeu

| Archive | Sorte | Programme qui la lit | Contenu |
|---|---|---|---|
| `WOGDATA1.TRE` | TRE, noms en clair | `WINGS_OF.EXE` | 388 fichiers : déroulement, conversations, polices, missions, objets, palettes, sons |
| `WOGDATA2.TRE` | TRE, noms en clair | `WINGS_OF.EXE` | 1 fichier : `NOISE\CDCONVNS.PAK` (voix des conversations) |
| `WOGDATA3.TRE` | TRE, noms en clair | `WINGS_OF.EXE` | 1 fichier : `MIDGAMES\MIDGAM01.PAK` |
| `WOGDAT3F.TRE` | TRE, noms en clair | `WINGS_OF.EXE` | 1 fichier : `MIDGAMES\MIDGAM1F.PAK` (version française) |
| `WOGDAT3G.TRE` | TRE, noms en clair | `WINGS_OF.EXE` | 1 fichier : `MIDGAMES\MIDGAM1G.PAK` (version allemande) |
| `FLIGHTHD.TRE` | XTRE, noms hachés | `GLORY.EXE` | 260 fichiers : objets, terrains `MAP.PAK` et `MAP2.PAK`, textures `TXMPACK.PAK`… |
| `FLIGHTCD.TRE` | XTRE, noms hachés | `GLORY.EXE` | 140 fichiers : missions, renseignements… |

Un fichier présent à la fois dans une archive XTRE et dans `WOGDATA1.TRE` y est identique, octet pour octet
(208 fichiers de `FLIGHTHD.TRE`, 118 de `FLIGHTCD.TRE`) : l'ordre de recherche ne change pas le résultat. Les fichiers
qu'on ne trouve que dans les archives XTRE sont, entre autres, `TERRAIN\MAP.PAK`, `TERRAIN\MAP2.PAK`,
`TXM\TXMPACK.PAK` et `TXM\CRATER.TXM`.

Le fichier `WG.CFG` du jeu (liste des archives, `analysis/wings/README.md` § 3.1 et § 7.1) n'est pas lu : la liste est
écrite dans `neowog_r4`.

## 2. Ce qui change

| Fichier | État | Rôle |
|---|---|---|
| `src/realspace/XTreArchive.h` | nouveau | archive XTRE : en-tête, recherche du jeu dans l'index, listes de collisions, décompression LZW et LZ77 |
| `src/realspace/XTreArchive.cpp` | nouveau | idem |
| `src/wings_of_glory/WOGAssetManager.h` | nouveau | dérive d'`AssetManager` : monte les archives XTRE à côté des TRE |
| `src/wings_of_glory/WOGAssetManager.cpp` | nouveau | idem |
| `src/wings_of_glory/CMakeLists.txt` | nouveau | bibliothèque `wings_of_glory` (comme `pacific_strike`) |
| `src/executables/neowog_r4/main.cpp` | nouveau | l'exécutable |
| `src/executables/neowog_r4/CMakeLists.txt` | nouveau | idem |
| `src/realspace/AssetManager.h` | modifié | `init(liste)`, `GetEntryByName` et le destructeur deviennent virtuels |
| `CMakeLists.txt` | modifié | `add_subdirectory` de `src/wings_of_glory` et de `src/executables/neowog_r4` |

## 3. Essai sur les archives du jeu : `wog_load_test`

```bash
sh tools/wog_ref/build.sh <libRealSpace, branche r4nkine> <r4nkine/include> <sortie>
python3 tools/xtre_extract.py <archives>/FLIGHTHD.TRE --noms <archives>/WOGDATA1.TRE --extraire <réf>/FLIGHTHD
python3 tools/xtre_extract.py <archives>/FLIGHTCD.TRE --noms <archives>/WOGDATA1.TRE --extraire <réf>/FLIGHTCD
<sortie>/wog_load_test <dossier des 7 archives> <réf>
```

L'essai monte les 7 archives avec `WOGAssetManager`, puis :

1. cherche chaque hachage de l'index des deux archives XTRE par la recherche en arbre du jeu ;
2. compare chaque fichier à celui que sort `tools/xtre_extract.py` (déjà vérifié sur ces archives : chaque fichier
   décompressé a exactement la taille annoncée). Les fichiers nommés sont cherchés par leur nom dans l'archive XTRE
   et par `AssetManager::GetEntryByName`, les autres par leur hachage ;
3. retrouve par leur nom les 10 missions des listes de collisions de `FLIGHTCD.TRE` ;
4. retrouve par son nom chaque fichier des archives à noms en clair.

Résultat :

@@RESULT@@

`build.sh` vérifie aussi que `neowog_r4/main.cpp` se compile avec les en-têtes de `r4game` et de R4nkine.

## 4. Une correction : les listes de collisions existent

`analysis/wings/README.md` § 7.2 disait qu'aucune des deux archives n'avait de liste de collisions ; c'est faux.
`FLIGHTCD.TRE` en a 5, de 2 noms chacune : ce sont les 10 fichiers que `xtre_extract.py` rangeait dans
`SANS_HACHAGE/`.

| Liste (position dans l'archive) | Noms |
|---|---|
| 2064 | `MISN-40.IFF`, `MISN-38.IFF` |
| 2136 | `MISN-21.IFF`, `MISN-19.IFF` |
| 2208 | `MISN-29.IFF`, `MISN-31.IFF` |
| 2280 | `MISN-20.IFF`, `MISN-18.IFF` |
| 2352 | `MISN-30.IFF`, `MISN-28.IFF` |

(noms complets : `..\..\DATA\MISSIONS\MISN-nn.IFF`.) Chaque nom est écrit ainsi : un octet de longueur (31), le nom,
puis la position de l'enregistrement du fichier sur 4 octets. Les listes se suivent entre la fin de l'index des
hachages (2064) et la table des fichiers (2424). Le nombre de noms d'une liste n'est écrit nulle part : `XTreArchive`
lit une liste jusqu'au premier nom d'un autre hachage. C'est une règle tirée des données ; la lecture de ces listes
dans `GLORY.EXE` n'a pas été relue.

## 5. Code : `AssetManager.h`

Seule modification du code existant : trois fonctions deviennent virtuelles, pour que `WOGAssetManager` les
redéfinisse. `AssetManager.cpp` ne change pas.

@@BLOCK realspace/AssetManager.h|    // Virtuelles pour|    virtual void init(std::vector<std::string> nameIds);@@

## 6. Code : `XTreArchive`

Format (`analysis/wings/README.md` § 7.2 et § 7.3) :

- **En-tête :** 24 octets.
- **Index des hachages :** des cases de 8 octets, rangées en arbre binaire.
- **Table des fichiers :** des enregistrements de 8 octets. Chacun donne la position du fichier, sa taille
  décompressée sur les 30 bits bas et le mode de stockage dans les 2 bits hauts :
  - 0 : en clair ;
  - 2 : LZW ;
  - 3 : LZ77.
- **Décompression :** un fichier est décompressé à la première demande, puis gardé. L'archive libère les entrées et
  les données qu'elle a produites.

@@FILE realspace/XTreArchive.h@@

@@FILE realspace/XTreArchive.cpp@@

## 7. Code : `WOGAssetManager`

`init` reconnaît les archives XTRE à leur en-tête et laisse les autres à `AssetManager::init`. `GetEntryByName`
cherche d'abord dans les archives à noms en clair (la table `treEntries` d'`AssetManager`), puis, en majuscules, dans
les archives XTRE dans l'ordre de la liste.

@@FILE wings_of_glory/WOGAssetManager.h@@

@@FILE wings_of_glory/WOGAssetManager.cpp@@

## 8. Code : `neowog_r4`

Même suite que `neops_r4` :

1. configuration, horloge `R4Timer` ;
2. rendu `R4Renderer`, écran `R4Screen`, VGA `R4VGA`, chargeur `R4Loader` ;
3. `WOGAssetManager`, mis en place après le chargeur, dont `AssetManager` garde une référence dès sa construction ;
4. moteur de jeu.

Le chargement monte les 7 archives et règle les chemins. Les noms de fichiers d'options et d'images sont ceux de
`WINGS_OF.EXE` : `WWIOPTS.IFF`, `WWISHPS.PAK` et `WWIPALS.PAK`, et non `OPTIONS.IFF`, `OPTSHPS.PAK` et
`OPTPALS.PAK`. Le chargement vérifie aussi 11 fichiers, un par sorte de données, puis initialise la musique et les
polices. Aucune activité n'est encore ajoutée : le programme s'arrête une fois le chargement fini.

Les archives vont dans `assets/`, comme `PACIFIC.DAT` pour `neops_r4`.

@@FILE executables/neowog_r4/main.cpp@@

@@FILE executables/neowog_r4/CMakeLists.txt@@

`src/wings_of_glory/CMakeLists.txt` est celui de `pacific_strike`, avec le nom de la bibliothèque changé.

## 9. Suite possible

- **Premier écran.** La visionneuse d'objets de Strike Commander (`SCObjectViewer`) ne convient pas telle quelle :
  le `GAMEFLOW\OBJVIEW.PAK` de Wings of Glory a 12 entrées, d'autres tailles que celui de Strike Commander, et il
  faut le lire dans `WINGS_OF.EXE`.
- **Vol.** Il demande :
  - le terrain `MAP2.PAK`, une grille plate de 360 × 360 cases à classes et textures (README § 7.5 à § 7.7) ;
  - les missions `MISSIONS\MISN-n.IFF` (README § 8).
