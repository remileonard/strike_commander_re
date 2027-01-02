# Pacific Strike (PACIFIC.EXE) — déroulement et conversations

Rédigé le 2026-11-05. Version illustrée : `PACIFIC_GAMEFLOW_CONV.html` (images dans `images/`, `tools/ps_doc_images.py`). Exécutable `PACIFIC.EXE` (1 001 792 octets) et données `PACIFIC.DAT` fournis par Rémi.
Ni l'un ni l'autre n'est dans le dépôt. Les nombres sont en décimal ; les commandes sont désignées par leur nom
(noms de Strike Commander, `GAMEFLOW_SYSTEM.md` § 5.2 et `CONV_SYSTEM.md` § 2, quand la commande fait la même
chose ; sinon nom proposé, marqué \*).

## 1. L'exécutable et les données

- **Un seul exécutable** pour le vol et le hors-vol (Strike Commander en a deux : `STRIKE.EXE` et `OPTEST.EXE`).
  Même compilateur (Borland C++ 1991) et mêmes overlays VROOMM : image de 551 680 octets, en-tête `FBOV` juste
  après.
- Listing reconstruit par `tools/vroomm_listing.py` (pas de base IDA) : `source/pacific.asm`, 588 segments dont
  176 overlays, 6 069 fonctions. Outils : `--exe pacific`.
- Noms repris par `tools/match_functions.py --write` : 1 077 fonctions identiques à celles de `STRIKE.EXE`
  (`strike_matches.json`), puis 423 à celles d'`OPTEST.EXE` (`optest_matches.json`) ; 1 138 entrées au total.
  Elles commencent par « Reprise de » : à revérifier dans Pacific Strike.
- `PACIFIC.DAT` est une archive TRE au même format que `BIGTRE.TRE` (`tools/tre_extract.py`) : 600 fichiers,
  dont `GAMEFLOW\GAMEFLOW.IFF`, `OPTIONS.IFF`, `CONV.PAK`, `CONVDATA.IFF`, `CONVSHPS.PAK`, `CONVPALS.PAK`.

## 2. Variables et drapeaux

Les scripts (déroulement et conversations) désignent par un même numéro sur 2 octets soit une variable, soit un
drapeau. Les quatre fonctions d'accès, pas encore nommées, sont dans seg126 :

| Fonction (proposée) | Rôle |
|---|---|
| `GameVar_Get_56414` | numéro < 256 : rend la variable (mot) ; numéro ≥ 256 : rend 1 si le bit (numéro − 256) est posé, sinon 0 |
| `GameVar_SetFlag_5646D` | variable = 1, ou bit posé |
| `GameVar_ClearFlag_56520` | variable = 0, ou bit effacé |
| `GameVar_Set_564BB` | (numéro, valeur) : variable = valeur ; pour un bit, posé si valeur ≠ 0 |

Preuve (`GameVar_Get_56414`) : `cmp si, 0FFh / jbe` → `shl ax, 1` et lecture du mot dans le tableau
`word_7D00A` ; sinon `sub si, 100h`, `shr ax, 3` (octet) et `and ax, 7` (bit) dans le tableau `word_7D00E`.

Dans les données, les drapeaux vont de 74 à 6 969. Variables vues dans le code : 81 et 86 (posées par
`SET_VARIABLE`\*), 82 et 83 (mois et année, § 3.3), 130 (mission mise de côté, § 3.3).

### 2.1 Une seule table pour le déroulement, les conversations et les missions

Les scripts de mission (`PROG`) lisent et écrivent **la même table** que le déroulement et les conversations.
L'interpréteur des scripts de mission (`Expr_VM_Interpreter_51F24`, seg125, à la place qu'occupe
`Expr_VM_Interpreter_51106` dans STRIKE.EXE, juste après `Expr_VM_PopValue_51EB4`, mêmes instructions) appelle
`GameVar_Get_56414` et `GameVar_Set_564BB` pour toutes les instructions de drapeau (`OP_MOVE_FLAG_TO_WORK_REGISTER`,
`OP_SET_FLAG_TO_TRUE`, `OP_SET_FLAG_TO_FALSE`, `OP_ADD_1_TO_FLAG`, `OP_TEST_FLAG`… : 22 instructions). Dans Strike
Commander, ces instructions travaillent sur le chunk `FLAG` de la mission (`MISSION_SCRIPT_OPCODES.md`), et la
mission ne transmet au déroulement que les 8 valeurs `STAT` de `misn2op.iff`.

- **Encodage** : une instruction de drapeau occupe 4 octets : instruction, numéro (2 octets, bas puis haut), puis
  l'octet 5 (vérifié : `cmp byte ptr es:[bx], 5`, sinon erreur). Les autres instructions gardent l'encodage de
  Strike Commander (instruction, argument, puis 9 et un argument de plus). Les 64 fichiers de `MISSIONS` se lisent
  ainsi sans erreur de séparateur.
- **Le chunk `FLAG` des 51 fichiers de mission (`*-M*.IFF`) est vide (0 octet).**

Ce que les données montrent (numéros écrits par les `PROG` des missions, lus ailleurs) :

| Numéros | Écrits par | Lus par |
|---|---|---|
| 401 à 431 | une mission chacun : 401 = `PRLH-M1`, 402 = `PRLH-M2` … 431 = `IJOK-M4` | les conversations (`IF_FLAG`\*) ; `SET_DATE`\* (drapeaux 401 à 400 + mission courante) ; le déroulement pour 406 |
| 432 | les missions de fin de campagne (`*-ML`) | ces mêmes missions |
| 433, 434 | `LOSE-M1A` à `LOSE-M1C`, `LOSE-M2A` à `LOSE-M2C` | les conversations ; 433 par le déroulement |
| 435, 436 | `ENDG-M1`, `ENDG-M2` | 435 par le déroulement |
| 440 à 458 | quelques missions | les conversations |
| variables 170 à 182 | toutes les missions | les conversations (170, 173 à 176) ; `SET_DATE`\* (soustraites) |
| variables 185 à 194 | toutes les missions | le déroulement (185) ; `SET_DATE`\* (ajoutées deux fois) |
| variable 31 | toutes les missions | le déroulement (`IF_NOT_FLAG`) |
| variable 195, 201, drapeau 500 | les missions | les conversations |

Dans le sens inverse, le déroulement pose des numéros que les missions lisent (variable 187) et que les conversations
lisent (74 à 79, 440, 2 158 à 2 160, 2 210).

Exemple, `PRLH-M1` : au début, `OP_SET_FLAG_TO_FALSE 401` ; plus loin :

```
OP_TEST_FLAG 1
OP_BRANCH_IF_NOT_EQUAL 90
OP_TEST_FLAG 195
OP_BRANCH_IF_EQUAL 90
OP_SET_FLAG_TO_TRUE 401
OP_SET_LABEL 90
```

Le drapeau 401 est posé si la variable 1 vaut 1 et la variable 195 ne vaut pas 1 ; les conversations qui suivent la
mission testent ce drapeau. Dans `CRLS-M1`, les programmes 46 à 49 mettent une des variables 173 à 176 à 2, retirent
1 à la variable 31 et ajoutent 1 à la variable 200 ; le rôle de ces variables n'est pas établi.

## 3. Déroulement (`GAMEFLOW.IFF`)

### 3.1 Structure du fichier

`FORM GAME` → 41 `FORM MISS` (`INFO`, `EFCT`, `FORM SCEN`*) ; `FORM SCEN` → `INFO`, `FORM SPRT`*, **`TUNE`**
(1 octet, nouveau, 170 scènes) ; `FORM SPRT` → `INFO`, `EFCT`, `REQU`. `FORM MLST` (`DATA`, `PRTL`) existe
toujours. `WRLD`, `LOAD`, `WNGS` et `STAT` ne sont pas dans le fichier.

Lecture des chunks : une fonction pas encore nommée (`sub_C73DD`, ovr359, proposé `Gameflow_LoadScene_C73DD`)
lit `SCEN`, `SPRT`, `REQU` et `EFCT` (`push large 55514552h` = « REQU », `push large 54434645h` = « EFCT »).

### 3.2 Conditions `REQU`

Suite de conditions de **3 octets** : 1 octet de condition, puis le numéro de drapeau sur 2 octets (bas, puis
haut). Strike Commander : 2 octets. Les 2 597 chunks des données se lisent sans reste ; seules les conditions
`REQUIRE_NOT_SET` (2 393) et `REQUIRE_SET` (4 447) y figurent.

### 3.3 Scripts `EFCT`

Interpréteur : une fonction pas encore nommée (`sub_604D4`, seg143), proposé **`Gameflow_RunScript_604D4`**,
l'équivalent de `Gameflow_RunScriptPairs_36CF` d'OPTEST. Même boucle et mêmes blocs conditionnels (`ELSE` 30,
`ENDIF` 31, `OR_GROUP` 33 lu avant la table). Table de 42 commandes (`cmp bx, 29h / jbe` puis
`jmp cs:off_60C85[bx]`).

**Longueur.** La commande lit toujours 3 octets : `[script+i]` (commande), `[script+i+1]` (`var_A`),
`[script+i+2]` (`var_B`), et le mot `var_A | var_B << 8` (`shl dx, 8 / add ax, dx` → `di`). Le pas est de 2
octets, **3 pour les commandes 0, 6, 7, 9, 10, 35 et 36** (`inc [bp+var_8]` en `loc_60AF9`, puis
`add [bp+var_8], 2`), y compris quand elles sont sautées (`cmp [bp+var_9], 6` … `24h` → `loc_60AF9`). Les
3 379 scripts des données se lisent avec cette règle sans reste.

