# Wings of Glory : réglages de l'IA dans EGLORY.EXE

Source : `EGLORY.EXE`, version anglaise de `GLORY.EXE`, programme de vol. Il n'y a pas de base IDA : les adresses sont
celles de l'image décompactée, et les fonctions ne sont pas encore nommées (un nom est proposé quand le rôle est lu).

Dans Strike Commander, l'IA lit 6 réglages à la fin du chunk `JDYN` (vitesses de poursuite et de croisière, portée,
poids de décision). Dans Wings of Glory, ce n'est pas le cas. L'IA prend ses réglages à trois endroits :

1. **Le champ 31 de `JDYN`**, propre à chaque avion (§ 2).
2. **Le fichier `INTEL\INTEL.IFF`**, commun à tous les pilotes (§ 3). Ses tables ont 3 colonnes, choisies par la
   classe d'habileté du pilote.
3. **Le profil de chaque pilote**, `INTEL\<nom>.IFF` (`FORM PROF`, § 4). Son `FORM _AI_` a les mêmes chunks que dans
   Strike Commander (`MVRS`, `GOAL`, `ATRB`), avec un octet de plus dans `ATRB`.

Le code de l'IA (zone 7B000h–87000h, nommée par ses chaînes : « MANEUVER: Pursuit », « MANEUVER: QuickTurn »,
« AI, flying_skill = %d »…) n'accède à l'objet de vol que pour :
- sa vitesse ;
- ses drapeaux ;
- le mode « trajet » (`[vol+204]`) ;
- le champ 31.

Cela a été vérifié par les accès qui passent par l'objet de vol (`[ia+20]` ou `[avion+104]`). La recherche porte sur
les offsets de `JDYN`, ce qui ne prouve pas qu'aucun autre accès n'existe.

## 1. Objet IA

Il fait 284 octets et est créé avec l'avion (fonction 3D178). Il contient le profil du pilote à partir de
l'offset 40 : un champ `X` du profil se trouve donc à `[ia + 40 + X]`.

| Offset dans l'objet IA | Contenu |
|---|---|
| 16 | structure des commandes de l'avion (manette : octet 59 ; manche en profondeur : 60 ; manche latéral : 64 ; palonnier : 68 ; pleine butée = 16) |
| 20 | objet de vol (`FORM DYNM`) |
| 268 | classe d'habileté : 0, 1 ou 2 |
| 269 à 278 | les 10 octets d'`ATRB` (§ 4.3) |
| 279 à 281 | copies des octets `FL`, `AG` et `AA` d'`ATRB` tels que lus dans le fichier |
| 304 | avion (objet du monde) |

## 2. Champ 31 de `JDYN` : vitesse de l'IA

u16 à l'offset 280 de l'objet de vol (`[vol+118h]`), en m/s, entier tel quel.

| Avion | Valeur (m/s) |
|---|---|
| PUP | 28 |
| CAMEL | 30 |
| SE5A | 36 |
| SPADXIII | 37 |
| FOKKDR1 | 33 |

