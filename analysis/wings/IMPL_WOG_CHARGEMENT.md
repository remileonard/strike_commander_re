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

```
Archive XTRE 'FLIGHTHD.TRE' : 260 fichiers.
Archive XTRE 'FLIGHTCD.TRE' : 140 fichiers.
FLIGHTHD : 260 fichiers, 260 hachages, 260 fichiers retrouvés par l'arbre, 0 listes de collisions
FLIGHTCD : 140 fichiers, 135 hachages, 130 fichiers retrouvés par l'arbre, 5 listes de collisions
FLIGHTHD : 216 fichiers nommés et 44 sans nom identiques à xtre_extract.py
FLIGHTCD : 10 missions des listes de collisions trouvées par leur nom (10 fichiers sans hachage)
FLIGHTCD : 121 fichiers nommés et 9 sans nom identiques à xtre_extract.py
archives à noms en clair : 392 fichiers trouvés par leur nom
0 erreur(s)
```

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

```cpp
    // Virtuelles pour qu'un autre jeu monte ses propres archives (WOGAssetManager : archives XTRE de Wings of Glory).
    virtual TreEntry *GetEntryByName(std::string name);
    AssetManager();
    virtual ~AssetManager();
    bool ReadISOImage(const std::string& isoPath);
    FileData *GetFileData(const std::string fileName);
    void writeFileData(const std::string fileName, FileData *fileData);
    void SetBase(const char* base);
    void init(void);
    virtual void init(std::vector<std::string> nameIds);
```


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

```cpp
//
//  XTreArchive.h
//  libRealSpace
//
//  Archive XTRE de Wings of Glory (FLIGHTHD.TRE, FLIGHTCD.TRE), lue par le programme du vol GLORY.EXE
//  (strike_commander_re/analysis/wings/README.md § 7.2 et § 7.3). L'index ne contient pas les noms, seulement leur
//  hachage : un fichier se trouve en hachant le nom demandé. Les fichiers sont stockés en clair, en LZW ou en LZ77 ;
//  ils sont décompressés à la première demande, puis gardés.
//

#pragma once

#include <stdint.h>
#include <string>
#include <unordered_map>
#include <vector>
#include "TreArchive.h"

class XTreArchive {
public:
    XTreArchive();
    ~XTreArchive();

    // Vrai si les données commencent par l'en-tête 'XTRE'.
    static bool IsXtre(const uint8_t *data, size_t size);
    // Hachage d'un nom (GLORY.EXE, 91CD6h) : chemin complet mis en majuscules ; pour chaque octet, rotation de h de
    // 3 bits à gauche, puis ajout de l'octet.
    static uint32_t Hash(const char *name);

    bool InitFromRAM(const char *name, uint8_t *data, size_t size);
    inline bool IsValid(void) {
        return this->valid;
    }
    // Fichier du nom donné (« ..\..\DATA\TERRAIN\MAP2.PAK », casse indifférente) ; nullptr s'il n'est pas dans
    // l'index. L'entrée rendue porte le nom demandé, en majuscules ; elle reste à l'archive, qui la libère.
    TreEntry *GetEntryByName(const char *entryName);
    // Fichier dont le hachage est donné ; nullptr s'il n'est pas dans l'index ou si plusieurs noms ont ce hachage
    // (liste de collisions : il faut le nom).
    TreEntry *GetEntryByHash(uint32_t hash);
    // Vrai si le hachage désigne une liste de collisions.
    bool IsCollision(uint32_t hash);
    // Hachages de l'index, dans l'ordre de l'index, cases vides exclues.
    std::vector<uint32_t> GetHashes(void);
    // Nombre d'enregistrements de la table des fichiers (certains peuvent n'être désignés par aucun hachage).
    size_t GetNumFiles(void);
    void List(FILE *output);

private:
    // En-tête de 24 octets : 'XTRE', 0, début et fin de l'index des hachages, début de la table des fichiers, début
    // des données.
    char path[512];
    uint8_t *data{ nullptr };
    size_t size{ 0 };
    bool valid{ false };
    uint32_t hash_start{ 0 };
    uint32_t hash_end{ 0 };
    uint32_t files_start{ 0 };
    uint32_t data_start{ 0 };
    // Fichiers déjà lus, par position de leur enregistrement dans la table des fichiers.
    std::unordered_map<uint32_t, TreEntry *> loaded;
    // Données décompressées, libérées avec l'archive.
    std::vector<uint8_t *> buffers;

    uint32_t ReadU32(size_t offset);
    uint32_t FindRecord(uint32_t hash);
    uint32_t FindInCollisionList(uint32_t list, uint32_t hash, const std::string &upperName);
    TreEntry *ReadRecord(uint32_t record, const std::string &name);
    static bool DecodeLZW(const uint8_t *src, size_t srcSize, uint8_t *dst, size_t size);
    static bool DecodeLZ(const uint8_t *src, size_t srcSize, uint8_t *dst, size_t size);
};
```