| Valeur | Nom | Octets d'argument | Effet constaté dans le code |
|---|---|---|---|
| 0 | `PLAY_CONV` | 2 (mot) | conversation n (`Gameflow_PlayConversation_C781E`, puis `Conv_PlayScript_C2ED0`) ; `[partie+1248]` = 1 |
| 1 | `PLAY_SCENE` | 1 | scène `[partie+1265]` = n ; **arrêt du script** (`[bp+var_3]` = 1) ; `[partie+1248]` = 1 |
| 2 | `PLAY_ENDING`\* | 1 | `Gameflow_PlayEndingOrFuneral_C798D` : n de 1 à 5 → texte de fin `ENDTEXTn.IFF` (`Gameflow_PlayEndText_E3517`) ; autre n → cinématique `FUNERAL.PAK` (`Gameflow_PlayFuneral_E4EBB`) ; données : 0 (après la conversation de la mort du joueur), 1, 2, 4, 5 |
| 3 | `FLY_MISSION_NOW` | 1 | mission `[partie+1262]` = n, `[partie+1254]` = 1 |
| 4 | `NOP_4` | 1 | rien |
| 5 | `CAMPAIGN_RESULT`\* | 1 | résultat d'une phase de la campagne, puis nombre de phases gagnées, voir § 3.7 ; argument non lu |
| 6 | `SET_FLAG` | 2 (mot) | `GameVar_SetFlag_5646D`(n) |
| 7 | `CLEAR_FLAG` | 2 (mot) | `GameVar_ClearFlag_56520`(n) |
| 8 | `PLAY_SHOT` | 1 | `Gameflow_PlayShot_C7A2C` : `OPTIONS.IFF`, chunks `ESTB`, `SHOT`, `TUNE`, `SHPS`, `PALS` |
| 9 | `IF_NOT_FLAG` | 2 (mot) | test : réussit si `GameVar_Get_56414`(n) = 0 |
| 10 | `IF_FLAG` | 2 (mot) | test : réussit si `GameVar_Get_56414`(n) ≠ 0 |
| 11 | `RETURN_TO_MENU`\* | 1 | `[partie+1254]` = 0, arrêt du script, `[partie+1248]` = 1 (`NOP_11` dans SC) |
| 12 | `SELECT_MISSION` | 1 | mission `[partie+1262]` = n |
| 13 | `SET_NEXT_MISSION` | 1 | `[partie+1264]` = n |
| 14 | `START_FLIGHT` | 1 | `[partie+1254]` = 1 |
| 15 | `GOTO_NEXT_MISSION` | 1 | `[partie+1254]` = 2 et **arrêt du script** |
| 16 | `SAVE_GAME` | 1 | choix d'un nom (`SaveLoad_ChooseSaveName_DEF72`), puis sauvegarde (`Campaign_Save_CD720`, § 3.9) |
| 17 | `LOAD_GAME` | 1 | choix d'un fichier (`SaveLoad_ChooseFile_DEEAD`) ; s'il est donné, `[partie+1254]` = 3 (§ 3.9) |
| 18 | `TRAVEL`\* | 1 | `Gameflow_Travel_D3E8B` : morceau 8 ; départ (`DEPART.PAK`, lieu `PLAC`[variable 86] et date `DATE`[variable 82], jour variable 81, année variable 83, chunks de `STRING.IFF`) ; carte n (`MAPDATA.IFF` : `FORM MAPS` d'`INFO` n, `LABL`, `LINE` ; `MIDMAP.PAK`, police `MAPFONT`) ; arrivée (`ARRIVE.PAK`) |
| 19 | `LOOK_AT_KILLBOARD` | 1 | `Gameflow_KillBoard_D47D0` : tableau des victoires (§ 3.5) |
| 20 | `IF_MISSION_ACCEPTED` | 1 | test : réussit si `[partie+1630]` ≠ 0 |
| 21 | `IF_MISSION_REFUSED` | 1 | test : réussit si `[partie+1630]` = 0 |
| 22 | `LAUNCH_MISSION`\* | 1 | `Gameflow_LaunchMission_CAD9D` : chunk `FPLN` de `STRING.IFF` (fichiers d'avion) ; avion du joueur choisi par les drapeaux 2 100 à 2 106, 2 200, 2 201 (`Gameflow_ChooseAircraft_CAAF2`) ; mission réécrite dans `instant` ou `test` (`Gameflow_WriteInstantMission_CAEBB` : `MISN`, `CAST`, `CAMP`, `PROG`, `PART`, `TEAM`, `PLAY`, `LOAD`) ; `[partie+1254]` = 1 ; cinématique du pont (`sub_D9A80` : `BACKGRND`, `ELEVATOR`, image de l'avion). Argument non lu |
| 23 | `MEDIT_SCREEN`\* | 1 | `Gameflow_MeditScreen_E3D9D` : préparation de la mission, trois patrouilles à régler devant la carte (§ 3.8) |
| 24 | `SET_MUSIC_MOOD` | 1 | `[partie+1255]` = n, puis `Music_SetPendingTune_5ED30`(n) |
| 25 | `SET_SCENE`\* | 1 | scène `[partie+1265]` = n, **sans** arrêt du script (`LOOK_AT_LEDGER` dans SC) |
| 26 | `SHOW_KILL_MARKS` | 1 | si `[partie+1259]` ≠ 0 et `[partie+1261]` ≠ 2 : `Gameflow_EmptyKillMarks_CA3D2`, fonction vide (`mov ax, [bp+arg_0] / retf`) |
| 27, 28 | — | — | erreur (`push 0DA18h` / `sub_1DDFE`) : `REMOVE_PILOT` et `IF_TRUE` n'existent plus |
| 29 | `SHOW_DOSSIER`\* | 1 | `Gameflow_ShowDossier_D3F00` : dossier du pilote n (1 à 8), voir § 3.6 ; dans les données, chaque sprite pose un drapeau de 2 180 à 2 187 puis ouvre la page 1 à 8 |
| 30, 31 | `ELSE`, `ENDIF` | 1 | traités avant la table |
| 32 | `IF_MISSION_SUCCESS` | 1 | test : réussit si l'octet `[partie+1266+n]` = 1 |
| 33 | — | — | erreur dans la table ; `OR_GROUP` est traité avant |
| 34 | `APPLY_CHANGE` | 1 | `Gameflow_ApplyChange_CA290` : chunks `STAT`, `CHNG`, `INFO` du fichier dont le chemin est en `[partie+1008]` ; absente des données |
| 35 | `SET_VARIABLE`\* | 2 (deux octets) | `GameVar_Set_564BB`(a, b) : variable a = b |
| 36 | `SET_DATE`\* | 2 (deux octets) | date à partir du mois a et de l'année b (§ 3.4) |
| 37 | `ADVANCE_MONTHS`\* | 1 | date + n mois (§ 3.4) |
| 38 | `SET_BYTE_1382`\* | 1 | `[partie+1382]` = n ; rôle non établi |
| 39 | — | — | erreur |
| 40 | `SAVE_MISSION_INDEX`\* | 1 | variable 130 = `[partie+1263]` |
| 41 | `RESTORE_MISSION_INDEX`\* | 1 | `[partie+1263]` = variable 130 |

Tests comptés pendant un saut (pour les `ENDIF` imbriqués) : 9, 10, 20, 21, 22, 28, 32 (même liste qu'OPTEST
sans 35 ni 37).

### 3.4 La date (commandes 36 et 37)

Variable 82 = mois, variable 83 = année. Les données écrivent `SET_DATE` avec l'année sur 2 chiffres
(42 à 45, donc 1942 à 1945), le mois avant :

```
SET_VARIABLE 81 16
SET_DATE 1 42
```

`SET_DATE a b` (`loc_60AFF`) : un total t est formé de b × 12 + a, augmenté d'un compte tiré des drapeaux 401 à
400 + `[partie+1263]` (rang compté à partir de 0, 401 = rang 0 ; rang pair : + 2 si le drapeau n'est pas posé ; rang impair : − 1 s'il est posé), des
variables 170 à 182 (soustraites) et 185 à 194 (ajoutées deux fois) ; t est au moins la date courante + 1 mois
(`cmp [bp+var_12], di / jge`). Puis année = t ÷ 12 et mois = t − année × 12. `ADVANCE_MONTHS n`
(`loc_60BF1`) : t = année × 12 + mois + n, même découpage.

### 3.5 Le tableau des victoires (`LOOK_AT_KILLBOARD`)

`Gameflow_KillBoard_D47D0` (sources C : `Campaign::board`, `OV75FB.CPP`). Fond `OPTSHPS.PAK` entrée 59, palette `OPTPALS.PAK`
entrée 10, police `FONTS\BOARDFNT.SHP`, sans espace entre les lettres.

| Colonne | Position dans l'écran 320 × 200 |
|---|---|
| nom | x = 27, aligné à gauche |
| avions abattus | x = 203, aligné à droite |
| navires coulés | x = 247, aligné à droite |
| cibles au sol détruites | x = 287, aligné à droite |

- Première ligne à y = 57, une ligne tous les 12 pixels.
- Les 9 pilotes sont triés par total décroissant (avions + navires + sol) ; à égalité, l'ordre des pilotes est gardé.
- Un équipier est affiché si son état (variable 72 + n) vaut 0. Le joueur est toujours affiché, avec son indicatif, dont les
  dernières lettres sont retirées au-delà de 140 pixels.
- Sortie : clic sous y = 150 (texte « Return to Mess Hall ») ou Échap.

Dans libRealSpace : `PSKillBoardScene`, ouvert par `PSGameFlow::lookAtKillBoard` ; les compteurs sont ceux de `PSState::pilots`.

### 3.6 Le dossier d'un pilote (`SHOW_DOSSIER`)

`Gameflow_ShowDossier_D3F00` (sources C : `dossier`, `OV75F8.CPP`). Fond `OPTSHPS.PAK` entrée 76, photo entrée 76 + n (une
palette suit l'image dans l'entrée), palette `OPTPALS.PAK` entrée 16, police `FONTS\FOPTIONS.SHP`, 1 pixel entre les lettres.
Les textes sont dans l'entrée n − 1 de `DOSSIER.PAK` : trois lignes, puis le texte, terminé par « ~ ».

| Texte | Position dans l'écran 320 × 200 |
|---|---|
| nom | x = 171, y = 48 |
| grade | x = 171, y = 59 |
| indicatif | x = 171, y = 70 |
| texte | cadre de (117, 82) à (266, 187) |

- Le texte s'écrit une lettre par tick. Les deux caractères de fin de ligne descendent chacun de 5 pixels.
- Pendant la frappe, un appui de souris ou une touche affiche tout le texte.
- Texte complet : la page reste 2 000 ticks, ou jusqu'à un relâchement de souris ou une touche.

Dans libRealSpace : `PSDossierShot`, ouvert par `PSGameFlow::opShowDossier`. Écart voulu : le relâchement du clic ou de la
touche qui a affiché tout le texte ne ferme pas la page.

### 3.7 Le résultat de la campagne (`CAMPAIGN_RESULT`)

Commande 5, lue dans l'assembleur (`loc_606AC`, seg143) et dans les sources C (`OPTHANDL.CPP`), qui concordent. Elle
compare des variables et des drapeaux selon la mission courante. Une phase gagnée pose son drapeau, une phase perdue pose
2156.

| Mission courante | Phase gagnée si | Drapeau |
|---|---|---|
| 0 à 11 | le nombre de variables 170 à 176 à zéro ne dépasse pas : nombre de variables 186, 187, 188 et 191 à zéro, + drapeau 408, + 1 | 2220 |
| 12 à 17 | au moins 5 des 6 drapeaux 412 à 417 sont posés | 2221 |
| 18 à 19 | le drapeau 418 ou 419 est posé | 2222 |
| 20 à 23 | le drapeau 423 est posé | 2223 |
| 24 à 27 | le drapeau 424, 425 ou 426 est posé, et le drapeau 427 aussi | 2224 |

Ensuite, quelle que soit la mission, les drapeaux 2225 et 2226 sont effacés et les phases gagnées (2220 à 2224) sont
comptées :

| Phases gagnées | Drapeau posé | Suite dans le script de la mission 35 |
|---|---|---|
| 0 à 3 | 2225 | mission 36 |
| 4 | 2226 | mission 39 |
| 5 | aucun | mission 38 |

Avec 2156 posé et 2230 non posé, les scripts des missions 11, 17, 19, 23, 27 et 35 passent à la mission 31.

Dans libRealSpace : `PSGameFlow::opCampaignResult`.

### 3.8 La préparation d'une mission (`MEDIT_SCREEN`)

Commande 23, `Gameflow_MeditScreen_E3D9D`, lue dans les sources C (`OV7654.CPP`, `OV75AF.CPP`, `OV7607.CPP`). Les scripts
l'appellent dans les missions 1 à 33 et 35 (scène 2, sprite 14). L'écran montre la carte de la mission et une patrouille
à la fois. Il se quitte seulement par le bouton du bas (ou la touche Q), et seulement si le joueur a un avion ; sinon la
fenêtre « Player Not Allocated! » s'ouvre.

| Entrée de `GAMEFLOW\MEDIT.PAK` | Contenu |
|---|---|
| 0 | palette |
| 1 | fond, avec la fenêtre de la carte transparente |
| 2 | flèches − et +, normales et enfoncées |
| 3 | boutons larges, normaux et enfoncés |

| Réglage | Flèches visibles | Règle |
|---|---|---|
| patrouille | toujours | 3 patrouilles |
| avion | patrouille vide | types disponibles (drapeaux 2120 à 2126, 2200, 2201, 2231) et encore en réserve (variables 160 à 168) |
| nombre | toujours | 4 avions par patrouille, 6 en tout |
| mission | patrouille non vide | selon l'avion ; les missions avec roquettes demandent le drapeau 2118 |
| pilote | poste occupé et non verrouillé | pilotes dont la variable 73 à 80 vaut 0 |

Trois autres boutons sont construits puis cachés : revenir au plan accepté (17), tout vider (18), revenir au plan
d'origine (19). Aucun appel qui les montre n'a été vu dans ces sources pour l'écran de campagne.

**La carte** est celle de `NAVMAP.IFF` qui porte le nom du monde de la mission (`MIDWAY`, `TARAWA`…), et non celui du
terrain (`CORALSEA`, `MARSHALL`…). Elle est dessinée à (−50, −14), avec les zones des scènes actives : contour de
couleur 119, nom de couleur 230.

**Au départ**, le plan accepté remplace la dotation du fichier de mission. La patrouille du joueur passe en premier ;
les autres suivent dans l'ordre. Pour les 12 derniers objets : avion de `FPLN`, emport de `WEAP` suivi d'un suffixe.

| Mission | Suffixe |
|---|---|
| Escort | E |
| Light Ground Atck | G |
| Heavy Ground Atck | D |
| Ship Attack | T |
| Rocket Escort | ER |
| LGA W/Rockets | GR |
| HGA W/Rockets | DR |
| Ship Atck W/Rocket | TR |

Dans libRealSpace : `PSFlightPlan` (règles et départ), `PSMissionPlanShot` (écran), `PSPlanningMap` (carte),
`PSGameFlow::opMeditScreen`. Écart : quand l'avion d'une patrouille vide n'est plus disponible et qu'il est remplacé, la
mission de cette patrouille revient à Escort ; les sources C gardent l'ancienne mission, même si le nouvel avion ne peut
pas la faire.

### 3.9 Les sauvegardes (`SAVE_GAME`, `LOAD_GAME`)

Lu dans `OV75BA.CPP` et `OV7631.CPP`, ordre des champs et signature contrôlés dans `Campaign_Save_CD720` et
`Campaign_Load_CD8A6`. Les nombres sont en petit-boutiste, les textes de 20 octets finissent par un zéro. Le fichier fait
2 036 octets, 2 701 avec un plan de vol.

| Position | Octets | Contenu |
|---|---|---|
| 0 | 7 | signature `PSF1.18` |
| 7 | 368 | fiche de la campagne (tableau suivant) |
| 375 | 512 | variables 0 à 255, i16 |
| 887 | 1024 | drapeaux 256 à 8447, un bit par drapeau, bit de poids faible d'abord |
| 1911 | 20 | prénom |
| 1931 | 20 | nom |
| 1951 | 20 | indicatif |
| 1971 | 2 | avions perdus, i16 |
| 1973 | 1 | mission acceptée (`IF_MISSION_ACCEPTED`) |
| 1974 | 20 | premier ailier |
| 1994 | 20 | deuxième ailier |
| 2014 | 20 | troisième ailier |
| 2034 | 2 | 0 = pas de plan de vol ; sinon les deux premiers octets du plan |
| 2036 | 665 | plan de vol, seulement si le champ précédent n'est pas nul |

Fiche de la campagne (positions dans la fiche) :

| Position | Type | Contenu |
|---|---|---|
| 0 | u8 | mission à voler (rang dans `MLST`) ; 255 = aucune, 254 = Instant Action |
| 1 | u8 | mission en cours |
| 2 | u8 | mission demandée par `SET_NEXT_MISSION` ; 255 = aucune |
| 3 | u8 | écran affiché (`INFO` de la scène) ; 255 si la mission n'a pas d'écran |
| 4 | u8 × 100 | missions réussies, lues par `IF_MISSION_SUCCESS` |
| 104 | 4 × (u8, i16) | ailiers : pilote et arme |
| 116 | u8 | chef |
| 117 | i16 | arme du chef |
| 119 | u8 | grade (troisième mot de `STAT`) |
| 120 | u8 | `[partie+1382]` ; une valeur 0 devient 1 au chargement |
| 121 | i32 | score |
| 125 | 9 × 27 octets | escadrille : nom (20 octets), avions, objectifs au sol et navires détruits (3 × i16), disponible (u8) ; rang 0 = joueur |

Plan de vol (positions dans le plan) :

| Position | Type | Contenu |
|---|---|---|
| 0 | 10 × 20 | noms des pilotes |
| 200 | 10 × u8 | pilote libre |
| 210 | 10 × 20 | noms des avions |
| 410 | 10 × u8 | avion disponible |
| 420 | 8 × 20 | noms des types de mission |
| 580 | 8 × u8 | type de mission disponible |
| 588 | 3 × i16 | avion de chaque patrouille |
| 594 | 3 × 5 × i16 | pilotes de chaque patrouille |
| 624 | 3 × 5 × u8 | pilote imposé |
| 639 | 3 × i16 | nombre d'avions de chaque patrouille |
| 645 | 3 × i16 | type de mission de chaque patrouille |
| 651 | i16 | patrouille affichée |
| 653 | u8 | un chef est désigné |
| 654 | i16 | patrouille du chef |
| 656 | 9 | nom de fichier de mission |

Avant d'écrire, la variable 21 prend la valeur 21.

| Moment | Fichier |
|---|---|
| `SAVE_GAME`, nom choisi | `<nom>.sav`, puis `gensave.tmp` |
| `LOAD_GAME`, nom choisi | lecture de `<nom>.sav`, puis écriture de `gensave.tmp` |
| fin du script de départ d'une mission, sauf la mission 36 | `gensave.tmp` |
| départ en vol, sauf les missions 0, 36, 38, 39 et 40 | `gensave.tmp` |

Après un chargement, l'écran sauvegardé s'affiche et le script de départ de la mission n'est pas rejoué.

La fenêtre est en (60, 30), panneau `OPTSHPS.PAK` 66, police `CSML.SHP`, flèches `SAVELOAD.PAK` ; la confirmation est en
(70, 70), image `GAMEBRD.SHP`. L'écran en cours passe en gris (couleurs 96 à 159 de la palette 12 d'`OPTPALS.PAK`). Cinq
fichiers `*.sav` sont visibles, du plus récent au plus ancien ; un nom a 8 caractères au plus (lettres, chiffres, tiret).

Dans libRealSpace : `PSState::save` et `PSState::load` (avec `ByteWriter` et `ByteStream` de `commons`), `PSFileRequester`
(fenêtre), `PSGameFlow` et `PSMainMenu`. Écarts :

- les ailiers, leurs armes, le chef et le grade de la fiche sont écrits vides (pilote 255, reste à 0) et ignorés à la lecture ;
- la liste ne montre que les fichiers dont la signature est `PSF1.18`, car le dossier peut contenir des sauvegardes de
  Strike Commander ;
- une mission sans écran n'est pas sauvegardée ;
- le fondu depuis le blanc à l'ouverture n'est pas porté.

### 3.10 La musique des écrans (chunk `TUNE`)

`FORM SCEN` peut contenir un chunk `TUNE` d'un octet : le numéro du morceau de `SOUND\GAMEFLOW.DAT` (musique dans
`GAMEFLOW.ADL`, `.MID` ou `.ROL`). Valeurs lues dans `GAMEFLOW.IFF`, les mêmes pour les 34 missions qui ont ces écrans :

| Écran | Morceau |
|---|---|
| 0 | 4 |
| 1 | 9 |
| 2 | 4 |
| 3 | 4 |
| 20 | 4 |
| 31 | pas de chunk |
| 32 | pas de chunk |

Les écrans de la mission 41 n'ont pas de chunk `TUNE` non plus.

`Gameflow_LoadScene_C73DD` met le morceau à 255, puis lit `TUNE` s'il existe. `Gameflow_RunScene_6102D` l'appelle quand
l'écran est à relire (`[partie+1248]`), puis demande le morceau (`[partie+1255]`) avant d'attendre un clic ; 255 ne demande
rien, donc la musique en cours continue. `SET_MUSIC` écrit la même variable. `Gameflow_RunScene_6102D` accepte aussi un
`TUNE` venu de la scène d'`OPTIONS.IFF`, mais ce fichier n'en contient aucun dans Pacific Strike.

Dans libRealSpace : `PSGameFlowParser::parseMISS_SCEN_TUNE` (champ `GAMEFLOW_SCEN::tune`), `PSGameFlow::runEffect` et
`PSGameFlow::playSceneMusic`.

## 4. Conversations (`CONV.PAK`)

### 4.1 Le fichier

283 entrées pleines, 31 vides (marque 7 dans la table du PAK). Chaque entrée pleine : 4 octets de taille, puis
un flux PKWARE DCL (« implode », octets `00 06`). libRealSpace décompresse déjà ce flux (`SCConvPlayer::SetID`,
`PKWareDecompressor`).

### 4.2 L'interpréteur

Fonction pas encore nommée `sub_C2ED0` (ovr351), proposé **`Conv_PlayScript_C2ED0`**, l'équivalent de
`Conv_PlayScript_5AA4E` d'OPTEST : lit un octet de commande, `cmp bx, 11h / jbe` puis `jmp cs:off_C4370[bx]`
(18 cas). Chaque commande remplit un enregistrement par une petite fonction de lecture (ovr355).