Lecteurs :
- **Manœuvre QuickTurn** (83A80, « MANEUVER: QuickTurn ») : vitesse visée = champ 31 + 5 m/s. Si l'habileté du
  fichier (octet 279 de l'objet IA) dépasse 16, la vitesse visée vaut champ 31 × 3.
  ```
  mov eax, dword ptr [esi + 0x118] / cmp byte ptr [ecx + 0x117], 0x10 / jbe → add eax, 5 / sinon lea eax, [eax + eax*2]
  ```
- **Vol sur trajet** (77F94, appelé par le tic physique quand `[vol+204]` ≠ 255) : l'avion avance à champ 31 + 5 m/s,
  et tourne au plus à cette vitesse divisée par un rayon de 5 m (30 m sous une option, octet BF0E8h),
  converti en degrés par seconde.
- **Priorité d'une manœuvre de reprise** (85208, rattachée par adresse aux manœuvres de fin de liste) : elle renvoie 10
  quand la vitesse courante est ≤ champ 31, quand l'avion n'est pas en mode trajet ni en décrochage, et quand un angle
  courant de la trajectoire est positif.
- **Rangement à 25** par la remise à zéro de l'objet de vol (79E24), avant la lecture du fichier.

## 3. `INTEL\INTEL.IFF`

Lu à la création de chaque IA par une fonction pas encore nommée (7CC68, nom proposé `AI_LoadIntelTables_7CC68`) :
`FORM INTL`, `VERS` (doit valoir 6, sinon le fichier est ignoré), puis le chunk `NUMS` de 50 octets. Sans fichier, le
code range ses propres valeurs par défaut (dernière colonne).

### 3.1 Classe d'habileté

Une méthode du profil (859C8) calcule la classe à partir de l'habileté `FL` (octet 5 d'`ATRB`, après la remise à
l'échelle du § 4.3) :

| `FL` | Classe |
|---|---|
| 0 à 6 | 0 |
| 7 à 12 | 1 |
| 13 et plus | 2 |

Les tables ci-dessous ont une colonne par classe.

### 3.2 Contenu de `NUMS`

| Octets | Type | Adresse | Sens | Lecteurs | Fichier | Défaut du code |
|---|---|---|---|---|---|---|
| 0 | i32 | BEF4Ch | distance de combat rapproché (m) | Pursuit (83CB4, 83DBC), choix du tir (7E7AC), PullUp (8471C) | 200 | 150 |
| 4 | i32 | BEF50h | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé par adresse | 4000 | 50 |
| 8 | i32 | BEF54h | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé par adresse | 45000 | 100 |
| 12 | i32 | BEF58h | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé par adresse | 1800 | 10 |
| 16 | i32 | BEF5Ch | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé par adresse | 17700 | 20 |
| 20 | i32 | BEF60h | distance (m) sous laquelle une cible gagne 3 points de choix | choix de la cible (812E8) | 5000 | 1500 |
| 24 | i32 | BEF64h | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé par adresse | 3100 | 3100 |
| 28 | u16 | BEF74h | altitude plancher (m), classe 0 | PullUp (8471C), priorité 851C0 | 100 | 300 |
| 30 | u16 | BEF78h | altitude plancher (m), classe 1 | idem | 100 | 200 |
| 32 | u16 | BEF7Ch | altitude plancher (m), classe 2 | idem | 100 | 100 |
| 34 | u8 | BEF68h | débattement du manche en profondeur, classe 0 (sur 16) | commandes (7D744), UseWeapons (84BD0) | 6 | 8 |
| 35 | u8 | BEF69h | idem, classe 1 | idem | 11 | 12 |
| 36 | u8 | BEF6Ah | idem, classe 2 | idem | 16 | 16 |
| 37 | u8 | BEF6Ch | débattement du manche latéral, classe 0 (sur 16) | commandes (7DB44) | 6 | 8 |
| 38 | u8 | BEF6Dh | idem, classe 1 | idem | 11 | 10 |
| 39 | u8 | BEF6Eh | idem, classe 2 | idem | 16 | 16 |
| 40 | u8 | BEF70h | inclinaison visée en virage (°), classe 0 | commandes (7D888) | 45 | 30 |
| 41 | u8 | BEF71h | idem, classe 1 | idem | 60 | 60 |
| 42 | u8 | BEF72h | idem, classe 2 | idem | 80 | 80 |
| 43 | u16 | BEF84h | vitesse visée en poursuite (m/s), classe 0 | Pursuit (83CB4, 83DBC), UseWeapons (84BD0) et 5 autres | 65 | 45 |
| 45 | u16 | BEF88h | idem, classe 1 | idem | 85 | 50 |
| 47 | u16 | BEF8Ch | idem, classe 2 | idem | 95 | 55 |
| 49 | u8 | `[ia+632]` | rangé en mémoire par le chargeur ; rôle non établi | aucun lecteur trouvé | 1 | 1 |

« Aucun lecteur trouvé par adresse » signifie que ni l'adresse seule ni une adresse indexée n'apparaît dans le code.
Ce n'est pas la preuve qu'ils ne sont pas lus.

Juste après, la même fonction range 7 à l'octet 324 de l'objet IA si `FL` < 6, et 3 sinon. Le code de décision
(7B854) teste cet octet comme un masque contre un compteur (`test byte ptr [esi+144h], al`).

## 4. Profil d'un pilote : `FORM PROF`, `FORM _AI_`

Lu par 7C734 (nom proposé `AI_LoadProfile_7C734`) et par une méthode du profil (85814, nom proposé
`PilotProfile_ReadATRB_85814`).

### 4.1 `MVRS`

Couples (numéro de manœuvre, valeur signée).

L'IA possède toujours 5 manœuvres, créées en dur avant la lecture du chunk :

| Ordre | Type de la manœuvre |
|---|---|
| 1 | 19 |
| 2 | 14 |
| 3 | 15 |
| 4 | 23 |
| 5 | 7 |

Le chunk ajoute ensuite ses entrées à la suite, jusqu'à 10 au total. Pour chaque couple, la fonction de création
(7CFC4) n'accepte que le numéro **24** et renvoie « rien » pour tous les autres ; un couple sans manœuvre n'est pas
compté. Dans `EGLORY.EXE`, les couples des fichiers d'`INTEL` (numéros 3, 4, 5, 6, 13 et 23) n'ajoutent donc aucune
manœuvre. C'est une différence avec Strike Commander, où un numéro connu règle le poids d'une manœuvre fixe.

### 4.2 `GOAL`

Une liste d'octets. Chaque valeur pose un gestionnaire, rangé dans une liste de l'objet IA (offset 484) :

| Valeur | Effet |
|---|---|
| 1 | octet 633 de l'objet IA mis à 1 |
| 2 | gestionnaire 860F0 |
| 3 | gestionnaire 863B0 |
| 4 | gestionnaire 80E2C |
| 5 | gestionnaire 80C9C |

Toute autre valeur est une erreur (code 32776). Tous les pilotes d'`INTEL` ont :

```
2
1
4
3
```

Les gestionnaires ne sont pas lus ; la correspondance avec les numéros `GOAL` de Strike Commander reste à vérifier.

### 4.3 `ATRB`

10 octets (Strike Commander : 9). Le code exige un chunk de 10 octets (erreur 32811 sinon) et un octet 10 ≤ 3 (erreur
32812 sinon). L'ordre en mémoire est celui de Strike Commander (`FL TH VB CN LY AG AA SM AR`), suivi du dixième octet.

| Octet du fichier | Nom (libRealSpace, `RSProf::AI_ATTR`) | Offset dans l'objet IA | Lecteurs trouvés |
|---|---|---|---|
| 1 | `TH` | 270 | tirage 80D90 |
| 2 | `CN` | 272 | aucun lecteur trouvé |
| 3 | `VB` | 271 | 7FC48, à côté d'un compteur et d'un message (rôle non lu) |
| 4 | `LY` | 273 | aucun lecteur trouvé |
| 5 | `FL` (habileté de vol) | 269 | classe d'habileté (§ 3.1), masque de l'octet 324, tirage 80CF4, écran de mise au point |
| 6 | `AG` | 274 | 7EFD8 : ajoute ou retire `50 − 3 × AG` à une valeur (rôle non lu) |
| 7 | `AA` | 275 | aucun lecteur trouvé |
| 8 | `SM` | 276 | tirage 80D28 |
| 9 | `AR` | 277 | tirage 80D5C |
| 10 | nouveau, 0 à 3 | 278 | 39BB8 : comparé à 3 |

**Tirages** (80CF4, 80D28, 80D5C, 80D90) : la fonction réussit si un nombre au hasard de 1 à 15 est ≤ attribut +
bonus. C'est la même règle que dans Strike Commander, à un tirage sur 15 près (Strike : 1 à 16). Aucun appel direct de
ces 4 fonctions n'a été trouvé.

**Copies du fichier** : les octets 279 à 281 de l'objet IA gardent `FL`, `AG` et `AA` tels que lus. L'octet 279 (`FL`
du fichier) sert de seuil dans le code :
- > 16 : QuickTurn (§ 2), 7B988 (une durée de 75 au lieu de 60), 39960, 80A40 ;
- ≤ 1 : 7ED04 (durée de 2500 au lieu de 1000), 7EEAC, 7EFD8.

**Difficulté** : si l'octet 100 de l'avion vaut 255, `FL`, `AG` et `AA` sont décalés de `[BCC6Ch]` bits vers la droite
(le niveau de difficulté), à partir des copies du fichier. C'est la même règle que `SCMission::applyDifficulty` de
Strike Commander (avions du camp ennemi).

### 4.4 Valeurs des pilotes

Ordre du fichier : `TH CN VB LY FL AG AA SM AR`, puis le dixième octet.

| Fichier | TH | CN | VB | LY | FL | AG | AA | SM | AR | 10e |
|---|---|---|---|---|---|---|---|---|---|---|
| BOMBER | 8 | 16 | 0 | 16 | 0 | 16 | 9 | 0 | 3 | 0 |
| BROOKS | 11 | 8 | 0 | 16 | 8 | 12 | 6 | 0 | 1 | 3 |
| CHARLES | 16 | 14 | 0 | 16 | 16 | 14 | 16 | 9 | 16 | 3 |
| ERICH | 16 | 15 | 0 | 16 | 64 | 16 | 16 | 5 | 16 | 0 |
| GEN-A | 8 | 12 | 0 | 16 | 16 | 16 | 16 | 6 | 16 | 0 |
| GEN-R | 12 | 8 | 0 | 12 | 4 | 4 | 3 | 5 | 5 | 0 |
| GEN-V | 8 | 9 | 0 | 14 | 8 | 8 | 8 | 8 | 8 | 0 |
| GERHARD | 3 | 16 | 0 | 16 | 16 | 8 | 16 | 5 | 12 | 0 |
| HALLOCK | 10 | 8 | 0 | 7 | 16 | 8 | 15 | 10 | 13 | 3 |
| LIFESON | 1 | 14 | 0 | 15 | 16 | 9 | 14 | 1 | 8 | 3 |
| ROOK-A | 13 | 5 | 0 | 13 | 8 | 4 | 15 | 5 | 8 | 0 |
| ROOK-B | 13 | 5 | 0 | 13 | 16 | 3 | 15 | 5 | 6 | 0 |
| ROOK-C | 13 | 5 | 0 | 13 | 8 | 7 | 16 | 8 | 6 | 0 |
| SHAFFER | 5 | 16 | 0 | 8 | 16 | 8 | 8 | 13 | 15 | 3 |
| SHIKES | 8 | 9 | 0 | 10 | 16 | 8 | 15 | 6 | 13 | 3 |
| TARGET | 0 | 5 | 10 | 10 | 0 | 0 | 0 | 0 | 0 | 0 |
| TURVEY | 8 | 15 | 0 | 16 | 16 | 16 | 6 | 5 | 9 | 3 |
| ULRICH | 16 | 16 | 0 | 16 | 64 | 16 | 16 | 10 | 16 | 3 |
| ULRICH2 | 16 | 16 | 0 | 16 | 64 | 16 | 16 | 10 | 16 | 0 |

`NULL.IFF` a un `ATRB` d'un seul octet ; `MESSAGE.IFF`, `PLAYER.IFF` et `STRIBASE.IFF` n'ont pas de `FORM _AI_`.

## 5. Conséquences pour libRealSpace

- `RSProf::parsePROF__AI_ATRB` lit 9 octets : le dixième d'un profil de Wings of Glory est ignoré. Il faudrait le
  garder dans une classe dérivée.
- `SCAIBrain` lit les vitesses de l'IA dans la structure `JDYN` de Strike Commander. Pour Wings of Glory, les valeurs
  à utiliser sont celles d'`INTEL.IFF`, par classe d'habileté (vitesse de poursuite, altitude plancher, débattements,
  inclinaison), et le champ 31 de `JDYN`. Pour l'instant, `WOGEntity` remplit ces champs de la structure de Strike avec
  les valeurs par défaut de Strike.