```cpp
//
//  XTreArchive.cpp
//  libRealSpace
//
//  Archive XTRE de Wings of Glory (strike_commander_re/analysis/wings/README.md § 7.2 et § 7.3).
//

#include "XTreArchive.h"
#include <cctype>
#include <cstdio>
#include <cstring>

static const uint32_t XTRE_EMPTY = 0xFFFFFFFF;
static const uint32_t XTRE_NOT_FOUND = 0;
static const uint32_t XTRE_SIZE_MASK = 0x3FFFFFFF;

XTreArchive::XTreArchive() {
    this->path[0] = '\0';
}

// L'archive garde les entrées qu'elle a rendues et les données qu'elle a décompressées, et les libère.
XTreArchive::~XTreArchive() {
    for (auto &item : this->loaded) {
        delete item.second;
    }
    for (uint8_t *buffer : this->buffers) {
        delete[] buffer;
    }
}

bool XTreArchive::IsXtre(const uint8_t *data, size_t size) {
    return data != nullptr && size >= 24 && memcmp(data, "XTRE", 4) == 0;
}

uint32_t XTreArchive::Hash(const char *name) {
    uint32_t h = 0;
    for (const unsigned char *p = (const unsigned char *)name; *p != 0; p++) {
        h = (h << 3) | (h >> 29);
        h = h + (uint32_t)toupper(*p);
    }
    return h;
}

uint32_t XTreArchive::ReadU32(size_t offset) {
    if (offset + 4 > this->size) {
        return 0;
    }
    return (uint32_t)this->data[offset] | ((uint32_t)this->data[offset + 1] << 8) |
           ((uint32_t)this->data[offset + 2] << 16) | ((uint32_t)this->data[offset + 3] << 24);
}

// En-tête : le jeu exige 'XTRE' puis 0 (GLORY.EXE, 914DCh).
bool XTreArchive::InitFromRAM(const char *name, uint8_t *data, size_t size) {
    strncpy(this->path, name, sizeof(this->path) - 1);
    this->path[sizeof(this->path) - 1] = '\0';
    this->data = data;
    this->size = size;
    this->valid = false;
    if (!IsXtre(data, size) || this->ReadU32(4) != 0) {
        printf("'%s' n'est pas une archive XTRE.\n", name);
        return false;
    }
    this->hash_start = this->ReadU32(8);
    this->hash_end = this->ReadU32(12);
    this->files_start = this->ReadU32(16);
    this->data_start = this->ReadU32(20);
    if (this->hash_start > this->hash_end || this->hash_end > this->files_start ||
        this->files_start > this->data_start || this->data_start > size) {
        printf("'%s' : en-tête XTRE incohérent.\n", name);
        return false;
    }
    this->valid = true;
    return true;
}

size_t XTreArchive::GetNumFiles(void) {
    return (this->data_start - this->files_start) / 8;
}

std::vector<uint32_t> XTreArchive::GetHashes(void) {
    std::vector<uint32_t> hashes;
    for (uint32_t slot = this->hash_start; slot + 8 <= this->hash_end; slot += 8) {
        if (this->ReadU32(slot + 4) != XTRE_EMPTY) {
            hashes.push_back(this->ReadU32(slot));
        }
    }
    return hashes;
}

// Recherche du jeu (GLORY.EXE, 91B9Eh) : arbre binaire rangé dans un tableau de cases de 8 octets (hachage, position
// de l'enregistrement du fichier). On part de la case 1 ; hachage égal : trouvé ; plus petit (comparaison sans
// signe) : case 2i ; plus grand : case 2i + 1 ; arrêt à la fin de l'index ou sur une case vide.
uint32_t XTreArchive::FindRecord(uint32_t hash) {
    size_t slots = (this->hash_end - this->hash_start) / 8;
    size_t i = 1;
    while (i <= slots) {
        size_t offset = this->hash_start + (i - 1) * 8;
        uint32_t record = this->ReadU32(offset + 4);
        if (record == XTRE_EMPTY) {
            return XTRE_NOT_FOUND;
        }
        uint32_t slotHash = this->ReadU32(offset);
        if (hash == slotHash) {
            return record;
        }
        if (hash < slotHash) {
            i = 2 * i;
        } else {
            i = 2 * i + 1;
        }
    }
    return XTRE_NOT_FOUND;
}

// Enregistrement de 8 octets de la table des fichiers (GLORY.EXE, 918E6h) : position du fichier, puis taille
// décompressée sur les 30 bits bas et mode de stockage dans les bits 31 et 30. Longueur stockée : position suivante
// moins celle-ci (fin de l'archive pour le dernier fichier).
TreEntry *XTreArchive::ReadRecord(uint32_t record, const std::string &name) {
    auto found = this->loaded.find(record);
    if (found != this->loaded.end()) {
        return found->second;
    }
    if (record < this->files_start || record + 8 > this->data_start) {
        printf("XTRE '%s' : enregistrement %u hors de la table des fichiers, %s non lu.\n", this->path, record,
               name.c_str());
        return nullptr;
    }
    uint32_t position = this->ReadU32(record);
    uint32_t word = this->ReadU32(record + 4);
    uint32_t end = (uint32_t)this->size;
    if (record + 16 <= this->data_start) {
        end = this->ReadU32(record + 8);
    }
    if (position > end || end > this->size) {
        printf("XTRE '%s' : position du fichier %s incohérente.\n", this->path, name.c_str());
        return nullptr;
    }
    size_t stored = end - position;
    size_t unpacked = word & XTRE_SIZE_MASK;
    int mode = (int)(word >> 30);
    TreEntry *entry = new TreEntry();
    entry->unknownFlag = (uint8_t)mode;
    strncpy(entry->name, name.c_str(), sizeof(entry->name) - 1);
    entry->name[sizeof(entry->name) - 1] = '\0';
    if (mode == 0) {
        entry->data = this->data + position;
        entry->size = stored;
    } else {
        uint8_t *buffer = new uint8_t[unpacked > 0 ? unpacked : 1];
        bool ok = false;
        if (mode == 2) {
            ok = DecodeLZW(this->data + position, stored, buffer, unpacked);
        } else if (mode == 3) {
            ok = DecodeLZ(this->data + position, stored, buffer, unpacked);
        }
        if (!ok) {
            printf("XTRE '%s' : %s, mode %d, décompression incomplète.\n", this->path, name.c_str(), mode);
        }
        this->buffers.push_back(buffer);
        entry->data = buffer;
        entry->size = unpacked;
    }
    this->loaded[record] = entry;
    return entry;
}

// Une case de l'index dont la position est avant la table des fichiers désigne une liste de collisions : plusieurs
// noms de même hachage, chacun écrit en clair (octet longueur, nom, u32 position de l'enregistrement du fichier), à la
// suite. FLIGHTCD.TRE en a 5, de 2 noms chacune (MISN-18 à MISN-21, MISN-28 à MISN-31, MISN-38 et MISN-40). Le nombre
// de noms d'une liste n'est pas écrit : la lecture s'arrête au premier nom d'un autre hachage, ou à la table des
// fichiers (règle tirée des données ; la lecture de cette liste dans GLORY.EXE n'a pas été relue).
uint32_t XTreArchive::FindInCollisionList(uint32_t list, uint32_t hash, const std::string &upperName) {
    size_t offset = list;
    while (offset < this->files_start) {
        size_t length = this->data[offset];
        if (length == 0 || offset + 1 + length + 4 > this->files_start) {
            break;
        }
        std::string name((const char *)this->data + offset + 1, length);
        for (char &c : name) {
            c = (char)toupper((unsigned char)c);
        }
        if (Hash(name.c_str()) != hash) {
            break;
        }
        if (name == upperName) {
            return this->ReadU32(offset + 1 + length);
        }
        offset += 1 + length + 4;
    }
    return XTRE_NOT_FOUND;
}

TreEntry *XTreArchive::GetEntryByName(const char *entryName) {
    if (!this->valid || entryName == nullptr) {
        return nullptr;
    }
    std::string upper = entryName;
    for (char &c : upper) {
        c = (char)toupper((unsigned char)c);
    }
    uint32_t hash = Hash(upper.c_str());
    uint32_t record = this->FindRecord(hash);
    if (record == XTRE_NOT_FOUND) {
        return nullptr;
    }
    if (record < this->files_start) {
        record = this->FindInCollisionList(record, hash, upper);
        if (record == XTRE_NOT_FOUND) {
            return nullptr;
        }
    }
    return this->ReadRecord(record, upper);
}

bool XTreArchive::IsCollision(uint32_t hash) {
    uint32_t record = this->FindRecord(hash);
    return record != XTRE_NOT_FOUND && record < this->files_start;
}

TreEntry *XTreArchive::GetEntryByHash(uint32_t hash) {
    if (!this->valid) {
        return nullptr;
    }
    uint32_t record = this->FindRecord(hash);
    if (record == XTRE_NOT_FOUND || record < this->files_start) {
        return nullptr;
    }
    char name[16];
    snprintf(name, sizeof(name), "#%08X", hash);
    return this->ReadRecord(record, name);
}

void XTreArchive::List(FILE *output) {
    fprintf(output, "Archive XTRE '%s' : %zu fichiers, %zu hachages.\n", this->path, this->GetNumFiles(),
            this->GetHashes().size());
}

// Mode 2 (GLORY.EXE, 93046h) : codes de 9 à 12 bits lus du bit bas au bit haut, 256 = remise à zéro (retour à 9
// bits), 257 = fin, premier code libre 258.
bool XTreArchive::DecodeLZW(const uint8_t *src, size_t srcSize, uint8_t *dst, size_t size) {
    const int clearCode = 256;
    const int endCode = 257;
    const int firstFree = 258;
    const int maxCodes = 4096;
    std::vector<int> prefix(maxCodes, -1);
    std::vector<uint8_t> suffix(maxCodes, 0);
    std::vector<uint8_t> stack;
    for (int i = 0; i < 256; i++) {
        suffix[i] = (uint8_t)i;
    }
    int bits = 9;
    int limit = 512;
    int next = firstFree;
    int previous = -1;
    uint8_t firstByte = 0;
    size_t written = 0;
    size_t bitPosition = 0;
    size_t totalBits = srcSize * 8;
    while (written < size && bitPosition + bits <= totalBits) {
        size_t byte = bitPosition >> 3;
        uint32_t value = src[byte];
        if (byte + 1 < srcSize) {
            value |= (uint32_t)src[byte + 1] << 8;
        }
        if (byte + 2 < srcSize) {
            value |= (uint32_t)src[byte + 2] << 16;
        }
        int code = (int)((value >> (bitPosition & 7)) & ((1u << bits) - 1));
        bitPosition += bits;
        if (code == endCode) {
            break;
        }
        if (code == clearCode) {
            bits = 9;
            limit = 512;
            next = firstFree;
            previous = -1;
            continue;
        }
        int current = code;
        stack.clear();
        if (code >= next) {
            if (code != next || previous < 0) {
                return false;
            }
            stack.push_back(firstByte);
            current = previous;
        }
        while (current >= 256) {
            stack.push_back(suffix[current]);
            current = prefix[current];
        }
        stack.push_back((uint8_t)current);
        firstByte = (uint8_t)current;
        while (!stack.empty() && written < size) {
            dst[written] = stack.back();
            written++;
            stack.pop_back();
        }
        if (previous >= 0 && next < maxCodes) {
            prefix[next] = previous;
            suffix[next] = firstByte;
            next++;
            if (next >= limit && bits < 12) {
                bits++;
                limit <<= 1;
            }
        }
        previous = code;
    }
    return written == size;
}

// Mode 3 (GLORY.EXE, 932FCh), octet de tête b0 ; les octets « copiés » viennent du flux, la « copie » de ce qui est
// déjà décodé :
//   0xxxxxxx b1           : b0 & 3 octets copiés, puis ((b0 & 1Ch) >> 2) + 3 octets depuis ((b0 & 60h) << 3) + b1 + 1
//                           octets en arrière ;
//   10xxxxxx b1 b2        : b1 >> 6 octets copiés, puis (b0 & 3Fh) + 4 octets depuis ((b1 & 3Fh) << 8) + b2 + 1 ;
//   110xxxxx b1 b2 b3     : b0 & 3 octets copiés, puis ((b0 & 0Ch) << 6) + b3 + 5 octets depuis
//                           ((b0 & 10h) << 12) + (b1 << 8) + b2 + 1 ;
//   111xxxxx              : ((b0 & 1Fh) << 2) + 4 octets copiés ; si ce nombre dépasse 112 : b0 & 3 octets copiés,
//                           puis fin.
bool XTreArchive::DecodeLZ(const uint8_t *src, size_t srcSize, uint8_t *dst, size_t size) {
    size_t in = 0;
    size_t out = 0;
    while (in < srcSize && out < size) {
        uint8_t b0 = src[in];
        size_t literal = 0;
        size_t count = 0;
        size_t distance = 0;
        if ((b0 & 0x80) == 0) {
            if (in + 2 > srcSize) {
                return false;
            }
            uint8_t b1 = src[in + 1];
            in += 2;
            literal = b0 & 3;
            count = ((b0 & 0x1C) >> 2) + 3;
            distance = ((size_t)(b0 & 0x60) << 3) + b1 + 1;
        } else if ((b0 & 0x40) == 0) {
            if (in + 3 > srcSize) {
                return false;
            }
            uint8_t b1 = src[in + 1];
            uint8_t b2 = src[in + 2];
            in += 3;
            literal = b1 >> 6;
            count = (b0 & 0x3F) + 4;
            distance = ((size_t)(b1 & 0x3F) << 8) + b2 + 1;
        } else if ((b0 & 0x20) == 0) {
            if (in + 4 > srcSize) {
                return false;
            }
            uint8_t b1 = src[in + 1];
            uint8_t b2 = src[in + 2];
            uint8_t b3 = src[in + 3];
            in += 4;
            literal = b0 & 3;
            count = ((size_t)(b0 & 0x0C) << 6) + b3 + 5;
            distance = ((size_t)(b0 & 0x10) << 12) + ((size_t)b1 << 8) + b2 + 1;
        } else {
            in += 1;
            literal = ((size_t)(b0 & 0x1F) << 2) + 4;
            bool last = false;
            if (literal > 0x70) {
                literal = b0 & 3;
                last = true;
            }
            if (in + literal > srcSize || out + literal > size) {
                return false;
            }
            memcpy(dst + out, src + in, literal);
            in += literal;
            out += literal;
            if (last) {
                break;
            }
            continue;
        }
        if (in + literal > srcSize || out + literal > size) {
            return false;
        }
        memcpy(dst + out, src + in, literal);
        in += literal;
        out += literal;
        if (distance > out || out + count > size) {
            return false;
        }
        // Copie octet par octet : la source peut chevaucher ce qui est écrit.
        for (size_t k = 0; k < count; k++) {
            dst[out] = dst[out - distance];
            out++;
        }
    }
    return out == size;
}
```