| Valeur | Nom | Champs (dans l'ordre) | Lu par (proposé) |
|---|---|---|---|
| 0 | `GROUP_SHOT` | décor (9) ; puis les commandes 1, 10 et 17 qui suivent | `ConvRec_ReadName_C5800` |
| 1 | `GROUP_SHOT_ADD_CHARACTER` | figure (9), x (mot), y (mot) | `ConvRec_ReadFigure_C59CE` |
| 3 | `CLOSEUP` | visage (9), image (1), décor (9), x (mot), y (mot), texte, couleur (1), voix (4) ; puis les commandes 10 qui suivent | `ConvRec_ReadCloseup_C5827` |
| 5 | `IF_FLAG`\* | numéro (mot) | `ConvRec_ReadNumber_C5BAE` |
| 10 | `SHOW_TEXT` | couleur (1), texte, voix (4) | `ConvRec_ReadText_C5B07` |
| 12 | `ELSE`\* | aucun | — |
| 13 | `ENDIF`\* | aucun | — |
| 16 | `NOP_16` | aucun | — |
| 17 | `GROUP_SHOT_COMMANDER`\* | n (mot), n numéros d'image (mot), x (mot), y (mot) | `ConvRec_ReadMarks_C5960` |
| autre | — | erreur (`push 9999h` / `sub_1DDFE`) | — |

Différences avec Strike Commander :

- **Pas d'identifiant de voix devant le texte** : le texte vient directement, terminé par 0.
- **4 octets après chaque texte**, lus comme deux mots (`[rec+15h]`, `[rec+17h]` pour `CLOSEUP`). Le code les
  passe ensemble (`push large [bp+var_CF]`) à la lecture d'une voix (chemin construit avec « strtspch ») si le
  premier mot ≠ 65 535 et que la parole est active (`byte_7CB1B`, `word_79E69`). Dans les données : 65 535 dans
  2 722 cas sur 2 731, 1 ou 2 dans les autres ; le second mot n'a pas de valeur suivie (restes de texte).
- **`CLOSEUP` lit les mêmes champs que Strike Commander** (visage, image, décor, x, y, texte, couleur). Les
  `SHOW_TEXT` (10) qui le suivent sont lus avec lui (`cmp byte ptr es:[bx], 0Ah` en `loc_C3EFF` et `loc_C3FE0`) ;
  il n'y en a pas dans les données. `CLOSEUP_CONTINUATION` (4), `YESNOCHOICE_BRANCH1` (11) et
  `GROUP_SHOT_CHARACTER_TALK` (2) tombent dans le cas d'erreur de la table.
- **Blocs conditionnels** : `IF_FLAG`\* n met `[bp+var_15]` = 1 si `GameVar_Get_56414`(n) = 0
  (`ConvRec_FlagNotSet_C5B91`) ; `ELSE`\* inverse `[bp+var_15]` ; `ENDIF`\* le remet à 0. Tant que `[bp+var_15]`
  est posé, `GROUP_SHOT` et `CLOSEUP` sont lus sans être affichés. Pas d'imbrication.
- **`GROUP_SHOT`** : le décor seul ; les figurants (1), les textes (10) et le commandant (17) qui suivent sont lus
  par la scène de groupe (`cmp ax, 11h`, `cmp ax, 0Ah` dans `loc_C304E`).
- **`GROUP_SHOT_COMMANDER`\* (17)** : le commandant devant une carte de briefing (`ph2map1`, `cs1map1`…), qui
  pointe la cible (x, y) avec sa baguette. Calque créé par `PointerLayer_Construct_62E1B` :
  - figure `yucmndr` si le drapeau 2 128 est posé, sinon `commndr` (`push 850h` / `GameVar_Get_56414`) ; ses images
    couvrent l'écran (en-tête 0 à 319 × 0 à 199) : image 0 = le commandant, 1 à 15 = le bras ;
  - les n mots = liste d'images, montrées dans l'ordre (`PointerLayer_Advance_62F57` avance d'une étape et reste sur
    la dernière) ;
  - `GAMEFLOW\PTR.IFF` (`FORM CPTR`, chunk `DATA`) : x, y (2 octets chacun) du point de la main pour chaque image,
    en coordonnées d'écran (`PointerLayer_LoadHandPoints_62F7E`, rangés en `[calque+35+4×image]`) ;
  - dessin (`PointerLayer_Draw_62EF2`), dans cet ordre : la baguette, trait de couleur 15
    (`PointerLayer_DrawStick_630DA`) depuis le point de la main de l'image courante, jusqu'à la cible à la dernière
    étape, sinon jusqu'au point de la main décalé de |point de la dernière image − cible|
    (`PointerLayer_StickOffset_6308B`) ; puis **l'image 0** (`sub_6A514` avec l'image 0 : le mot 0 laissé sur la
    pile par `push large 0` / `add sp, 0Ah`) ; puis l'image courante (`Layer_DrawAtOwnPos_66BEC`). À la dernière
    étape, y de la cible moins `[groupe+6]` (valeur non lue ; avec 0, la baguette de la conversation 4 tombe sur
    Kwajalein, cible (115, 70)).
- Plus de saut relatif (`YESNOCHOICE_BRANCH2`), d'escadre (`SELECT_WING`) ni de choix d'équipier
  (`CHOOSE_WINGMAN`) : 12, 14 et 15 sont des erreurs ou ont un autre sens.

Avec cette grammaire, les 283 conversations se lisent jusqu'au dernier octet.

### 4.3 Ce que le lecteur ajoute à l'affichage

Lu dans les sources C : `Conv::play` (`OV7571.CPP`). Porté dans `PSConvPlayer` de libRealSpace.

- **Figurants** (`deadlong`, `deadshrt`) : image 0, puis les images suivantes en boucle, 10 par seconde (`BackedLoop`) ;
  leur palette (`FGPL`) s'ajoute à celle du décor. La couleur 15 du texte y est sombre : libRealSpace écrit ces textes en
  244, la couleur des gros plans (choix de Rémi).
- **Date** : « mois jour, 19xx » (variables 82, 81 et 83) en x = 0, y = 10 de l'écran, dans la bande noire du haut, pour les
  décors `m_brief`, `m_brief3` et `co_room`.
- **Décors du briefing selon les pilotes présents** (variable du pilote à 0) :

| Décor du script | Pilote présent | Décor affiché |
|---|---|---|
| `br_rpov` | Jocko (78), Squints (74), Slick (79) | `br_` suivi de `j`, `sq`, `s` pour chaque présent ; inchangé si aucun |
| `br_jest` | Pancake (75) | `br_jnp` |
| `br_noodl` | Reg (77) | `br_nnr` |
| `br_slick` | Squints (74) | `br_snsq` |

- **Visage `air`** : image 35 (la casquette) ajoutée quand le drapeau 2213 est posé.
- **Voix** : banque et rang dans `STRTSPCH.PAK`. La source C n'écrit pas le texte quand la voix est jouée ; libRealSpace
  garde le texte (choix de Rémi).
- **`$Y`** : 1900 + variable 83.
- **Durée d'un gros plan sans voix** : jusqu'à la dernière lettre, puis 200 tics. Espace ou clic : réplique suivante.

## 6. Scripts de mission : chargement et exécution par les objets

Lu le 2026-11-05, en comparant avec STRIKE.EXE (`MISSION_SCRIPT_OPCODES.md`). La mécanique est celle de Strike
Commander ; les écarts sont listés au § 6.5.

### 6.1 Chargement (`MissionScenario_LoadFromIFF_BD743`)

Lit les chunks du fichier de mission (`MISN` : `VERS`, `NAME`, `CAMP`, `TUNE`, `WRLD`, `FILE`, `CAST`, `AREA`, `SPOT`,
`NUMS`, `MSGS`, `PROG`, `PART`, `TEAM`, `PLAY`, `LOAD`, `HOME`). Appelée au départ en vol (par `sub_877A0`, pas encore
nommée) et par l'écran `MEDIT` (`Gameflow_MeditScreen_E3D9D`).

- **`PROG`** (`ProgBuffer_LoadRawAndCountMarkers_BF8E9`) : comme Strike Commander. Le bloc est copié tel quel ; le
  chargeur compte les octets nuls aux positions paires (`cmp byte ptr es:[bx], 0` / `add dx, 2`) : ce sont les
  séparateurs entre les programmes. Un programme est désigné par son rang (`ProgBuffer_FindSubProgramByIndex_51C42`).
- **`PART`** (`PartEntry_AllocateArray_BF7F9`) : nombre d'objets = taille du chunk ÷ 62 (`mov bx, 3Eh` / `div bx`,
  erreur si le reste n'est pas nul) ; **89 octets par objet en mémoire** (`imul ax, ax, 59h` ; Strike Commander : 85).
  Chaque objet est lu par `PartEntry_LoadAndResolveNames_BF3D5`.

**Le chunk `PART` n'a pas changé** : 62 octets par objet, lus dans le même ordre aux mêmes places (mêmes variables de
pile que `PartEntry_LoadAndResolveNames_A9E3C` de STRIKE.EXE). Seule la structure en mémoire change :

| Champ en mémoire | Strike Commander | Pacific Strike |
|---|---|---|
| noms, camp, zone, position, cap, champs +45 à +56 | +0 à +56 | identiques |
| bits d'état (actif, détruit…) | +57 | +57 |
| +62, +64 (mis à 0) | oui | oui |
| mot mis à 0 au chargement | — | **+66** (rôle non établi) |
| référence vers un autre objet | — | **+68** (`sub_39519` ; posée par les ordres 174 et 175, § 6.5) |
| script 1 : `on_is_activated` | +66 | **+70** |
| script 2 : `on_mission_update` | +70 | **+74** |
| script 3 : `on_is_destroyed` | +74 | **+78** |
| script 4 : `on_missions_init` | +78 | **+82** |
| objet du monde (contrôleur) | +82 | **+86** |
| état de l'ordre en cours (255 = posé) | +84 | **+88** |

Les 4 scripts sont résolus une fois, au chargement, en pointeurs vers leur programme
(`Expr_LookupNamedValue_530A7` sur la liste des programmes) ; noms des scripts : ceux de libRealSpace.
`PartEntry_ResetState_BF382` remet l'objet au repos (comme `PartEntry_ResetState_A9DFD`, plus la référence +68).

### 6.2 Exécution, à chaque image (`MAIN_GAME_TICK_54FD2`)

Même ordre que `MAIN_GAME_TICK` de STRIKE.EXE :

```
MAIN_GAME_TICK_54FD2
  Scene_RunUpdateScript_54AD7              scène globale
  Scene_DetectAndActivateChange_54BCF      scène courante d'après la position du joueur
  Scene_RunUpdateScript_54AD7              scène courante
  PartEntry_DispatchMissionUpdateTick_5471E   chaque objet de PART (pas de 89 octets) dont le bit 0 de +57 est posé
    Expr_Node_UpdateAndPropagate_54338
      Expr_VM_ExecuteSingleInstruction_530DB  prépare l'état d'exécution (programme, objet)
        Expr_VM_Interpreter_51F24             joue le programme
```

`Expr_Node_UpdateAndPropagate_54338`, pour un objet actif :

- bit 1 de +57 posé → `Expr_Node_RecomputeIfDirty_53780` ;
- sinon, bit 3 posé → script 4 (+82), puis si l'objet est plus loin que la distance limite (`dword_7CC84`) :
  `PartEntry_Deactivate_536C9` ;
- sinon → script 2 (+74) ; ensuite, si l'objet du monde est celui de `[mission+101]` (l'objet dont la position sert
  de référence aux distances), l'octet +88 prend `[mission+128]` quand `[mission+127]` vaut 165, 166 ou 162, sinon 255.

### 6.3 Les autres événements d'un objet

| Événement | Fonction | Ce qu'elle fait |
|---|---|---|
| activation | `Shared_TriggerExprInstruction_53749` | pose le bit 0 de +57, efface les bits 2 et 3, met +58 à 0, joue le script 1 (+70) |
| destruction | `Expr_Node_RecomputeIfDirty_53780` | si le bit 0 est posé : l'efface, pose le bit 1, joue le script 3 (+78) |
| apparition dans le monde | `PartEntry_ResolveSpawnPositionAndActivate_5313D` | calcule la position et crée l'objet du monde (+86) ; **seulement si le drapeau 260 n'est pas posé** (`push 104h` / `GameVar_Get_56414` / `jnz`) |

Les scènes (`SCNE`) gardent leurs trois scripts : `Scene_TriggerActivation_54AB2` (+8), `Scene_RunUpdateScript_54AD7`
(+12), `Scene_RunLeavingScript_54AF6` (+16), chacun par `Expr_VM_ExecuteSingleInstruction_530DB`.

### 6.4 Lecture d'une instruction

**Les instructions sont de longueur variable** : de 2 à 8 octets selon le nombre d'arguments, 4 octets pour une
instruction de drapeau. C'est le principal changement par rapport à Strike Commander (tableau en fin de section).
Il y a **trois formes d'instruction**, lues par `Expr_VM_ReadNextToken_51D33` et, pour la forme 3, par le code de
l'instruction elle-même.

**Forme 1 : instruction simple, 2 octets.** Un octet pour le numéro de l'instruction, un octet pour son argument.

```
+-------------+----------+
| instruction | argument |
+-------------+----------+
     165           2          OP_SET_OBJ_FLY_TO_WP, argument 2
```

**Forme 2 : instruction avec des arguments supplémentaires.** Après les 2 premiers octets, le lecteur regarde
l'octet suivant. S'il vaut 9, c'est une **marque** : elle est sautée, et l'octet qui la suit est un argument de plus.
Le lecteur recommence 3 fois au plus. Chaque argument supplémentaire prend donc 2 octets (la marque 9 et sa
valeur). Un argument absent vaut 65 535.

```
+-------------+------------+---+------------+---+------------+---+------------+
| instruction | argument 1 | 9 | argument 2 | 9 | argument 3 | 9 | argument 4 |
+-------------+------------+---+------------+---+------------+---+------------+
     154            15       9       9        9       0        9       13
                                  OP_FIRE_AT_SPOT*, arguments 15, 9, 0 et 13
```

L'octet qui suit une marque est toujours une valeur, même s'il vaut 9 : dans cet exemple, l'argument 2 vaut 9.

**Forme 3 : instruction de drapeau, 4 octets.** Les 22 instructions qui lisent ou écrivent une variable ou un drapeau
(liste au § 6.7, règle 5) ont besoin d'un numéro qui peut dépasser 255 (table commune du § 2.1). Le 2ᵉ octet est
l'octet bas du numéro, le 3ᵉ son octet haut, et le 4ᵉ vaut toujours 5. Le lecteur commun ne lit que les 2 premiers
octets ; c'est le code de chaque instruction de drapeau qui lit le 3ᵉ, vérifie que le 4ᵉ vaut 5 (erreur sinon) et
le saute.

```
+-------------+-----------+------------+---+
| instruction | octet bas | octet haut | 5 |
+-------------+-----------+------------+---+
      83          148           1        5     OP_SET_FLAG_TO_FALSE, numéro 148 + 256 × 1 = 404
```

