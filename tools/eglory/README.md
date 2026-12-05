# Outils d'analyse d'EGLORY.EXE (programme du vol de Wings of Glory)

`EGLORY.EXE` est le `GLORY.EXE` de la version anglaise : un programme 32 bits sous l'extenseur DOS Phar Lap. Il n'a
**pas de base IDA** : on le désassemble avec capstone (`pip install capstone`). Les noms de fonctions proposés ne
vivent que dans les documents d'`analysis/wings/` ; `names_from_docs.py` les relève dans
`analysis/wings/eglory/proposed_names.json`.

Le fichier `EGLORY.EXE` fait partie des données du jeu : il n'est **jamais dans le dépôt**, pas plus que son image
décompactée.

## 0. Le listing complet : `source/eglory.asm`

**Pour lire le code, ouvrir `source/eglory.asm`** : listing complet du programme (244 000 lignes), à jour des noms
proposés, sans avoir à décompacter ni désassembler quoi que ce soit. Chaque ligne commence par l'adresse du code ;
`sub_XXXXX` = cible d'appel ou début de fonction, `loc_XXXXX` = cible de saut, `jpt_XXXXX` = table de sauts (écrite
en `dd`) ; les noms proposés (`Aero_PropellerThrust_75C2C`…) et les aides arithmétiques (`Fix_Mul_15DAB`…) remplacent
les étiquettes ; une instruction qui cite une chaîne porte la chaîne en commentaire. Rechercher une fonction par son
nom : `grep -n '^Aero_PropellerThrust_75C2C:' source/eglory.asm`.

Il se refait en 3 secondes, par exemple après l'ajout de noms dans un document :

```bash
python3 tools/eglory/names_from_docs.py
python3 tools/eglory/eglory_listing.py <jeu>/EGLORY.EXE
```

`eglory_listing.py` part du point d'entrée et de chaque début de fonction `push ebp / mov ebp, esp`, suit les appels,
les sauts et les tables de sauts, puis ajoute ce qui suit un `ret` (fonctions sans ce prologue) et les pointeurs vers le
code rangés dans les données (tables de méthodes) ; une amorce trouvée ainsi n'est gardée que si elle se décode
proprement. Ce qui reste est écrit en `db`. Contrôle fait : les 5 800 instructions des fonctions déjà lues
(`analysis/wings/eglory/`) ressortent à l'identique, sauf deux tables de sauts que ces anciens extraits avaient décodées
par erreur comme des instructions.

**Attention :** les adresses des sections 7 et 8 d'`analysis/wings/README.md` (terrain, scripts de mission) ont été
relevées dans un autre `GLORY.EXE` : elles ne correspondent pas à `EGLORY.EXE` (la chaîne « TERRAIN » est en 0AF670h
ici, en 0B00C4h là-bas). Leurs noms ne sont pas appliqués au listing.

## 1. Décompacter l'image

L'image du programme est compactée par blocs (format « P3 » de Phar Lap, décrit dans `analysis/wings/README.md`
§ 7.6). `p3.py` affiche l'en-tête et écrit l'image décompactée (768 202 octets) :

```bash
python3 tools/eglory/p3.py <jeu>/EGLORY.EXE /tmp/eglory/image.bin
```

**Adresse du code = offset dans l'image décompactée + 1000h** (l'image est chargée à 1000h). Toutes les adresses des
documents (`Aero_PropellerThrust_75C2C`, `WeaponSystem_Tick_43058`…) sont des adresses du code, et tous les outils
ci-dessous prennent et affichent des adresses du code, en hexadécimal.

## 2. Outils

| Outil | Usage | Rôle |
|---|---|---|
| `egdis.py` | `egdis.py <image> <adresse> [n]` | désassemble n instructions (60 par défaut) à partir d'une adresse |
| `egfunc.py` | `egfunc.py <image> <adresse>` | désassemble une fonction entière (jusqu'au `ret` suivi d'un `push ebp / mov ebp, esp`) ; liste des appels et nombre d'instructions sur la sortie d'erreur |
| `callers.py` | `callers.py <image> <adresse> [adresse…]` | appelants directs (`call` relatif) de chaque adresse |
| `ctx.py` | `ctx.py <image> <début> <fin> <regex> [n]` | les n instructions qui précèdent chaque instruction qui correspond à l'expression |
| `egrefs.py` | `egrefs.py <image> <début> <fin> <off1,off2,…>` | accès `[registre + off]` aux offsets donnés, rangés par offset avec la fonction qui les fait |
| `via68.py` | `via68.py <image> <début> <fin>` | accès faits à travers un pointeur chargé depuis `+68h` (structure `JDYN` de l'avion) |
| `via14.py` | `via14.py <image> <début> <fin>` | même chose à travers un pointeur chargé depuis `+14h` |
| `vcalls.py` | `vcalls.py <image> <début> <fin>` | appels indirects précédés d'un chargement depuis `+28h` (table de méthodes) |
| `fieldscan.py` | `fieldscan.py <image>` | fonctions hors du bloc du modèle de vol qui lisent au moins deux champs de l'avion copiés depuis `JDYN` (liste des offsets dans le script) |
| `wogjdyn.py` | `wogjdyn.py <objet.IFF> [objet.IFF…]` | lit les chunks `JDYN`, `DYNM`, `ATMO`, `STBL`, `THRS` d'objets extraits des archives, et met les 31 champs de `JDYN` côte à côte |
| `eglory_listing.py` | `eglory_listing.py <EGLORY.EXE ou image> [sortie]` | écrit le listing complet `source/eglory.asm` (§ 0) |
| `names_from_docs.py` | `names_from_docs.py` | relève les noms proposés des documents dans `analysis/wings/eglory/proposed_names.json` |

`tools/ifftree.py <fichier.IFF>` affiche l'arbre d'un fichier IFF (chunks et début de leur contenu).

Les objets se tirent des archives avec `tools/xtre_extract.py` (voir `analysis/wings/README.md` § 7).

## 3. Désassemblages déjà faits

`analysis/wings/eglory/` contient les fonctions désassemblées pendant la lecture du modèle de vol, de l'IA et des
armes (`f_<adresse>.asm`, et `f_<adresse>.calls` = appels et nombre d'instructions), plus :

- `jdyn.asm` : lecture du chunk `JDYN` (`JDYN_ReadChunkFields_7A24C`) ;
- `tick.asm` : tic du modèle de vol ;
- `dynm.asm` : lecture de `FORM DYNM` (`Dynamics_Load_7A47C`).

Ils se refont à l'identique avec `egfunc.py` sur l'image décompactée.

## 4. Aides arithmétiques du programme

Pour lire le code : 15DABh = multiplication en virgule fixe 24.8, 15D98h = division 24.8, 15E0Eh = cosinus,
164BCh = nombre au hasard de 0 à n − 1, 15CCCh = vrai si un nombre au hasard sur 100 est inférieur à p.