## 7. Code : `WOGAssetManager`

`init` reconnaît les archives XTRE à leur en-tête et laisse les autres à `AssetManager::init`. `GetEntryByName`
cherche d'abord dans les archives à noms en clair (la table `treEntries` d'`AssetManager`), puis, en majuscules, dans
les archives XTRE dans l'ordre de la liste.

```cpp
//
//  WOGAssetManager.h
//  libRealSpace
//
//  Fichiers de Wings of Glory : archives TRE à noms en clair (WOGDATA1.TRE, WOGDATA2.TRE, WOGDATA3.TRE et ses
//  variantes WOGDAT3F.TRE, WOGDAT3G.TRE, montées par WINGS_OF.EXE) et archives XTRE à noms hachés (FLIGHTHD.TRE,
//  FLIGHTCD.TRE, lues par le programme du vol GLORY.EXE). strike_commander_re/analysis/wings/README.md § 3 et § 7.
//

#pragma once
#include "../realspace/AssetManager.h"
#include "../realspace/XTreArchive.h"

class WOGAssetManager : public AssetManager {
public:
    WOGAssetManager();
    ~WOGAssetManager() override;
    using AssetManager::init;
    // Les archives XTRE sont reconnues à leur en-tête et gardées à part ; les autres sont montées par AssetManager.
    void init(std::vector<std::string> nameIds) override;
    // Nom cherché d'abord dans les archives à noms en clair, puis par son hachage dans les archives XTRE, dans
    // l'ordre de la liste. Une entrée trouvée dans une archive XTRE reste à cette archive (elle garde les fichiers
    // déjà décompressés).
    TreEntry *GetEntryByName(std::string name) override;
    std::vector<XTreArchive *> xtres;

private:
    void releaseXtres(void);
};
```