**Fin d'un programme : le mot nul.** `OP_NOOP` avec l'argument 0 (2 octets nuls) termine le programme (ou revient
à l'appelant, `Expr_VM_PopValue_51EB4`). Le programme suivant commence à l'octet qui le suit.

![Les trois formes d'instruction et la fin de programme, avec les octets des fichiers de mission](images/ps_prog_encoding.png)

Le chunk `PROG` se lit donc d'un bout à l'autre, instruction après instruction ; chaque mot nul ferme un programme :

```
octet   octets lus      instruction
  0     161 1           OP_SET_OBJ_TAKE_OFF
  2     165 3           OP_SET_OBJ_FLY_TO_WP
  4     171 0           OP_SET_MESSAGE
  6     165 2           OP_SET_OBJ_FLY_TO_WP
  8     171 1           OP_SET_MESSAGE
 10     193 0 9 0       OP_ORDER_OBJ_AND_SPOT*      (forme 2)
 14     171 4           OP_SET_MESSAGE
 16     0 0             OP_NOOP                     fin du programme 0
 18     16 148          OP_MOVE_VALUE_TO_WORK_REGISTER
 20     80 255 0 5      OP_MOVE_WORK_REGISTER_TO_FLAG (forme 3)
 24     83 148 1 5      OP_SET_FLAG_TO_FALSE        (forme 3)
...
```

![Début du chunk PROG de CRLS-M1 : les instructions et la séparation des programmes](images/ps_prog_split.png)

**Ce qui change par rapport à Strike Commander.** Le lecteur de STRIKE.EXE (`Expr_VM_ReadNextToken_50F85`) ne
cherche la marque 9 **qu'une fois** (un seul `cmp byte ptr es:[bx], 9`, un seul champ `[di+0Ah]`), et son
interpréteur ne teste jamais la marque 5 : dans Strike Commander, une instruction de drapeau a 2 octets et un numéro
de 0 à 255.

| | Strike Commander | Pacific Strike |
|---|---|---|
| arguments supplémentaires | 1 au plus | 3 au plus |
| longueurs possibles | 2 ou 4 octets | 2, 4, 6 ou 8 octets |
| instruction de drapeau | 2 octets, numéro sur 1 octet | 4 octets, numéro sur 2 octets, puis la marque 5 |
| exemple | `OP_SET_OBJ_FLY_TO_WP` avec 1 argument de plus | `OP_FIRE_AT_SPOT`\* avec 3 arguments de plus |

Conséquence pour libRealSpace : aujourd'hui, `RSMission::paseMissionScript` lit l'argument supplémentaire de Strike
Commander comme une instruction à part (`OP_SPOT_DATA`, 9), et `SCProg::execute` va le chercher dans l'instruction
suivante (`has_second`, `this->prog[i + 1].arg`). Ce contournement tient pour un argument ; avec 3 arguments
supplémentaires et des numéros sur 2 octets, il faut que la structure `PROG` porte elle-même tous les arguments d'une
instruction, et que `SCProg` les y lise. Ce changement sera décrit avec l'implémentation.

Deux détails pour un lecteur exact (aucun des deux ne se produit dans les données) : le lecteur cherche la marque 9
**avant** de lire l'octet haut d'une instruction de drapeau, donc un octet haut égal à 9 serait pris pour une marque ;
et la recherche d'étiquette (§ 6.7, règle 6) avance par paires d'octets, donc un octet haut égal à 8 serait pris pour
une étiquette.

### 6.5 Instructions : ce qui change

La table de l'interpréteur a toujours 209 cas (`cmp bx, 0D0h`). Toutes les instructions de Strike Commander sont
traitées, et 12 de plus :

- **Instruction inconnue = erreur.** Dans Strike Commander, le cas par défaut passe à l'instruction suivante. Dans
  Pacific Strike, il appelle la fonction d'erreur (`push 911Bh` / `sub_1DDFE`). Les instructions 5 et `OP_SET_LABEL`
  (8), qui ne font rien, ont donc maintenant leur propre cas.
- **Ordres** (`MissionScript_CallNativeHandler_53B0B`) : au lieu d'un `switch` sur 161 à 191, une liste de 22 valeurs
  cherchée une à une (`word_542E0`). On y trouve tous les ordres de Strike Commander, plus 112, 173, 174, 175 et 193.

| Valeur | Nom | Données | Constaté dans le code |
|---|---|---|---|
| 5 | `OP_NOOP_5`\* | 0 | rien |
| 112 | `OP_ORDER_FRIENDLY_OF_TYPE`\* | 0 | ordre : pour un objet du monde de la classe 16 (`test byte ptr [bx+2], 10h`), choisit au hasard un objet du même camp et du type donné (`MissionScript_PickRandomObjectOfType_545A4`) et prend sa position ; sinon l'ordre échoue |
| 153 | `OP_SPAWN_EFFECT_ON_OBJ`\* | 12 | **objet, `SPOT`, rang dans `LOAD`** : crée l'objet `LOAD`[rang] (classe 15 exigée, sinon erreur 9039h ; dans les données : `GUNSPARK`, éclair de tir) au point `SPOT` pris **dans le repère de l'objet** (position tournée par l'orientation de l'objet, puis ajoutée à sa position), avec l'orientation de l'objet ; réglage de départ par `sub_4BD5F` (champs +75 et +77 de la description, non lus) ; son n° 2 selon la distance à la caméra (`sub_5EB62`) ; ajouté aux objets du monde (`MissionScript_SpawnEffectOnObj_537DF`) |
| 154 | `OP_FIRE_AT_SPOT`\* | 69 | **objet, `SPOT` de départ, rang dans `LOAD`, `SPOT` donnant la vitesse** : crée l'objet `LOAD`[rang] (classe 9 exigée, sinon erreur 9038h ; dans les données : `DDSHELL`, `B1000LB`) au `SPOT` de départ pris dans le repère de l'objet, et lui donne comme **vitesse** (m/s, repère du monde) les coordonnées du dernier `SPOT` (méthode +84 de l'objet créé), par exemple 200 m/s vers le bas ; puis `sub_3FEC1` oriente l'objet suivant sa vitesse ; ajouté aux objets du monde (`MissionScript_FireAtSpot_539B4`). Exemple `SLMN-M4` : l'artillerie (`ARTILL`) tire des obus vers un point |
| 155 | `OP_SPAWN_AT_SPOT`\* | 4 | **objet porteur, `SPOT`** : crée l'objet nommé par le chunk `BAKA` du `JETP` du porteur (nom rangé en `+144` de sa description ; `Debris_LoadAndInstantiateAlt`), le place au `SPOT` pris dans le repère du porteur et l'y attache (`[objet+120]`). Exemple `IJOK-M3` : le `BAKA` accroché sous le `BETTY`, 4 m plus bas et 3 m en arrière |
| 156 | `OP_DETACH_CARRIED`\* | 4 | libère l'objet porté par l'objet du monde (`[objet+120]`, `sub_74144`) et le remet à 0. Exemple `IJOK-M3` : avant que le `BETTY` lâche son `BAKA` |
| 157 | `OP_LAUNCH_FROM_OBJ`\* | 16 | **objet A, objet B, `SPOT`** : fait apparaître A (`PartEntry_ResolveSpawnPositionAndActivate_5313D`), le place au point `SPOT` pris dans le repère de B, et lui donne l'orientation de B (méthodes +60 et +64). Exemples : `IJOK-M3` lâche l'avion-suicide `BAKA` sous le bombardier `BETTY` ; `IJOK-M4` fait partir un siège éjectable (`EJECSEAJ`) d'un `BETTY` |
| 173 | `OP_SET_OBJ_DESTROY_TARGET_B`\* | 1 | même traitement que `OP_SET_OBJ_DESTROY_TARGET` (167) |
| 174 | `OP_ATTACK_RANDOM_ENEMY_OF_TYPE`\* | 1 279 | si +68 est vide : choisit au hasard un objet du camp adverse et du type n (`MissionScript_PickRandomObjectOfType_545A4`) et le garde en +68 ; puis vise sa position. Rien de trouvé : l'ordre échoue. Côté IA : même traitement que `OP_SET_OBJ_DESTROY_TARGET` (§ 6.6) |
| 175 | `OP_DIVE_ON_RANDOM_ENEMY_OF_TYPE`\* | 4 | même choix de cible que 174 ; côté IA, contre une cible au sol, l'avion fait une attaque suicide, sans exiger d'arme (phases 6 et 7, § 6.6). Données : `175 8`, dans `IJOK-M1`, `IJOK-M3`, `LYTG-M2` |
| 193 | `OP_ORDER_OBJ_AND_SPOT`\* | 48 | ordre avec un objet (2ᵉ argument) et un `SPOT` (3ᵉ argument ; 65 535 = erreur) |

**Numéros d'objet.** Dans les scripts, un objet est désigné par le numéro écrit dans les 2 premiers octets de son
enregistrement `PART`, pas par son rang (dans `IJOK-M3`, l'objet 33 est le 38ᵉ enregistrement) ; 255 désigne
l'objet qui joue le script (valeur par défaut d'`Expr_VM_ReadVarOrOverride_51EEA`). **`SPOT` en repère local** : 153,
154 et 157 prennent la position d'un `SPOT` comme un décalage dans le repère d'un objet ; seul le `SPOT` visé de 154
est une position du monde.

« Données » = nombre d'emplois dans les 64 fichiers de `MISSIONS`. `MissionScript_PickRandomObjectOfType_545A4` parcourt les
objets du monde (`WorldObjects_FindNextOfType_1E6E1`) et retient ceux dont l'octet +53 de la description vaut n et, pour les objets de la
classe 16, dont le camp (`[objet+81]`) est celui demandé ; elle en garde 6 au plus et en tire un au hasard
(`CRT_Rand`). Pour 174 et 175, le camp demandé est l'inverse de celui de l'objet (−1 ↔ 1).

### 6.6 Fin du gestionnaire d'ordres, et ce que l'IA fait de 174 et 175

**Fin de `MissionScript_CallNativeHandler_53B0B`** (même code que la fin de `MissionScript_CallNativeHandler_52513`) :
chaque ordre calcule une position (et parfois un objet cible, et un pointeur de données), puis :

- résultat −2 (cible introuvable) : l'ordre rend 0 ;
- résultat −1 : l'ordre rend 1 sans rien transmettre ;
- sinon : appel de la méthode +140 de l'objet du monde (`call dword ptr [bx+8Ch]` ; +136 dans STRIKE.EXE) avec le
  numéro de l'ordre, l'objet du monde de la cible, la position et le pointeur de données ; sa valeur est rendue.
  Un ordre absent de la liste des 22 arrive aussi ici, sans position calculée (comme le cas par défaut de STRIKE.EXE).

Pour un avion, cette méthode transmet l'ordre à son entité IA. **`Goal_SetObjective_C2A8`** (pas de nom avant ; même
rôle que `Goal_SetObjective_A307`) cherche le numéro dans une liste de 21 ordres :

| Ordres | Traitement commun |
|---|---|
| `OP_SET_OBJ_DESTROY_TARGET` (167), 173, 174, 175 | cible → `[entité+291]` ; numéro de l'ordre → `[entité+265]` (ordre en cours) |
| `OP_SET_OBJ_DEFEND_TARGET` (168), 112 | même cas |
| `OP_SET_OBJ_DEFEND_AREA` (169), `OP_SET_OBJ_PATROL_POSITION` (191) | même cas |
| 193 | son propre cas |

Si l'octet `[entité+355]` n'est pas nul, aucun ordre n'est pris (comme le bit 5 de `[entité+651]` dans STRIKE.EXE).
`Goal_IsComplete_C73C` traite aussi 167, 173, 174 et 175 de la même façon.

**La différence est dans le traitement de l'ordre en cours, `Goal_ExecuteObjective_C9E4`** : 174 y partage le cas de
167, 175 celui de 173. Les deux cas lisent la cible (`[entité+291]`) et, si c'est une cible au sol (octet +23 de sa
description = 2), préparent une demande pour le nœud d'IA **n° 19, l'attaque au sol** (objet `[entité+196]`, créé par
`PilotProfile_LoadFromPROF_843EA` avec l'identifiant 19 ; dans STRIKE.EXE `GroundAttack_CanEngage_77000`) :

| | 167 et 174 | 173 et 175 |
|---|---|---|
| octet +10 de la demande (mode) | 0 | **1** |
| cible qui n'est pas au sol | `sub_B968` (pas encore nommée) | la fonction rend 0 |
| `dword_776AF` | mis à 1 si le registre `dl` n'est pas nul en entrant dans le cas (origine non lue) | non touché |

Ce que le nœud fait du mode :

- `GroundAttack_CanEngage_137A1` (méthode +4) : si l'avion n'a pas d'arme utilisable (`[emport+36]` < 1), ou si la
  cible est un navire (classe 23 ou 24) sans arme des masques 31 ou 64, l'attaque est acceptée (valeur 10) **si le mode
  vaut 1, ou si l'octet +101 de la description de l'avion vaut 4** ; sinon refusée (0). Avec une arme adaptée, les
  valeurs 9, 7 ou 1 viennent des armes.
- `GroundAttack_Start_13956` (méthode +8) : même condition (mode 1 ou octet +101 = 4) → l'attaque commence
  **directement à la phase 6**, avec la valeur 4,0 en `[nœud+45]` ; sinon, déroulement normal.
- `GroundAttack_PhaseDispatch_13C9B` (méthode +12) joue la phase en cours (12 phases) :
  - phase 6 (`GroundAttack_Phase6_14FBE`) : l'avion se dirige vers la cible (`sub_A41D`) ; aligné et assez près,
    passe à la phase 7 ;
  - phase 7 (`GroundAttack_Phase7_1542B`) : garde le cap vers la cible et augmente de 20 par tour un réglage de l'avion
    (`[avion+99]` → +62) jusqu'à son maximum (+3), quand `dword_7C837` < 250.
  - **Aucun largage d'arme n'est appelé dans ces deux phases.**

En résumé : 174 = attaquer une cible ennemie tirée au hasard, comme un ordre de destruction ordinaire ; 175 = même
cible, mais contre une cible au sol l'avion fonce dessus (phases 6 et 7) sans avoir besoin d'arme. Les 3 missions qui
emploient 175 (`IJOK-M1`, `IJOK-M3`, `LYTG-M2`) sont celles d'Iwo Jima, d'Okinawa et de Leyte, et l'octet +101 = 4 donne
le même comportement à certains avions (classe suicide : `BAKA` et `ZEROK` ; `ZERO5` est de classe chasseur et ne
plonge que sur l'ordre 175). C'est une **attaque suicide**, confirmée par les sources reconstruites :

- `Bomb::mode6` et `Bomb::mode7` (`STR1379.CPP`) : le point visé est la position de la cible. Le guidage de Pacific
  Strike (`steer`, `STR0955.CPP`) n'a ni altitude plancher ni limite d'assiette.
- `TypeCarrier::step` (`STR4395.CPP`) : au contact, seul un avion du camp adverse abîme le porte-avions.
- `Type::destroyed` (`STR36FA.CPP`) : un objet détruit explose avec le rayon et la puissance de son chunk `EXPL`.
- `TypeJetH::hit` (`STR3CA5.CPP`) ne détruit pas l'avion au contact du porte-avions ; ce qui le détruit ensuite n'a pas
  été trouvé.

Dans libRealSpace, l'avion qui s'écrase sur un porte-avions adverse lui donne 100 points de choc puis explose aussitôt
(`PSMission::planeStrikesShip`) : enchaîner les deux est un choix du portage.

| Avion | Puissance `EXPL` | Rayon `EXPL` |
|---|---|---|
| `BAKA` | 2000 | 300 m |
| `ZEROK` | 700 | 150 m |
| `ZERO5` | 100 | 50 m |

### 6.7 Règles de lecture pour avoir le bon programme en mémoire

Ce que le jeu fait, pas à pas, pour passer du fichier de mission au programme joué par un objet. Chaque règle est
suivie de la fonction qui la prouve. Les vérifications sur les données portent sur les 51 missions de `PACIFIC.DAT`.

**1. Le chunk `PROG` est gardé tel quel.** Aucun découpage au chargement : le bloc est copié en mémoire et le
chargeur compte seulement les octets nuls aux positions paires (`ProgBuffer_LoadRawAndCountMarkers_BF8E9`). Ce compte
sert de borne (règle 3), pas de liste des programmes.

**2. Le programme n commence juste après le n-ième mot nul.** `ProgBuffer_FindSubProgramByIndex_51C42` parcourt le
bloc **par mots de 2 octets** depuis le début (`repne scasw` avec `ax = 0`), n fois ; le programme 0 commence à
l'octet 0. Un mot nul, c'est l'instruction de fin de programme (instruction 0, argument 0) : dans les données, chaque
mot nul est exactement une telle instruction, et chaque programme se termine par elle (aussi le dernier).

**3. Un numéro de programme est valable s'il est plus petit que le compte de la règle 1**
(`Expr_LookupNamedValue_530A7` : `cmp [si], dx` / `jbe` → programme nul). Le numéro 65 535 du fichier veut donc dire
« pas de script ». Attention : ce compte **n'est pas** le nombre de programmes. Une instruction de drapeau dont
l'octet haut du numéro vaut 0 laisse aussi un octet nul à une position paire (règle 5) : dans les 51 missions, le
compte est plus grand que le nombre de programmes. Pour le portage, découper sur les mots nuls (règle 2) et traiter
comme « pas de script » tout numéro qui ne désigne pas un programme existant donne le même résultat sur les données :
le plus grand numéro employé est 80 et aucun ne dépasse le nombre de programmes.

**4. Une instruction = 2 octets, plus 2 octets par argument supplémentaire** (`Expr_VM_ReadNextToken_51D33`, schéma au § 6.4) :

```
octet 0 : numéro de l'instruction
octet 1 : argument
tant que l'octet suivant vaut 9 (3 fois au plus) :
    octet 9, sauté
    octet : argument suivant
```

Les arguments absents valent 65 535 (`mov word ptr [di+0Ah], 0FFFFh`, idem +0Ch et +0Eh). Les données contiennent 433
de ces extensions.

**5. Les 22 instructions de drapeau ont 2 octets de plus** (schéma au § 6.4). Après la lecture de la règle 4, le cas de l'instruction
lit un octet de plus, l'octet haut du numéro de variable, puis exige l'octet 5 et le saute
(`shl dx, 8` / `add dx, [arg]`, puis `cmp byte ptr es:[bx], 5` ; sinon erreur ; puis `inc word ptr [di]` en
`loc_5275A`). Le numéro est donc **octet bas d'abord** :

```
octet 0 : numéro de l'instruction
octet 1 : numéro de variable, octet bas
octet 2 : numéro de variable, octet haut
octet 3 : 5
numéro = octet 1 + 256 × octet 2      (table commune du § 2.1 : < 256 variable, ≥ 256 drapeau)
```

Les 22 instructions de drapeau :

```
OP_MOVE_FLAG_TO_WORK_REGISTER
OP_SWAP_WORK_AND_FLAG*
OP_ADD_FLAG_TO_WORK*
OP_ADD_VALUE_TO_FLAG*
OP_ADD_WORK_REGISTER_TO_FLAG
OP_SUB_FLAG_FROM_WORK*
OP_SUB_VALUE_FROM_FLAG*
OP_SUB_WORK_FROM_FLAG*
OP_OR_FLAG_WITH_WORK*
OP_AND_FLAG_WITH_WORK*
OP_XOR_FLAG_WITH_WORK*
OP_MUL_FLAG_WITH_WORK*
OP_DIV_WORK_BY_FLAG*
OP_CMP_WORK_WITH_FLAG*
OP_CMP_FLAG_WITH_WORK*
OP_TEST_FLAG
OP_MOVE_WORK_REGISTER_TO_FLAG
OP_MOVE_RESULT_TO_FLAG*
OP_SET_FLAG_TO_TRUE
OP_SET_FLAG_TO_FALSE
OP_ADD_1_TO_FLAG
OP_REMOVE_1_TO_FLAG
```

Chaque forme occupe un nombre entier de mots de 2 octets (1 à 4) : un lecteur qui avance instruction par instruction
retombe toujours sur le début d'un mot, et donc sur les mots nuls de la règle 2.

**6. Les sauts cherchent l'étiquette vers l'avant, dans le programme courant.** Les instructions de saut
(`OP_GOTO_IF_CURRENT_COMMAND_IN_PROGRESS`, `OP_BRANCH_IF_EQUAL` et les autres `OP_BRANCH_IF_*`) passent leur argument à
`Expr_VM_SeekLabel_51DD3` ; `OP_BRANCH` lui passe le
registre de travail. Elle part de la position courante, lit des paires d'octets et s'arrête sur la première paire
(instruction `OP_SET_LABEL`, argument n), ou sur un mot nul (fin du programme) : étiquette absente = erreur. Pas de
retour en arrière : le programme est rejoué depuis son début à chaque image (§ 6.2). C'est ce que fait déjà
`SCProg` de libRealSpace (`jump_to`, exécution suspendue jusqu'à l'étiquette). La recherche lit des paires, pas des
instructions : un octet haut de drapeau égal à 8 serait pris pour une étiquette. Les données n'en ont aucun ; elles
n'ont pas non plus d'octet haut égal à 9, qui serait lu comme une extension par la règle 4.

**7. Le chunk `PART` donne les 4 scripts sur 2 octets.** Dans chaque objet de 62 octets, les octets 54, 56, 58 et 60
sont 4 numéros de programme sur 2 octets (`on_is_activated`, `on_mission_update`, `on_is_destroyed`,
`on_missions_init`), résolus en pointeurs au chargement (règle 3). Dans les données : 65 535 (pas de script) ou un
numéro de 0 à 80.

**8. Un script désigne un objet par son octet 0, pas par son rang dans `PART`.** L'octet 0 de l'objet est rangé en
+27 ; la recherche d'un objet (`Expr_LookupNamedValue_546A8`) parcourt la liste (pas de 89 octets) et compare cet
octet. La valeur 255 désigne l'objet qui joue le script (`Expr_VM_ReadVarOrOverride_51EEA`).

**Écarts avec libRealSpace** (lecture actuelle, à corriger une fois la documentation relue) :

- `RSMission::paseMissionScript` (Strike Commander) lit des paires et découpe sur la paire (0, 0) : juste pour les
  instructions de 2 octets, mais une extension (9, x) devient une instruction à part.
- `PSMissionParser::paseMissionScript` :
  - 9 instructions seulement ont 4 octets ; 8 sont des instructions de drapeau, la 9ᵉ,
    `OP_SAVE_VALUE_TO_GAMFLOW_REGISTER`, n'en est pas une dans le jeu (absente des données) ;
  - il manque `OP_ADD_FLAG_TO_WORK`\*, `OP_SUB_VALUE_FROM_FLAG`\*, `OP_SUB_WORK_FROM_FLAG`\*,
    `OP_CMP_WORK_WITH_FLAG`\* et `OP_CMP_FLAG_WITH_WORK`\*, présentes 43 fois dans les données (et 8 autres qui n'y sont
    pas) : leur octet haut et l'octet 5 deviennent une fausse instruction ;
  - numéro de variable lu octet haut d'abord (`data[i+2] | data[i+1] << 8`) : le jeu lit octet bas d'abord (règle 5) ;
  - les extensions de la règle 4 ne sont pas lues.
- `RSMission::parseMISN_PART` lit l'octet bas de chaque numéro de script et saute l'octet haut : 65 535 devient 255.
  Sans conséquence sur les données (numéros de 0 à 80), mais le jeu lit 2 octets (règle 7).

## 7. Terrain

Lu le 2026-11-05 sur la première mission, `PRLH-M1` (« Scramble »). Chaîne des noms : chunk `WRLD`/`FILE` de la mission
= `OAHU` → `MISSIONS\OAHU.IFF` (`FORM WRLD`) → chunk `TERA` = `oahu` → `TERRAIN\OAHU.ZIP`.

- **`TERRAIN\<nom>.ZIP` n'est pas une archive ZIP** : le fichier entier est compressé en PKWARE DCL (il commence par
  `00 06`, comme les entrées compressées des PAK, § 1). Décompressé, c'est **le même PAK que les terrains de Strike
  Commander** : 7 ressources dans le même ordre (`TERA`, altitudes `ELV`, `MED`, `LOW`, régions `.TRI`, objets
  posés, un mot par cellule).
- **Altitudes** : lues sans changement par `tools/terrain_map.py` (constat sur les données) : 18 × 18 cellules de
  20 × 20 sommets, 1000 m entre deux sommets, altitudes de 0 à 1120 m. Oahu, Molokai, Lanai et le bord de Kauai sont
  reconnaissables. Le sens des octets « éclairage » et « couleur » des sommets n'a pas été relu dans PACIFIC.EXE : la
  vue 3D applique les règles de Strike Commander, et les textures (`TXM`) ne sont pas dessinées.
- **Régions `.TRI` (pistes)** : lues par `TRI_ParseOverlayGeometry_A7710` (ovr286). Elles changent :

| | Strike Commander | Pacific Strike |
|---|---|---|
| en-tête | 4 mots : sommets, faces, côté de la grille, longueur de la table des listes | 5 mots : sommets, faces, un mot non lu, côté de la grille, longueur de la table des listes |
| sommet | 13 octets | 13 octets, identique |
| face | 16 octets | 28 octets, toujours un triangle |
| couleur de la face | mot à l'octet 8 | mot à l'octet 20, numéro de matériau (14 à 17 = double face) |
| u, v des 3 sommets | octets 10 à 15 | octets 22 à 27 |
| type de la face | octet 7 | octet 19 (rangé à la même place de la face en mémoire, +0) |
| autres champs | groupe (octet 0) | groupe (octet 0) ; octets 7 à 18 non lus par ce chargeur |

  `OAHU.ZIP` n'a qu'une région (cellule 188) : 28 sommets, 14 triangles, une piste d'environ 80 m sur 1 600 m à
  121 m d'altitude, au bord de Pearl Harbor ; matériaux 0 à 6, deux triangles par matériau.
- **Objets posés** : aucun dans `OAHU.ZIP` (ressource vide).

**Lecture d'une région de pistes, pour le portage** (ordre de `TRI_ParseOverlayGeometry_A7710`) :

```
en-tête, 10 octets
    mot : nombre de sommets
    mot : nombre de faces
    mot : non lu
    mot : côté de la grille
    mot : longueur de la table des listes (en mots)
sommets, 13 octets chacun (comme Strike Commander)
    i32 X, i32 (plan horizontal, Z de libRealSpace = −valeur), i32 altitude Y, tous ÷ 256
    octet : éclairage
faces, 28 octets chacune
    octet 0       : groupe de détail
    mots 1, 3, 5  : les 3 sommets
    octets 7 à 18 : non lus
    octet 19      : type
    mot 20        : matériau (14 à 17 = double face)
    octets 22 à 27: u, v des 3 sommets
table des listes : longueur × mot
grille : côté × côté mots
```

**Écart avec libRealSpace.** `PSMission` charge bien `TERRAIN\<nom>.ZIP` (`RSArea::InitFromZipFileName`), mais les
pistes passent par `RSArea::ParseTriFile`, qui lit le format de Strike Commander. Sur `OAHU.ZIP` :

- l'en-tête est lu sur 4 mots : le mot non lu (35) devient le côté de la grille, et le côté de la grille (1) devient
  la longueur de la table des listes ;
- les sommets commencent 2 octets trop tôt : le premier sommet est lu à X = 7 934 464 m, altitude 7 930 111 m ;
- les faces sont lues sur 16 octets au lieu de 28 ;
- la lecture attend 3 048 octets alors que l'entrée en fait 798 : elle déborde de l'entrée.

**Implémentation prévue** (décision de Rémi) : `RSArea` garde sa lecture, qui est juste pour Strike Commander. Une
classe `PSArea` étend `RSArea` et remplace seulement `ParseTriFile` ; `PSMission::loadMission` crée un `PSArea` au lieu
d'un `RSArea` (`this->area = new RSArea();` aujourd'hui). Tout le reste vient de `RSArea` : `InitFromZipFileName`,
le terrain, et l'appel de `ParseTriFile` pour chaque région par `RSArea::ParseTrigo`.

À changer dans `RSArea.h` pour le permettre : `ParseTriFile` y est `private` et non virtuelle ; la déclarer `virtual`
et la passer en `protected`. Strike Commander appelle toujours le même code. Le résultat va dans `objectOverlay`,
déjà `public`.

`PSArea::ParseTriFile` remplit les mêmes structures que `RSArea::ParseTriFile` (`AreaOverlay`, `AoVPoints`,
`AreaOverlayTriangles`), avec les règles de `TRI_ParseOverlayGeometry_A7710` :

| Champ de libRealSpace | Strike Commander (`RSArea`) | Pacific Strike (`PSArea`) |
|---|---|---|
| nombre de sommets | mot 0 de l'en-tête | mot 0 de l'en-tête |
| nombre de faces | mot 2 | mot 2 |
| — | — | mot 4 : sauté (non lu par le jeu) |
| `param2` (côté de la grille) | mot 4 | mot 6 |
| `param3` (longueur de la table des listes) | mot 6 | mot 8 |
| sommets (`AoVPoints`) | 13 octets, à partir de l'octet 8 | 13 octets, à partir de l'octet 10, lecture identique |
| `flag0` | octet 0 de la face | octet 0 de la face |
| `verticesIdx[0..2]` | mots aux octets 1, 3, 5 | mots aux octets 1, 3, 5 |
| — | — | octets 7 à 18 : sautés (non lus par le jeu) |
| `type` | octet 7 | octet 19 |
| `color` | mot à l'octet 8 | mot à l'octet 20 (numéro de matériau) |
| `uv[0..2]` | octets 10 à 15 | octets 22 à 27 |
| taille d'une face | 16 octets | 28 octets |
| `param3Table`, `grid`, `drawList` | après les faces | après les faces, même lecture |

Contrôle sur `OAHU.ZIP` : avec ces règles, la région se lit exactement jusqu'à la fin de son entrée (798 octets).
Le numéro de matériau et le dessin de la piste : ci-dessous.

### 7.1 Dessin d'une piste avec son matériau

**1. La table des matériaux** (`TerrainTextures_LoadAccList_A7090`, au chargement du terrain). Elle vient de deux
fichiers du dossier `TXM` :

- `TXM\ACC_LIST.IFF`, un `FORM TXMS` :
  - chunk `INFO` : 2 mots, le nombre d'images simples (19), puis le nombre d'images animées (0) ;
  - chunk `MAPS` : enregistrements de 15 octets, un mot (numéro), le nom, puis à l'octet 11 le nombre d'images.
- `TXM\ACCPACK.PAK` : les images.

Lecture de `MAPS` : la **place** dans la table = numéro de l'enregistrement moins le numéro du premier (255 = sauté).
Si le nombre d'images vaut 1, une image à cette place ; si le bit 7 est posé, une image animée ; sinon n images
nommées nom + 1 … nom + n (format `%s%d`), aux places suivantes. Dans `ACC_LIST.IFF` :

```
numéro 256   RUNWAY   7 images   places 0 à 6     RUNWAY1 … RUNWAY7
numéro 263   water   10 images   places 7 à 16    water1 … water10
numéro 273   CRATER   1 image    place 17
numéro 274   SKY      1 image    place 18
```

Chaque image est **l'entrée de `ACCPACK.PAK` qui porte le numéro de sa place** (`TextureRecord_LoadFromPakOrFile_BAE1C`
se place sur l'entrée, le nom ne sert pas à la trouver). Une image = largeur et hauteur sur 2 octets chacune, puis un
octet de palette par point (`TextureRecord_ReadImage_BAD4F`) ; les 7 images `RUNWAY` font 120 × 126 points.

**2. Le matériau d'une face** (`TRI_ParseOverlayGeometry_A7710`) : un numéro plus petit que le nombre d'images
simples désigne l'image simple de cette place ; au-delà, une image animée (numéro − nombre d'images simples) ; au-delà
encore, aucune image. La face garde l'image ; « double face » = pas d'image, ou matériau 14 à 17.

**3. Le dessin** (`TriOverlay_RenderRegion_30C62`, comme `TriOverlay_RenderRegion_31BFF` de STRIKE.EXE) : pour chaque
face de la liste, tests du groupe de détail (altitude de l'observateur sous la hauteur du groupe, face dans le rayon du
groupe), puis `Render_FacePipeline_2EEB8`. Celle-ci prend l'image de la face et les **u, v en points de l'image**
(`mov ax, gs:[si+18h]` / `shl ax, 8` : passage en virgule fixe, sans mise à l'échelle). Le découpage et le tracé
eux-mêmes n'ont pas été lus.

**Contrôle sur la piste d'Oahu** : 7 tronçons de 2 triangles, matériaux 6, 5, 4, 3, 2, 1, 0 du nord au sud, u de 0 à
64 et v de 0 à 125. Dans chaque image `RUNWAY`, la piste occupe justement les 64 premières colonnes (le reste est un
fond uni) ; dessinés avec ces règles, les 7 tronçons forment une piste continue, traces de pneus aux deux bouts.

![Les 7 images RUNWAY de ACCPACK.PAK (matériaux 0 à 6)](images/ps_runway_textures.png)

![La piste d'Oahu dessinée avec ces règles, vue de dessus (1 600 m de long, largeur agrandie 2 fois)](images/ps_runway_oahu.png)

**Écart avec libRealSpace** (`SCRenderer`, dessin de `objectOverlay`) : l'image est cherchée par
`area->GetImageByID(tri.color + 255)`, dans les images de `TXMPACK` puis de `ACCPACK`, et une face est texturée si
`color` ≠ 255. Les u, v sont divisés par 128 (`TRI_UV_SCALE`). Pour Pacific Strike, le jeu fait autrement : matériau m
= entrée m de `ACCPACK.PAK` (par la table de `ACC_LIST.IFF`), et u, v en points de l'image, donc divisés par sa largeur
(120) et sa hauteur (126). Avec 128, la bande de piste serait coupée à 60 colonnes au lieu de 64. Ces règles n'ont été
relues que dans PACIFIC.EXE ; Strike Commander n'est pas concerné.

![Oahu : relief (pistes en rouge) et champ « éclairage » des sommets](images/ps_terrain_oahu.png)

![Oahu : vue 3D, couleurs de la palette selon les règles de Strike Commander, sans textures](images/ps_terrain_oahu_3d.png)

Outils : `tools/terrain_map.py` et `tools/terrain_viewer.py` lisent directement `TERRAIN\<nom>.ZIP` ;
`tri_map.read_region_ps` lit une région `.TRI` de Pacific Strike.

### 7.2 Dessin du sol et de l'eau

Lu le 2026-11-05 dans `Render_TerrainPipelineMain_3362C` (seg083, lu en partie : choix de la couleur et de la
texture, envoi), `Render_SkyAndSeaBackground_2D6FC` et `Render_WaterOrSkyPlane_2CDA0` (seg074). Le sommet du sol est
celui de Strike Commander : altitude, éclairage, couleur, texture du 1er triangle (octet 4), texture du 2e (octet 5).

**Le sol, triangle par triangle**

1. Couleur de base = celle du sommet le plus haut, comme Strike Commander.
2. **Nouveau : un triangle de couleur 0 n'est pas dessiné** (`or al, al` / `jnz`, sinon fin du triangle). Strike
   Commander dessine ces triangles ; dans Pacific Strike, la mer n'est pas du terrain, c'est le fond (plus bas).
3. Texture = octet 4 (1er triangle) ou 5 (2e) du premier sommet de la case ; 255 = aucune. Sinon, numéro dans la
   table des textures du sol (images simples, puis animées), comme les matériaux des pistes (§ 7.1).
4. **u, v fixes** : la texture couvre toute la case (1000 m), image de 64 × 64 points (`mov cx, 40h`), avec une marge
   d'un ou deux points :

```
1er triangle : (2, 1)  (63, 1)  (63, 62)
2e triangle  : (0, 1)  (61, 62)  (0, 62)
```

5. **Avec une texture, une seule primitive (type 9 au lieu de 6)** : elle dessine le dégradé éclairé, puis la texture
   par-dessus avec ses couleurs d'origine, sans éclairage ; texel 255 transparent (`rastGouraudTex`, `RAST730B.ASM`
   des sources C). Les numéros 223 et plus passent par un drapeau (`var_578`) qui, dans ce listing, mène aux mêmes
   écritures.

**La table des textures du sol** (`TerrainTextures_LoadTerrainList_A864D`) vient du terrain lui-même : le `FORM TXMS`
de la ressource `TERA` de `OAHU.ZIP` (chunk `INFO` : 255 et 255 ; chunk `MAPS` : enregistrements de 12 octets, mot =
numéro, nom sur 8 octets, octet 11 = nombre d'images), et les images de `TXM\TXMPACK.PAK`. Différence avec la table des
pistes : **la place est le numéro lui-même** (pas de soustraction), et l'image n est l'entrée n de `TXMPACK.PAK`. Les
images ne sont pas chargées d'avance : chaque place est réservée vide, puis l'image est lue au premier dessin
(`TerrainTextures_LoadOnDemand_324D1`, s'il reste au moins 150 000 octets) et libérée quand elle ne sert plus
(`TerrainTextures_ReleaseUnused_32716`). `TXM\TXM_LIST.IFF` a le même format (mêmes numéros : `SNDBCH` 0, `TREBCH` 6…)
mais aucun lecteur n'a été trouvé ; `MOS_LIST.IFF` non plus.

Dans `TXMPACK.PAK` : 106 images de 64 × 64 et 11 de 128 × 128 (entrées 232 à 238 et 251 à 254). Oahu emploie les
numéros 0 à 11, 42 à 59, 216 à 219, 226 à 234, 251 et 252 ; 2 % des triangles seulement ont une texture : côtes,
lisières, ville et port.

**L'eau et le ciel** (`Render_SkyAndSeaBackground_2D6FC`, avant le terrain). Deux réglages, à 0 au départ, basculés
par ALT+R (eau texturée) et ALT+Y (ciel texturé) (`Input_AltKeyDetailToggles_5093D`, codes de touche 19 et 21) :

- ciel texturé coupé : ligne d'horizon et zone de découpe de la vue, comme Strike Commander (couleurs de ce fond non
  relues ici) ;
- ciel texturé : la vue est d'abord remplie de la couleur 166 de la palette, puis un plan `SKY` est dessiné à 8 500 m ;
- eau texturée, observateur sous 4 000 m : un plan d'eau à l'altitude 0, avant le ciel.

Le plan (`Render_WaterOrSkyPlane_2CDA0`) est un carré de ± 800 km centré sur l'observateur, transformé et découpé
comme une face. Ses u, v sont les **coordonnées monde des coins divisées par 16** (eau) ou **par 128** (ciel) : la
texture reste fixe sur le monde quand l'observateur bouge. Image de l'eau : place 7 + n de la table des pistes
(`water1` à `water10`), n avançant de 1 tous les 2 dessins et revenant à 0 après 9 ; image du ciel : place 18 (`SKY`,
256 × 256). Dans `ACCPACK.PAK`, seule `water1` existe (128 × 128) : les entrées 8 à 16 sont vides (adresse marquée
`FF`) ; `sub_7844` se place quand même sur l'entrée suivante, et ce qui est alors lu comme image n'a pas été vérifié.

Contrôle (`tools/ps_ground_render.py`, vue de dessus, mer en couleur 166) : avec ces règles, les textures de côte se
raccordent d'une case à l'autre et Pearl Harbor apparaît avec Ford Island, les quais et la ville.

![Oahu vue de dessus : sol ombré, textures, triangles de couleur 0 non dessinés (mer en couleur 166)](images/ps_ground_oahu.png)

![Pearl Harbor : textures de côte, de ville et de port, 48 points par case](images/ps_ground_pearl.png)

**Pour libRealSpace** : il n'y a pas de classe propre au terrain de Pacific Strike, `RSArea` et le dessin du terrain de
Strike Commander servent tels quels. Leur dessin n'a pas encore été comparé à ces règles (couleur 0, remplacement du
triangle ombré par la texture, u, v fixes, plans d'eau et de ciel, format des images de `TXMPACK.PAK`).

## 8. Objets 3D (essai sur le F4U Corsair)

Essai du 2026-11-05 sur `OBJECTS\CORSAIR.IFF` (« F4U-1A Corsair »). **Format constaté sur les données, pas relu
dans PACIFIC.EXE.** Le `FORM JETP` (vol, armes, dégâts) a les mêmes chunks que Strike Commander ; l'apparence
(`FORM APPR` / `FORM POLY`) change :

| Chunk | Contenu |
|---|---|
| `VERT` | sommets, 3 × i32 ÷ 256 (comme Strike Commander) ; X = envergure, 2e composante = nez, 3e = haut |
| `FORM TRIS` / `FACE` | 8 octets par triangle : type, couleur, 3 × mot sommet |
| `FORM TRIS` / `MAPS` | 16 octets par face texturée : mot face, mot texture, 3 × (mot u, mot v) |
| `FORM QUAD` / `FACE` | 10 octets par quadrilatère : type, couleur, 4 × mot sommet |
| `FORM QUAD` / `MAPS` | 20 octets : mot face, mot texture, 4 × (mot u, mot v) |
| `FORM LINE` / `FACE` | 6 octets par trait : type, couleur, 2 × mot sommet |
| `FORM DETA` / `LVLn` | u32 distance, puis numéros de face ; les faces sont numérotées dans l'ordre des FORM du fichier (traits, puis triangles, puis quadrilatères : constat sur `CORSAIR`, `F4F3`, `VAL`, `BB`), et `ATTR` donne la lettre de forme de chaque numéro ; les listes ne se recouvrent pas : chaque niveau est un modèle complet. Corrigé le 2026-11-13 : la version précédente disait « triangles, puis quadrilatères, puis traits », ce qui décalait toutes les faces du nombre de traits |
| `ATTR` | 9 octets par face : mot numéro, lettre de forme (`T`, `Q`, `L`), masque du niveau de détail (1, 2, 4), octet 4 = 0 ou 1, 4 octets à 0 |
| `FORM TXMS` / `TXMP` | nom (8 octets), largeur, hauteur, un mot (11 088 partout), puis un flux PKWARE DCL de largeur × (hauteur ÷ 2) octets : **une ligne sur deux, chaque ligne affichée deux fois** |
| `FORM TXMS` / `TXMA` | texture animée (`COPROP`, l'hélice) : nom, largeur, hauteur, nombre d'images, 4 octets, puis le flux |

Les faces texturées sont exactement celles de types 6, 7 et 8, comme dans Strike Commander. Dessiné avec les règles
de Strike Commander (`tools/object_render.py`, par `tools/ps_object_render.py`) : le sens des sommets est le même,
et l'objet n'est juste que si l'octet 4 de `ATTR` est pris comme drapeau « face double » (sans lui, la dérive et le
stabilisateur disparaissent) ; ce rôle reste à confirmer dans le code. Le modèle mesure 25 m d'envergure.

Ce format est déjà lu par libRealSpace : `RSEntity` a ses lecteurs pour `QUAD`, `MAPS`, `ATTR` et `TXMA`
(`parseREAL_APPR_POLY_QUAD`, `parseREAL_APPR_POLY_ATTR`, `parseREAL_APPR_POLY_TRIS_TXMS_TXMA`…). Cet essai sert de
rendu de contrôle, pas de proposition.

![F4U Corsair : quatre vues et les niveaux de détail 1 et 2](images/ps_corsair.png)

## 9. Physique : les chunks du FORM DYNM

Lu le 2026-11-05 en comparant les lecteurs de PACIFIC.EXE à ceux de STRIKE.EXE, instruction par instruction. Valeurs
d'exemple : `OBJECTS\CORSAIR.IFF`.

| Chunk | Lecteur (PACIFIC.EXE) | Format du fichier | Corsair |
|---|---|---|---|
| `DYNM` | `AircraftDynamics_ReadMassChunk_B78C0` | inchangé : u32 masse (÷ 256, kg) | 4 025 kg |
| `ATMO` | `AircraftDynamics_ReadAtmoChunk_B7AB1` | inchangé : u32 | 0,699 |
| `STBL` | `AircraftDynamics_ReadStblChunk_B8279` | inchangé : u32 | 0,355 |
| `JDYN` | `JDYN_ReadChunkFields_B8DE8` | inchangé : 73 octets, 28 champs, mêmes tailles, même ordre | voir plus bas |
| `THRS` | `AircraftDynamics_ReadThrustChunk_B81AC` | **changé : 19 octets au lieu de 7** | voir plus bas |

Seule la place des champs dans l'objet en mémoire change (décalés de 17 octets pour la plupart) : sans effet sur la
lecture du fichier. `ATMO` ajoute un champ en mémoire mis à 1,0 avant la lecture (rôle non lu).

**`THRS` dans Pacific Strike** :

```
u32  poussée maximale (÷ 256)            Corsair : 0
u32  NOUVEAU : puissance (÷ 256, ch)     Corsair : 2 350
u8   comme Strike Commander              Corsair : 152
u8   comme Strike Commander              Corsair : 180
u8   plafond (× 100 m)                   Corsair : 112, soit 11 200 m
u32  NOUVEAU (÷ 256)                     Corsair : 50
u32  NOUVEAU (÷ 256)                     Corsair : 45 ; la moitié sert de vitesse plancher
```

![Chunk THRS : Strike Commander et Pacific Strike, valeurs du Corsair](images/ps_thrs_format.png)

**La poussée devient celle d'une hélice** (`Aero_PropellerThrust_4710B`, à la place d'`Aero_ThrottleThrustCurve_4730F`).
Appelée comme dans Strike Commander par le tick physique (`sub_4A8F4`, équivalent de `PhysicsTicks`, puis × gain
moteur) : `poussée = courbe(&jdyn[34], cran)`. Recalculée quand le cran change, sinon une image sur 8. En flottants :

```
P = puissance                                    (THRS, 2e champ)
V = norme de la vitesse de l'avion (m/s)
Vref = JDYN champ 23 (mot, octet 61 du chunk)    Corsair : 197 m/s
si V < 0,65625 × Vref : P = P × k                (k ci-dessous)
si V > Vref           : P = P ÷ 2
hc = JDYN champ 26 (u32 entier, octet 67)        Corsair : 6 098 m
plafond = THRS 5e champ × 100 m                  Corsair : 11 200 m
si altitude > hc : P = P − P × (altitude − hc) ÷ (plafond − hc)
v = max(V, THRS 7e champ ÷ 2)                    Corsair : 22,5 m/s
poussée (N) = 0,8477 × 550 × P ÷ (v × 3,2773) × 4,4453 × cran ÷ 10, bornée à 0
```

![Corsair : poussée de l'hélice plein gaz selon la vitesse et l'altitude](images/ps_prop_thrust.png)

Les constantes sont celles d'une formule en unités anglaises : 550 pied·livre-force par seconde et par cheval,
3,2773 pieds par mètre, 4,4453 newtons par livre-force, rendement de l'hélice 0,8477 (`mov [bp+var_8], 22600h`,
`472h`, `347h`, `0D9h`). Le facteur k ne s'applique qu'à basse vitesse : 1,047, 1,074 ou 1,098 selon l'option `Flight Model:`
(`word_7CB07` : `Ace`, `Veteran`, `Rookie`) pour l'avion du joueur (`word_7CADA`) ; 0,898, 0,949 ou 1,0 selon l'option
`Enemy AI:` (`byte_7CB11`) pour un objet dont l'octet +81 vaut 255 (objets non identifiés) ; aucun facteur sinon
(§ 9.2).