```cpp
//
//  WOGAssetManager.cpp
//  libRealSpace
//

#include "WOGAssetManager.h"
#include <algorithm>
#include <cctype>

WOGAssetManager::WOGAssetManager() {
}

// Chaque XTreArchive libère les entrées qu'elle a rendues et les données qu'elle a décompressées.
WOGAssetManager::~WOGAssetManager() {
    this->releaseXtres();
}

void WOGAssetManager::releaseXtres(void) {
    for (XTreArchive *xtre : this->xtres) {
        delete xtre;
    }
    this->xtres.clear();
}

void WOGAssetManager::init(std::vector<std::string> nameIds) {
    std::vector<std::string> named;
    this->releaseXtres();
    for (const std::string &nameId : nameIds) {
        FileData *fileData = this->GetFileData(nameId);
        if (fileData == nullptr) {
            printf("Archive absente : '%s'.\n", nameId.c_str());
            continue;
        }
        if (!XTreArchive::IsXtre(fileData->data, fileData->size)) {
            named.push_back(nameId);
            continue;
        }
        XTreArchive *xtre = new XTreArchive();
        if (xtre->InitFromRAM(nameId.c_str(), fileData->data, fileData->size)) {
            printf("Archive XTRE '%s' : %zu fichiers.\n", nameId.c_str(), xtre->GetNumFiles());
            this->xtres.push_back(xtre);
        } else {
            delete xtre;
        }
    }
    AssetManager::init(named);
}

TreEntry *WOGAssetManager::GetEntryByName(std::string name) {
    TreEntry *entry = AssetManager::GetEntryByName(name);
    if (entry != nullptr) {
        return entry;
    }
    std::string upper = name;
    std::transform(upper.begin(), upper.end(), upper.begin(), ::toupper);
    for (XTreArchive *xtre : this->xtres) {
        entry = xtre->GetEntryByName(upper.c_str());
        if (entry != nullptr) {
            return entry;
        }
    }
    return nullptr;
}
```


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