Non utilisés par cette fonction : la poussée maximale de `THRS`, ses deux premiers u8 (152 et 180 pour le Corsair ; le premier est lu dans une variable qui ne sert pas) et son 6e champ (u32, 50), qui sert au sol : c'est la vitesse (m/s) sous laquelle le nez est rabattu de 20 °/s² (Aero_ApplyGroundEffect_48C43 ; F4F3 : 40, F4F4 : 41, Corsair : 50). Strike Commander prend pour cela le champ 17 de JDYN.

**Les champs 23 et 26 de `JDYN`.** Ce sont deux valeurs à la même place dans le chunk des deux jeux : le champ 23 est un
mot à l'octet 61, le champ 26 un u32 à l'octet 67. Ce qui change, c'est le code qui les lit :

- dans Strike Commander, seule l'IA les lit, jamais la physique du joueur (PHYSICS.md) : champ 23 = vitesse maximale de
  poursuite (500 par défaut), champ 26 = seuil de portée (11 005 par défaut) ;
- dans Pacific Strike, la poussée les lit : champ 23 = vitesse de référence (197 m/s pour le Corsair ; sous 65 % de cette
  vitesse la puissance reçoit le facteur k, au-dessus elle est divisée par 2), champ 26 = altitude à partir de laquelle
  le moteur perd de la puissance (6 098 m, soit 20 000 pieds, pour le Corsair ; baisse en ligne droite jusqu'au plafond
  de `THRS`).

Pour libRealSpace : en lisant un `JDYN` de Pacific Strike, ces deux champs servent à la poussée. Non vérifié : si l'IA
de Pacific Strike les lit encore comme dans Strike Commander.

### 9.1 Le reste du modèle de vol

Lu le 2026-11-05. Méthode : chaque fonction du modèle de vol de PACIFIC.EXE (seg112 à seg114) a été appariée à sa
voisine de STRIKE.EXE par la suite de ses instructions, puis comparée constante par constante, en compensant le
décalage des champs de `JDYN` en mémoire. Les fonctions qui changent ont été lues. Les valeurs sont en flottants,
angles en degrés, vitesses en m/s.

**Inchangé** (même calcul que Strike Commander, `PHYSICS.md`) : angles d'incidence et de dérapage
(`Aero_FlowAngle_AoA_46922`, `Aero_FlowAngle_Sideslip_469CA`), pression dynamique (`Aero_DynamicPressure_46C16`),
densité de l'air selon l'altitude (`Atmosphere_AirDensityAtAltitude_46C8D`), incidence avec calage
(`Aero_ComputeAoAWithTrim_47DBA`), traînée des aérofreins et du train (`Aero_ComputeDragFromFlags_47D30`), roulis et
lacet (`Aero_RollCommand_48C92`, `Aero_YawCommand_48F55`, `Aero_MaxRollRate_4B590`), intégration de la position et
des vitesses angulaires, consommation de carburant, pilote automatique (`Autopilot_BankForTurn_49AF0`,
`Autopilot_NosePitchRelax_49925`). `Autopilot_FlyToPointKinematic_49CB8` a la même suite d'instructions mais d'autres
constantes (non relu).

**1. Consigne de tangage : plus de loi de charge** (`Aero_ComputeAoACommand_48964`). Strike Commander calcule
l'incidence voulue à partir d'un facteur de charge (masse, pression dynamique, cosinus du tangage, facteur 1,5).
Pacific Strike commande l'incidence directement :

```
si bit 5 des drapeaux, ou q < 1 : consigne = 0
m = manche longitudinal ÷ 16 ; m ÷ 2 si le manche est poussé (Strike Commander : ÷ 3)
m = m × gain de la gouverne de profondeur
si décrochage (bit 6) : m = 0
α_max = JDYN champ 20 (octet 58 du chunk)          Corsair : 20°
manche hors du neutre : consigne = α_max × m
manche au neutre       : incidence actuelle gardée telle quelle
borne finale : ± α_max × gain de la gouverne de profondeur
```

![Corsair : incidence voulue selon le manche](images/ps_aoa_command.png)

Un cas particulier du joueur (`byte_7CEF8` = 4 et `dword_7977E` = 1,0) ajoute le calage à la consigne ; non identifié.

**2. Portance : décrochage aussi par la vitesse** (`Aero_ComputeLiftAndSideForce_47E1E`). Le décrochage (portance
nulle, alerte) a lieu si |α| dépasse l'incidence de décrochage, comme Strike Commander, **ou si la vitesse passe sous
la vitesse de décrochage** : partie entière du dernier champ de `THRS` (Corsair : 45 m/s), un huitième de moins quand
le bit 1 des drapeaux est posé. Il ne touche que le joueur, et pas en `Flight Model: Rookie` (`word_7CB07` = 2). Force latérale :
coefficient ÷ 8 au lieu de ÷ 4. Pour le joueur, hors `Rookie`,
elle est aussi nulle sous la vitesse du champ 24 de `JDYN` (mot, octet 63, m/s).

**3. Traînée** (`Aero_ComputeDragWithFeedback_481AB`) : même formule, sauf selon l'option `Flight Model:` (`word_7CB07`) : la part de
l'incidence au-delà de (calage + 1) compte × 0,797 (incidence négative) ou × 0,656 (positive) à 1, × 0,5 ou × 0,328 à 2.

![Corsair : incidence comptée dans la traînée selon Flight Model: (Ace, Veteran, Rookie)](images/ps_drag_alpha.png)

**4. Somme des forces** (`Aero_SumLinearForces_486B5`) : identique, sauf quand le bit 5 des drapeaux est posé.
Strike Commander met alors poussée et portance à zéro ; Pacific Strike divise la poussée par 512, garde la portance et
compte la traînée deux fois.

**5. Asservissement d'attitude** (`Aero_ComputeForcesMain_47600`) : incidence et dérapage forcés à ± 90° aussi en
décrochage, pour les objets dont le type ([objet+2] & 6Fh) vaut 4Eh (les avions : le porte-avions fait le même test sur l'avion du joueur qui touche le pont) ; Strike Commander ne le fait
que quand le flux vient de l'arrière.

**6. Le tick** (`PhysicsTicks_4A8F4`) garde l'ordre de Strike Commander et ajoute :

- **départ d'un aérodrome** (variable 667 de la table commune, § 2.1, posée seulement par `PRLH-M1`) : pour le
  joueur, sous 20 m/s, il est mis au sol et le niveau du sol vient de `dword_776A2` (120 m s'il est sous 10 m). Sans
  cette variable, le seuil de décollage ajoute la hauteur du pont (33 m, chunk `CARD`) : voir `IMPL_PORTE_AVIONS.md` ;
  le nom « porte-avions » donné ici le 2026-11-05 était faux (corrigé le 2026-11-13) ;
- **commandes** : les touches posent les bits des drapeaux (aérofreins, volets avec un son, train, compteur à 3
  positions), chacune bloquée si l'organe est détruit ;
- **première image** : train sorti si l'avion est à l'arrêt, sinon manette au cran 4 ;
- **vitesse plafonnée** à 2 × Vref (champ 23 de `JDYN` ; Corsair : 394 m/s) ;
- **roulage** : lacet imposé par le manche sous **25 m/s** (Strike Commander : 40 m/s), même formule ;
- **roulette de queue** : au sol, le tangage du nez est ramené vers **10°** : remis d'un coup à 10° à l'arrêt s'il
  sort de 10 ± 0,5°, mené vers 10° à au plus 0,5 °/s sous 20 m/s. Ces trois valeurs sont fixes, pas lues dans le fichier.

![Corsair : tous les seuils de vitesse du modèle de vol](images/ps_speed_marks.png)

**Les deux options de difficulté** sont `Flight Model:` (`word_7CB07`) et `Enemy AI:` (`byte_7CB11`) de l'écran des
options, avec les valeurs `Ace`, `Veteran`, `Rookie` (détail au § 9.2). `Flight Model:` donne au joueur plus de
puissance à basse vitesse, moins de traînée à forte incidence, et en `Rookie` supprime son décrochage.

Hors du modèle de vol de l'avion : seg111 (code sans équivalent dans STRIKE.EXE) traite des objets au sol ou des
navires (`GroundObj_AccelerateToCruise_43156`, file radio).

### 9.2 Implémentation prévue : `PSEntity` et `PSPlane`

Proposition de Rémi : comme `PSArea` (§ 7), la lecture et la physique propres à Pacific Strike vont dans des classes
dérivées, sans test sur la taille des structures dans les classes de Strike Commander. Relevé dans libRealSpace (version
80e360a) avant d'écrire quoi que ce soit.

**`PSEntity`, dérivé de `RSEntity`** : lecture des données.

- Aujourd'hui `RSEntity::parseREAL_OBJT_JETP_DYNM_THRS` teste la taille du chunk (`size == 6 || 7 || 8`, puis
  `size == 19 || 20`) et, pour Pacific Strike, fabrique la poussée par `ReadInt24LEByte3() * 15` à partir du champ
  puissance. C'est ce test que `PSEntity` supprime : `RSEntity` garde la lecture de Strike Commander (7 octets),
  `PSEntity::parseREAL_OBJT_JETP_DYNM_THRS` lit les 19 octets de Pacific Strike (§ 9) : poussée maximale, puissance, les
  3 octets, puis les deux derniers u32 (le dernier = vitesse de décrochage, sa moitié = plancher de la poussée).
- `JDYN` se lit à l'identique : rien à remplacer. Les champs 23 et 26 sont rangés aujourd'hui dans `ai_speed_max` et
  `ai_engage_range` ; pour Pacific Strike ce sont aussi Vref et l'altitude de rétablissement du moteur (§ 9).
- À changer dans `RSEntity.h` : `parseREAL_OBJT_JETP_DYNM_THRS` est `private` et non virtuelle ; la passer `virtual` et
  `protected` (le `std::bind(&RSEntity::parseREAL_OBJT_JETP_DYNM_THRS, this, …)` de `parseREAL_OBJT_JETP_DYNM` appelle
  alors celle de `PSEntity`). Strike Commander garde le même code.
- Création : `SCMission::createEntity()` est déjà virtuelle (`return new RSEntity();`) ; `PSMission` la remplace et
  rend un `PSEntity`.
- Les objets 3D (`QUAD`, `MAPS`, `ATTR`, `TXMA`) sont déjà lus par `RSEntity` (§ 8) : rien à faire.

**`PSPlane`, dérivé de `SCJetpPlane`** : la physique. `SCJetpPlane` est le modèle corrigé d'après STRIKE.EXE
(`IMPL_SCJETPPLANE_CORRECTIONS.md`) ; `PSMission` crée aujourd'hui des `SCJdynPlane`, qui n'utilisent pas les champs de
`JDYN` lus dans le jeu. `PSMission` créerait des `PSPlane` à la place. Toutes les méthodes visées sont déjà virtuelles
dans `SCPlane` et remplacées par `SCJetpPlane`. Ce que chaque méthode de `PSPlane` change (§ 9 et § 9.1) :

| Méthode de `SCJetpPlane` | Dans `PSPlane` |
|---|---|
| `computeThrust` | poussée de l'hélice : puissance, Vref, altitude de rétablissement, plafond, plancher de vitesse (`Aero_PropellerThrust_4710B`) ; le plafond du cran par le gain moteur et l'arrêt sans carburant restent |
| `computeLift` | décrochage aussi sous la vitesse de décrochage (7/8 avec le bit 1) ; force latérale × 0,125 au lieu de 0,25 ; pas de décrochage avec l'option de difficulté à 2 |
| `computeDrag` | part de l'incidence au-delà de (calage + 1) réduite selon l'option de difficulté |
| `processInput` | consigne d'incidence directe (`α_max × manche`, ÷ 2 en poussant) au lieu de la loi de charge ; roulage au manche sous 25 m/s au lieu de 40 |
| `updateVelocity` | vitesse plafonnée à 2 × Vref |
| `checkStatus` | au sol : nez ramené vers 10° (roulette de queue) ; départ d'un aérodrome (variable 667) ; pont du porte-avions (`IMPL_PORTE_AVIONS.md`) |

Ce que la classe aura besoin de connaître (trouvé le 2026-11-05) :

- **les options du vol**, réglées dans l'écran des options (`Options_FlightOptionsScreen_9EADA`, libellés de
  PACIFIC.EXE) ; chaque option est un champ du bloc de réglages qui commence à `dword_7CAE4` :

| Libellé | Variable | Valeurs | Effet lu |
|---|---|---|---|
| `Flight Model:` | `word_7CB07` | 0 `Ace`, 1 `Veteran` (défaut), 2 `Rookie` | puissance du joueur à basse vitesse, traînée à forte incidence, pas de décrochage en `Rookie` (§ 9, § 9.1) |
| `Enemy AI:` | `byte_7CB11` | 0 `Ace` (défaut), 1 `Veteran`, 2 `Rookie` | compétences des pilotes de l'IA divisées par 1, 2 ou 4 (`PilotProfile_RescaleSkillByEnemyAI_11E79`) ; puissance de certains avions × 0,898 / 0,949 / 1,0 |
| `Easy Landings` | `byte_7CB09` | oui / non | contrôles du posé sautés : l'avion est posé directement (`Landing_CheckTouchdown_B1790`) |
| `Sky Texture` | `byte_7CAFE` | oui / non | plan de ciel texturé (§ 7.2) |
| `Water Texture` | `byte_7CAFF` | oui / non | plan d'eau texturé (§ 7.2) |

  `Flight Model:` et `Enemy AI:` retirent chacune 0,098 (`Veteran`) ou 0,199 (`Rookie`) au multiplicateur de score.

- **la hauteur sous le joueur** (`dword_776A2`) : recalculée à chaque image (`Player_UpdateFrameState_2362F`) par
  `Ground_HeightUnderPoint_3664D`, la même fonction qui donne le sol des autres avions dans le tick. Elle part de
  l'altitude du terrain, puis parcourt une liste d'au plus 4 blocs rangée dans le monde (ajoutés par `sub_365C6`,
  remplis par `sub_3631A`, qui gère les tuiles de terrain et le brouillard) : si l'avion est dans la boîte d'un bloc,
  elle rend la hauteur lue dans la grille du bloc (`sub_32021`).
  **Correction du 2026-11-13** : cette liste n'est pas le pont du porte-avions, contrairement à ce qu'écrivait ce
  paragraphe. Le pont vient du contact de l'avion avec le navire (`Aircraft_ContactWithObject_3CA69`, chunk `CARD`) :
  voir `IMPL_PORTE_AVIONS.md`. La variable 667 n'est posée que par `PRLH-M1` (départ d'un aérodrome à terre).

Le code sera écrit après la relecture de cette section (fichiers complets de libRealSpace modifiés, comme pour les
missions).
## 10. IA : les valeurs du chunk `GOAL` (lu le 2026-11-13)

Le chunk `GOAL` du profil (`/PROF/_AI_/GOAL`) est une liste d'au plus 9 octets. Le chargeur
`PilotProfile_LoadFromPROF_843EA` lit chaque octet ; `PilotProfile_GoalHandlerFromValue_84AA0` le traduit en
gestionnaire, rangé dans une liste d'emplacements de 8 octets de l'entité (`[entité+363]`). À chaque tick,
`AI_TopLevelThink_B0C4` appelle ces gestionnaires dans l'ordre du fichier et s'arrête au premier qui renvoie
« j'ai agi » (`call dword ptr es:[bx+16Bh]`, puis `or al, al / jnz`). Au sol, comme dans Strike Commander,
`Goal_ExecuteObjective_C9E4` est appelé directement, sans la liste.

| Valeur | Ce que fait le chargeur | Gestionnaire | Comparé à Strike Commander |
|---|---|---|---|
| 1 | octet `[entité+505]` = 1, pas d'emplacement | — | Strike : emplacement vide. Lecteur de `[entité+505]` pas trouvé par recherche de motifs ; rôle non établi |
| 2 | emplacement | `Goal_ExecuteObjective_C9E4` | même rôle que `Goal_ExecuteAction` (ordre en cours du script) |
| 3 | emplacement | `Goal_WanderRandom_D001` | même algorithme que `Goal_WanderRandom` |
| 4 | emplacement | `AI_BehaviorStateMachine_B968` | même tournoi pondéré sur `MVRS` qu'`AI_BehaviorStateMachine` |
| 5 | emplacement | `Goal_MoraleReaction_B712` | seule la fuite existe (détail plus bas) |
| 6 | erreur 32 776, emplacement vide | — | n'existe pas ; aucun profil de `PACIFIC.DAT` ne l'utilise |
| 7 | emplacement | `Goal_FollowLeaderInFormation_C91C` | nouveau : suivre le chef tant que l'avion est « en formation » |
| 8 | emplacement | `Goal_FollowLeader_C93E` | nouveau : suivre le chef |
| 9 | octet `[entité+359]` = 1, pas d'emplacement | — | nouveau : règle de recherche de cible (détail plus bas) |

Table des gestionnaires : 8 octets par valeur à partir de dseg 76B10 (pointeurs far), lue dans `source/pacific.asm`
parce que le segment de données n'est pas dans les fichiers annotés.

### 10.1 Le chef et l'octet « en formation »

- **Le chef** est rangé dans `[entité+305]` par l'ordre 179 de `Goal_SetObjective_C2A8` (cas `loc_C676`). Cet ordre
  est passé au chargement de la mission avec l'allié par défaut du `PART` (seg125 : `push 0B3h` puis
  `call dword ptr [bx+8Ch]`). C'est le même mécanisme que dans Strike Commander (`IMPL_MISSION_PART.md` § 1.1).
- **Dans Pacific Strike, l'ordre `OP_SET_OBJ_FOLLOW_ALLY` ne fait rien dans `Goal_SetObjective_C2A8`** : sa valeur
  est dans la table `word_C6E8` (9ᵉ entrée), et son cas saute directement à la fin (`loc_C6C2`), sans écrire de
  cible ni d'ordre. Le suivi du chef passe par les `GOAL` 7 et 8.
- **L'octet « en formation » `[entité+357]`** (nom donné d'après ce qui le lit et l'écrit : la condition du `GOAL` 7,
  la fuite et le message « Here I come! » le remettent à 0) vaut 1 à la création de l'entité (`sub_84CE8`). Il est remis à 1 par
  `AI_JoinFormation_E36E` et mis à 0 par `AI_LeaveFormation_E39C`, par la fuite (`AI_FleeHome_E8E5`), par
  `Targeting_AcquireTarget_FF8B` (voir 10.3) et par les ordres radio du joueur (`AI_PlayerRadioCommand_E3CA`, § 10.5).

**`GOAL` 8, `Goal_FollowLeader_C93E`** :
```
si pas de chef : renvoie 0
si le chef est détruit (bit 5 de l'octet +146 de son objet monde) : efface le chef, renvoie 0
Formation_UpdateTight_FA7E(entité)          ; formation serrée, § 10.5
si pas accroché ([entité+353] = 0) :
    comportement en cours (méthode +12), ou sinon Goal_FormationFlight_D2AC(entité)
renvoie 1
```
**`GOAL` 7, `Goal_FollowLeaderInFormation_C91C`** : le `GOAL` 8, seulement si `[entité+357]` ≠ 0 ; sinon renvoie 0
et le gestionnaire suivant prend la main.

Dans la liste la plus fréquente, `5 7 2 8 4 3 1 9` (9 profils sur 26), le 7 passe avant l'ordre du script (2) et
le 8 après : un avion en formation suit son chef avant d'exécuter l'ordre ; hors formation, il exécute l'ordre,
et ne suit son chef que si l'ordre n'a rien donné.

### 10.2 `GOAL` 5 : la fuite

`Goal_MoraleReaction_B712`, au plus toutes les 5 s :
```
moral = AI_ComputeMorale_EC40(entité)        ; 2 bon, 3, 4, 5 panique (seuils 80, 50, 25)
si moral = 5 et Math_RandomScale_56C2F(36) = 1 et [entité+309] ≠ 2 :
    message radio 8 au joueur                ; JESTER : « Heading for home. Sorry to leave you like this... »
    AI_FleeHome_E8E5(entité)                 ; quitte la formation, ordres du script refusés, vol vers un point 1000 m plus haut
renvoie 0
```
Différences avec `Goal_MoraleReaction_878F` de Strike Commander : seul le moral 5 compte (pas le 4), une chance
sur 36 par évaluation, aucun test de camp, et aucune des autres branches (retournement contre le joueur, prise
d'initiative, appel à l'aide). Il renvoie toujours 0 : il n'empêche jamais les gestionnaires suivants de tourner.

### 10.3 `GOAL` 9 : quand chercher une cible

`[entité+359]` est lu par `Targeting_MayAcquireTarget_FF05` et `Targeting_AcquireTarget_FF8B`, la recherche de
cible aérienne appelée par `AI_TopLevelThink_B0C4`. La règle dépend du **rôle de l'avion**, octet 5 du chunk `JINF`
de son fichier objet (lu par le chargeur de `JINF`, ovr307 : 4ᵉ champ, `mov es:[bx+65h], al`) :