```cpp
//
//  main.cpp
//  libRealSpace
//
//  Wings of Glory on R4nkine: the main of neowog with the screen, the VGA, the loader, the renderer and the timer of
//  r4game. Pour l'instant, le chargement seul : les archives du jeu sont montées par WOGAssetManager (archives TRE à
//  noms en clair et archives XTRE à noms hachés) et les fichiers principaux sont vérifiés ; aucun écran du jeu n'est
//  encore porté (strike_commander_re/analysis/wings/IMPL_WOG_CHARGEMENT.md).
//

#include "../../strike_commander/precomp.h"
#include "../../r4game/R4Loader.h"
#include "../../r4game/R4Renderer.h"
#include "../../r4game/R4Screen.h"
#include "../../r4game/R4VGA.h"
#include "../../r4game/R4Timer.h"
#ifdef R4GAME_AUDIO
#include "../../r4game/R4Mixer.h"
#endif
#include "../../wings_of_glory/WOGAssetManager.h"
#include "../../engine/gametimer.h"

// Archives de Wings of Glory, dans l'ordre de recherche. Les lignes « = » de WG.CFG (WINGS_OF.EXE) : WOGDATA1 à
// WOGDATA3, WOGDAT3F et WOGDAT3G (cinématique 1 en français et en allemand) ; les lignes « @ » (GLORY.EXE) :
// FLIGHTHD et FLIGHTCD, archives XTRE. Un fichier présent dans les deux sortes d'archives y est identique.
static const char *WOG_ARCHIVES[] = {
    "WOGDATA1.TRE",
    "WOGDATA2.TRE",
    "WOGDATA3.TRE",
    "WOGDAT3F.TRE",
    "WOGDAT3G.TRE",
    "FLIGHTHD.TRE",
    "FLIGHTCD.TRE"
};

// Fichiers attendus après le chargement, un par sorte de données.
static const char *WOG_CHECKS[] = {
    "..\\..\\DATA\\GAMEFLOW\\GAMEFLOW.IFF",
    "..\\..\\DATA\\GAMEFLOW\\WWIOPTS.IFF",
    "..\\..\\DATA\\GAMEFLOW\\WWISHPS.PAK",
    "..\\..\\DATA\\GAMEFLOW\\WWIPALS.PAK",
    "..\\..\\DATA\\GAMEFLOW\\CONVDATA.IFF",
    "..\\..\\DATA\\PALETTE\\PALETTE.IFF",
    "..\\..\\DATA\\MIDGAMES\\MIDGAM01.PAK",
    "..\\..\\DATA\\NOISE\\CDCONVNS.PAK",
    "..\\..\\DATA\\TERRAIN\\MAP2.PAK",
    "..\\..\\DATA\\TXM\\TXMPACK.PAK",
    "..\\..\\DATA\\MISSIONS\\MISN-1.IFF"
};

static void loadWingsOfGlory(Loader *loader) {
    AssetManager &assets = AssetManager::getInstance();
    loader->setProgress(0.0f);
    std::vector<std::string> archives;
    for (const char *archive : WOG_ARCHIVES) {
        archives.push_back(archive);
    }
    assets.init(archives);
    loader->setProgress(50.0f);
    // Dossiers construits par le jeu (Path_BuildDataPath_1F0C4 de WINGS_OF.EXE) ; les fichiers d'options et
    // d'images sont WWIOPTS, WWISHPS et WWIPALS (chaînes de WINGS_OF.EXE), pas OPTIONS, OPTSHPS et OPTPALS.
    assets.intel_root_path = "..\\..\\DATA\\INTEL\\";
    assets.mission_root_path = "..\\..\\DATA\\MISSIONS\\";
    assets.object_root_path = "..\\..\\DATA\\OBJECTS\\";
    assets.sound_root_path = "..\\..\\DATA\\SOUND\\";
    assets.texture_root_path = "..\\..\\DATA\\TXM\\";
    assets.gameflow_root_path = "..\\..\\DATA\\GAMEFLOW\\";
    assets.gameflow_filename = assets.gameflow_root_path + "GAMEFLOW.IFF";
    assets.option_filename = assets.gameflow_root_path + "WWIOPTS.IFF";
    assets.optshps_filename = assets.gameflow_root_path + "WWISHPS.PAK";
    assets.optpals_filename = assets.gameflow_root_path + "WWIPALS.PAK";
    assets.navmap_filename = "..\\..\\DATA\\COCKPITS\\NAVMAP.IFF";
    assets.conv_pak_filename = assets.gameflow_root_path + "CONVSHPS.PAK";
    assets.conv_data_filename = assets.gameflow_root_path + "CONVDATA.IFF";
    assets.conv_pal_filename = assets.gameflow_root_path + "CONVPALS.PAK";
    assets.convpak_filename = assets.gameflow_root_path + "CONV.PAK";
    assets.txm_filename = assets.texture_root_path + "TXMPACK.PAK";
    int missing = 0;
    for (const char *check : WOG_CHECKS) {
        TreEntry *entry = assets.GetEntryByName(check);
        if (entry == nullptr) {
            printf("WOG: fichier absent : %s\n", check);
            missing++;
        } else {
            printf("WOG: %s, %zu octets\n", check, entry->size);
        }
    }
    printf("WOG: %d fichier(s) absent(s)\n", missing);
    loader->setProgress(70.0f);
    RSMixer::getInstance().init();
    loader->setProgress(90.0f);
    RSFontManager::getInstance().init();
    loader->setProgress(100.0f);
}

int main(int argc, char *argv[]) {
    Config &config = Config::getInstance();
    config.load("./assets/config.ini");
    GameTimer::getInstance().setTimer(std::make_unique<R4Timer>());
    SCRenderer::setInstance(std::make_unique<R4Renderer>());
    RSScreen::setInstance(std::make_unique<R4Screen>());
    RSVGA::setInstance(std::make_unique<R4VGA>());
    Loader::setInstance(std::make_unique<R4Loader>());
    // Après le chargeur : AssetManager garde une référence au chargeur dès sa construction.
    AssetManager::setInstance(std::make_unique<WOGAssetManager>());
    GameEngine::setInstance(std::make_unique<GameEngine>());
#ifdef R4GAME_AUDIO
    RSMixer::setInstance(std::make_unique<R4Mixer>());
#endif

    RSScreen &screen = RSScreen::instance();
    Loader &loader = Loader::getInstance();
    AssetManager &assets = AssetManager::getInstance();

    int width = config.getInt("Window", "width", 800);
    int height = config.getInt("Window", "height", 600);
    bool fullscreen = config.getBool("Window", "fullscreen", false);
    screen.init(width, height, fullscreen);
    width = screen.width;
    height = screen.height;
    config.setInt("Window", "width", width);
    config.setInt("Window", "height", height);
    screen.is_spfx_finished = false;
    while (!screen.is_spfx_finished) {
        screen.fxTurnOnTv();
        screen.refresh();
        SDL_PumpEvents();
    }
    assets.SetBase("./assets");
    loader.init();
    loader.startLoading(loadWingsOfGlory);
    while (!loader.isLoadingComplete()) {
        loader.runFrame();
        screen.refresh();
        SDL_PumpEvents();
    }
    GameEngine *game = &GameEngine::instance();
    game->init();
    SCState::getInstance().Reset();
    // Aucun écran de Wings of Glory n'est encore porté : le chargement terminé, le programme s'arrête.
    game->run();

    return EXIT_SUCCESS;
}
```