| Rôle `JINF` | Avions de `PACIFIC.DAT` |
|---|---|
| 0 | HELLDIVE, JUDY, SBD, VAL |
| 1 | JILL, KATETORP, TBD, TBF |
| 2 | BETTY, EMILY, KATE |
| 3 | BEARCAT, CLAUDE, CORSAIR, F4F3, F4F4, FRANK, GEORGE, HELLCAT, HELLCAT2, ZERO, ZERO5, ZEROF |
| 4 | BAKA, ZEROK |

`Targeting_MayAcquireTarget_FF05` :
```
si rôle = 3 :
    peut chercher, sauf si GOAL 9 et en formation
sinon :
    peut chercher si touché ([entité+506]) et en formation et GOAL 9
    ou si touché et sérieusement endommagé (DamageSys_IsSeriouslyDamaged_41612)
```
Puis `Targeting_AcquireTarget_FF8B`, si la recherche est permise, pour un avion de rôle autre que 3 en formation
avec `GOAL` 9 : il quitte la formation (`[entité+357]` = 0), envoie le message radio 18 au joueur (JESTER :
« Here I come! ») et ne cherche sa cible qu'au tick suivant.

Donc, avec `GOAL` 9 : un chasseur ne chasse pas tant qu'il est en formation ; un autre avion en formation qui est
touché rompt la formation pour se défendre. « Touché » = `[entité+506]`, mis à 1 par `AI_RecordHit_BAC4` quand
l'entité est atteinte par un objet de type 6 (avion), 8 ou 13.

### 10.5 Suite de la lecture : formation, ordres radio, recherche de cible

**Vol vers le chef, `Goal_FormationFlight_D2AC`** (appelée par le `GOAL` 8) :
```
si le chef vole à plus de 333 m au-dessus du sol :
    nœud de formation (objet [entité+204], méthode +8) : chef, poste [entité+310], 2 s
    ; poste : posé par l'ordre 180, (300, 0, 0) m à la création ; sa 1re composante (côté)
    ; prend le signe du côté où se trouve déjà l'avion (Math_HeadingDelta_A41D)
sinon :                                    ; chef au sol ou au décollage
    navigation (objet [entité+192]) vers le chef + 1000 m d'altitude,
    vitesse = nez du chef × 200 + vitesse du chef
```
Aucune mission ne contient les instructions 177 à 181 (relevé sur les 51 missions) : dans les données, le poste
[entité+310] reste donc (300, 0, 0).

**Formation serrée, `Formation_UpdateTight_FA7E` et `Formation_TightFollowKinematic_F02F`.** Appelée par le
`GOAL` 8 avant le vol vers le chef. L'avion « s'accroche » quand il est en formation, intact, que le chef vole,
qu'il ne cherche pas de cible et que l'écart de cap entre son nez et celui du chef est inférieur à 15°. Accroché
(`[entité+353]` = 1), **il n'est plus piloté par le modèle de vol** : la fonction écrit directement son
orientation et sa vitesse dans l'objet monde (méthodes +64 et +84).
- orientation = moyenne des 32 dernières orientations du chef ;
- vitesse = moyenne des 32 dernières directions du chef × le pas du chef, plus un rattrapage vers le poste, borné
  à 20 × dt (50 × dt si le poste est à plus de 750 m et derrière) ;
- **poste = champ « formation » du `PART` de l'avion** (JESTER : 200, −50, 20), tourné par l'orientation du chef.
  C'est la seule lecture de ce champ trouvée : l'ordre `OP_SET_OBJ_FOLLOW_ALLY` le calcule aussi
  (`MissionScript_CallNativeHandler_53B0B`, cas `loc_53E42`), mais `Goal_SetObjective_C2A8` ne le garde pas.

**Ordres radio du joueur, `AI_PlayerRadioCommand_E3CA`.** Les codes sont ceux du chunk `ASKS` de `PLAYER.IFF`. Les
répliques sont les numéros du chunk `MSGS` du pilote ; ici, les textes de JESTER :

| Code | Ordre (`ASKS`) | Ce que fait l'ailier |
|---|---|---|
| 100 | Request status | réplique d'état (`AI_StatusReportMessage_EDC7`) |
| 101 | Request Takeoff | réplique 0 « I don't think so. » |
| 102 | Request Landing | réplique 0 |
| 103 | Break formation | voir le bloc 103 sous le tableau |
| 104 | Form on me | réplique 1 « Agreed. » et `AI_JoinFormation_E36E` ; refusé en fuite (8) ou déjà en formation serrée |
| 105 | Attack target | voir le bloc 105 sous le tableau |
| 106 | Return to base | accepté (8, `AI_FleeHome_E8E5`) seulement si carburant bas, très endommagé, désarmé ou en panique ; sinon 0 |
| 107 | Help me! | voir le bloc 107 sous le tableau |
| 108 | Begin radio silence | réplique 1, puis silence radio (`[entité+354]` = 1) |
| 109 | End radio silence | réplique 1, fin du silence radio |
| 110 | Request Barrier | réplique 0 |

103 « Break formation » :
```
en fuite                                  : réplique 8
pas d'adversaire actif (byte_776A0 = 0)   : réplique 1, AI_LeaveFormation_E39C
réplique d'état 4 ou 29                   : cette réplique, reste en formation
sans canon et sans arme pour l'objectif   : réplique 5, reste en formation
sinon                                     : AI_LeaveFormation_E39C, réplique 18 (byte_776BA) ou 1
```
105 « Attack target » (cible désignée par le joueur) :
```
en fuite                    : réplique 8
réplique d'état 4 ou 29     : cette réplique
cible au sol, pas amie      : cible au sol, ordres du script refusés ([entité+355] = 1), réplique 18, quitte la formation
avion du camp adverse       : cible aérienne, ordres du script refusés, réplique 1, quitte la formation
sinon                       : réplique 0
```
107 « Help me! » :
```
en fuite                    : réplique 8
réplique d'état 4 ou 29     : cette réplique
sans munitions de canon     : réplique 5
word_7CAE2 non nul          : il devient la cible aérienne, quitte la formation, réplique 0
sinon                       : réplique 14 « Hey, what's wrong with you? »
```
Le rôle de `word_7CAE2` n'est pas établi. Les répliques de ces ordres sont envoyées même en silence radio (argument
« forcé » de `Radio_SendMessage_EA0E`).

**Réplique d'état, `AI_StatusReportMessage_EDC7`** (la dernière condition vraie l'emporte) :
```
2  A-OK
6  en panique
29 sérieusement endommagé (DamageSys_IsSeriouslyDamaged_41612)
30 sans arme pour son objectif au sol
5  sans munitions de canon
4  carburant < 55 % (AI_FuelPercent_EFF3)
8  en fuite
```

**Discipline et panique.** `AI_DisciplineCheck_E9FB` rend toujours 1. `AI_IsPanicking_EF13` (moral 5, adversaires
actifs et indiscipliné) rend donc toujours 0 : les branches « panique » des ordres radio ne jouent jamais.

**Recherche de cible selon le niveau du pilote.** `PilotProfile_LoadATRB_11CC8` calcule un niveau à partir du 5ᵉ
octet d'`ATRB` : 2 s'il dépasse 12, 1 s'il dépasse 6, sinon 0 (recalculé selon l'option « Enemy AI » par
`PilotProfile_RescaleSkillByEnemyAI_11E79`). Le profil est rangé à l'entité +26 (`sub_84340`), et le niveau est
l'octet lu par `Targeting_AcquireTarget_FF8B` :

| Niveau | Recherche |
|---|---|
| 0 | seulement si touché : `Targeting_SelectBestTarget_BEB6` |
| 1 | seulement si touché : `Targeting_BestAttacker_101C0` |
| 2 | toujours : `Targeting_BestAttacker_101C0` |

`Targeting_BestAttacker_101C0` ne retient que les avions ennemis qui visent l'entité (ou dont l'octet +6 de
l'entité vaut 2) à moins de 2000. Score :
```
2000 − distance
+ (60 − écart d'angle) × 200   si l'écart d'angle < 60°
moitié                         si l'avion candidat n'est pas un chasseur
```

`Targeting_SelectBestTarget_BEB6` est aussi la recherche du `GOAL` 4 quand il n'a pas de cible. C'est un tournoi
sur tous les avions et, si l'avion a une arme du masque 119, sur les objets au sol. Bonus pour un objet au sol :

| Condition | Points |
|---|---|
| objet au sol | 5 |
| je ne suis pas un chasseur | 20 |
| à moins de 5000 | 5 |
| cible sol déjà choisie (`[entité+497]`) | 10 |
| cible imposée (`[entité+499]`) | 70 |
| cible de l'ordre (`[entité+291]`) | 40 |

Bonus pour un avion (refusé hors niveau 2 si l'écart d'angle dépasse 140°) :

| Condition | Points |
|---|---|
| candidat chasseur | 25 |
| candidat chasseur à moins de 2000 | 10 |
| candidat chasseur à moins de 2000 et écart d'angle < 30° | 50 |
| candidat en fuite | −25 |
| je ne suis pas chasseur et écart de cap > 90° | −50 |
| je ne suis pas chasseur et mon rôle n'est pas 0 | −40 |
| je suis chasseur et le candidat est le joueur | rand % 10 − 5, si positif |
| à moins de 4000 | 2 |
| à moins de 45 000 | 2 |
| a touché l'entité (`[entité+503]`) | 10 |
| cible aérienne actuelle (`[entité+501]`) | 15 |
| cible imposée (`[entité+499]`) | 70 |
| cible de l'ordre (`[entité+291]`) | 25 |

Rien trouvé et camp 255 : le joueur. Les distances sont comparées telles quelles à 2000, 4000, 5000 et 45 000
(valeurs du jeu, unité non vérifiée).

**Octet du `GOAL` 1 (`[entité+505]`).** Aucun accès trouvé dans les fichiers annotés ni dans `source/pacific.asm`,
en dehors de son écriture par le chargeur et de sa remise à 0 à la création. Rôle non établi.

### 10.4 Pour libRealSpace

`SCAIBrain::runGoalSelectors` traite 1 à 5 comme dans Strike Commander et saute 6 à 9 (`default: continue`).
Pour Pacific Strike, il manque :
- le suivi du chef (7 et 8), avec la formation serrée pilotée directement et le poste lu dans le `PART` (§ 10.5) ;
- la règle de recherche de cible (9) et le choix de la recherche selon le niveau du pilote (§ 10.5) ;
- les ordres radio du joueur avec les répliques de Pacific Strike (§ 10.5).

La valeur 5 diffère (fuite seule), et 1 n'est pas un simple emplacement vide (rôle non établi).

## 5. Rapport avec libRealSpace

- `PSGameFlowParser::parseOpCode` : les longueurs sont celles du code pour 0, 6, 7, 9, 10, 35 et 36 (2 octets).
  Une commande absente de sa table n'est pas ajoutée à la liste (`continue`) et son argument n'est pas sauté :
  c'est le cas de 5, 11, 25, 37, 38, 40 et 41, présentes dans les données.
- `PSGameFlowParser::parseRequBytes` : 3 octets, comme le code.
- Commandes de conversation à ajouter : `IF_FLAG`\*, `ELSE`\*, `ENDIF`\*, `GROUP_SHOT_COMMANDER`\*.
- `PSConvPlayer::SetArchive` découpe les répliques en cherchant le mot 65 535 : le code lit chaque champ à sa place
  (tableau du § 4.2), et le mot 65 535 est le numéro de voix absent, pas une marque de fin.

## Dégâts d'un avion par les obus (sources C : `STR5057.CPP`, `STR3A6D.CPP`, `STR4F25.CPP`, `OV745C.CPP`)

- **Touche** (`nearTarget`, `hitParts`) : le trajet de l'obus pendant l'image est comparé aux boîtes du chunk `EXTE`, dans le repère
  de l'avion. Il faut toucher une grande boîte (`*FUSE`, `*WING`, `*TAIL`) puis une partie de ce groupe ; la première partie touchée
  dans l'ordre du fichier est retenue. Les groupes sont l'octet qui suit chaque nom du chunk `NAME` d'`OBJECTS\EXTENTS.IFF`.
- **Répartition** (`Damage::apply`) : le blindage de la partie absorbe d'abord, puis ses systèmes à partir d'un système tiré au hasard ;
  le reste passe à la partie suivante du fichier s'il vaut au moins 6 points. Un coup de 6 points ou moins est ignoré si le blindage a
  encore 150 points, divisé par 4 à partir de 100, par 2 à partir de 50.
- **Perte** (`Damage::health`) : dégâts en pourcentage du total au moins égaux au dernier mot du chunk `JINF`, ou système `PLAYER` détruit.
- **Départ d'un obus** (`ShotList::fire`) : vitesse du 1er champ d'`INFO` (FORM `TRCR`) plus celle de l'avion, dispersion du 3e champ en m/s
  sur chaque axe, moins la partie entière de l'écart latéral du canon (les tirs convergent à 1 s de vol).

| Partie | Groupe | Blindage |
|---|---|---|
| `FFUSE` | `*FUSE` | `FARMOR` |
| `FENGINE` | `*FUSE` | `FEARMOR` |
| `FCOCKPIT` | `*FUSE` | `FCARMOR` |
| `WWINGL` | `*WING` | `WLARMOR` |
| `WWINGR` | `*WING` | `WRARMOR` |
| `TRUDDER` | `*TAIL` | `TRARMOR` |
| `TELEV` | `*TAIL` | `TEARMOR` |

Dans libRealSpace : `PSMission::selectHitZone`, `PSMission::damagePlane`, `PSPlane::takeZoneDamage`, `PSPlane::gunInitialVelocity`.

## Bombes, torpilles et navires (sources C : `STR36FA.CPP`, `STR4BBE.CPP`, `STR44AA.CPP`, `STR3A6D.CPP`, `STR44FD.CPP`, `STR44FDT.CPP`)

- **Bombe, roquette** : choc direct = mot du chunk `DAMG` de l'arme, sur la partie touchée ; puis souffle = 2e mot du chunk `EXPL`, dégressif
  jusqu'au rayon (1er mot), mesuré depuis la surface de l'objet. Le souffle touche la première partie trouvée dans l'ordre du fichier.
- **Torpille** (`TypeT`, `ObjT`) : chunk `RTRP` = mot durée de course (s), u32 vitesse (m/s). Sur l'eau elle court à 1 m de hauteur ; elle
  disparaît à la fin du temps ou en atteignant la terre ; lâchée sur la terre, elle explose.
- **Navire** (`ObjShip::checkDamage`) : chaque système `HRSIDE` ou `HLSIDE` détruit ajoute un pas de gîte (vers son côté) et un pas
  d'enfoncement. Le navire coule quand l'enfoncement atteint le 1er champ de `SHPD`, chavire quand la gîte atteint le 2e.
- **Objet au sol** (`Type::step`) : détruit quand le total des dégâts atteint le mot du chunk `DAMG` ; 65 535 = indestructible.

| Champ de `SHPD` | Type | Rôle |
|---|---|---|
| 1 | mot | enfoncement auquel le navire coule |
| 2 | mot | gîte à laquelle il chavire (degrés) |
| 3 | u32 ÷ 256 | profondeur maximale en chavirant (m) |
| 4 | u32 ÷ 256 | enfoncement en chavirant (× 10 m/s) |
| 5 | u32 ÷ 256 | gîte en chavirant (× 10 degrés/s) |
| 6 | u32 ÷ 256 | profondeur à laquelle le navire qui coule disparaît (m) |
| 7 | u32 ÷ 256 | enfoncement en coulant (× 40 m/s) |
| 8 | u32 ÷ 256 | inclinaison maximale en longueur (degrés) |
| 9 | u32 ÷ 256 | inclinaison ajoutée à chaque image (degrés) |
| 10 | u32 ÷ 256 | gîte ajoutée par flanc détruit (degrés) |
| 11 | u32 ÷ 256 | enfoncement ajouté par flanc détruit (m) |
| 12 | mot | rôle non établi |

Dans libRealSpace : `PSDamage`, `PSMission::detonate`, `PSMissionActorsShip`, `PSTorpedo`. Non porté : les 23 explosions successives du
napalm (chunk `NEXP`), les débris d'un navire touché (`flushSmoke`).

- **Feu d'un navire** (`ObjSmoke::emit`) : à la perte d'un flanc, l'explosion du navire (chunk `EXPL`, sans dégâts) et un objet `SMOKEGEN`
  (130 s, une bouffée toutes les 1,9 s, montée 12 m/s) sont posés au centre du flanc, à la hauteur du bas de la boîte `SBRIDGE` ;
  rien sans boîte `SBRIDGE` (`ALC`, `BARGE`, `BARGE2`). Dans libRealSpace : `PSMissionActorsShip::burnAt`, `PSMission::addSmoke`.