```cmake
# neowog_r4 : Wings of Glory sur R4nkine (l'écran, le VGA et le chargement de r4game) ; pour l'instant le chargement
# des archives (WOGAssetManager).
add_executable(neowog_r4 main.cpp)
target_include_directories(neowog_r4 PRIVATE ${SC_INCLUDES} ${CMAKE_SOURCE_DIR}/src ${SDL2_INCLUDE_DIRS} ${OPENGL_INCLUDE_DIR})
target_link_libraries(neowog_r4 PRIVATE r4game wings_of_glory strike_commander engine realspace commons ${SDL2_LIBRARIES} imgui::imgui ${OPENGL_LIBRARIES})
if(APPLE AND CMAKE_SYSTEM_PROCESSOR STREQUAL "arm64")
    target_link_options(neowog_r4 PRIVATE "-Wl,-no_fixup_chains")
endif()
```


`src/wings_of_glory/CMakeLists.txt` est celui de `pacific_strike`, avec le nom de la bibliothèque changé.

## 9. Suite possible

- **Premier écran.** La visionneuse d'objets de Strike Commander (`SCObjectViewer`) ne convient pas telle quelle :
  le `GAMEFLOW\OBJVIEW.PAK` de Wings of Glory a 12 entrées, d'autres tailles que celui de Strike Commander, et il
  faut le lire dans `WINGS_OF.EXE`.
- **Vol.** Il demande :
  - le terrain `MAP2.PAK`, une grille plate de 360 × 360 cases à classes et textures (README § 7.5 à § 7.7) ;
  - les missions `MISSIONS\MISN-n.IFF` (README § 8).
