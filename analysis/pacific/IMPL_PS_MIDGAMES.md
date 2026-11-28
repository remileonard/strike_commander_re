# Introduction et fins de Pacific Strike dans libRealSpace

Rédigé le 2026-11-28 à la demande de Rémi. Les cinématiques sont décrites dans `PACIFIC_CINEMATIQUES.md` (§ 11
introduction, § 12 fin du jeu) ; les fichiers sont au format de `SCAnimationArchive` (§ 13), produits par
`tools/ps_midgame_iff.py`.

## 1. Les fichiers livrés

Fichiers de libRealSpace complets, déjà modifiés, sous leur chemin d'origine dans `tools/ps_midgame_ref/librealspace/` :

| Fichier | Changement |
|---|---|
| `src/realspace/SCAnimationArchive.cpp` | `FindOrLoadPakArchive` : noms « archive#k » et réemploi d'une archive déjà chargée |
| `src/realspace/RSMidgame.h` | déclarations `InitFromBEGN`, `parseBEGN` |
| `src/realspace/RSMidgame.cpp` | `InitFromBEGN`, `parseBEGN` (textes `FORM BEGN`) |
| `src/pacific_strike/PSAnimationPlayer.h` | nouveau : `SCAnimationPlayer` avec les polices et textes de Pacific Strike |
| `src/pacific_strike/PSAnimationPlayer.cpp` | nouveau |
| `src/pacific_strike/PSGameFlow.h` | déclaration `playIntro` (depuis le portage des menus : retirée, voir § 5) |
| `src/pacific_strike/PSGameFlow.cpp` | `opPlayEnding` joue les fins 1 à 5 ; `playIntro` passé au menu (§ 5) |
| `src/executables/ps/main.cpp` | lancement de l'introduction ; depuis le portage des menus, lancement de `PSMainMenu` (§ 5) |
| `CMakeLists.txt` | copie des 7 fichiers `PS_*.IFF` dans `assets` |
| `resources/PS_INTRO_1.IFF`, `PS_INTRO_2.IFF`, `PS_ENDING_1.IFF` à `PS_ENDING_5.IFF` | les cinématiques |

`src/pacific_strike/CMakeLists.txt` prend déjà tous les `.cpp` du dossier : rien à ajouter pour `PSAnimationPlayer`.

**Vérification** (`tools/ps_midgame_ref/build.sh <libRealSpace>`) : compilation de `PSAnimationPlayer.cpp`,
`PSGameFlow.cpp`, `main.cpp`, `SCAnimationPlayer.cpp` et `SCGameFlow.cpp` (sans édition de liens), puis essai
`ps_midgame_test` (`tools/ps_midgame_ref/ps_midgame_test.cpp`) qui lit les 7 fichiers avec `SCAnimationArchive` et
les textes avec `RSMidgame` sur `PACIFIC.DAT` :

| Fichier | Plans | Calques | Palettes | Voix trouvées | Sous-titres trouvés |
|---|---|---|---|---|---|
| `PS_INTRO_1.IFF` | 14 | 309 | 13 | 12 | 9 |
| `PS_INTRO_2.IFF` | 2 | 114 | 2 | 3 | 0 |
| `PS_ENDING_1.IFF` | 8 | 237 | 8 | 0 | 9 |
| `PS_ENDING_2.IFF` | 6 | 116 | 6 | 0 | 7 |
| `PS_ENDING_3.IFF` | 5 | 112 | 5 | 0 | 4 |
| `PS_ENDING_4.IFF` | 6 | 110 | 6 | 0 | 6 |
| `PS_ENDING_5.IFF` | 5 | 154 | 5 | 0 | 7 |

Chaque calque trouve ses images et chaque palette son entrée. Manquent seulement ce que les données n'ont pas :
la voix banque 3 rang 8 (fins 2 et 3) et le texte 12 d'`ENDTEXT3.IFF` (fin 3), voir `PACIFIC_CINEMATIQUES.md` § 12.4.
Le jeu n'a pas été lancé (pas d'écran dans le conteneur).

## 2. `SCAnimationArchive::FindOrLoadPakArchive`

Toutes les archives d'un fichier (calques `BKGD` / `SPRI`, palettes `PALS`, sons `SOND`) passent par cette fonction.
`INTRO.PAK`, `ENDGAME.PAK` et `STRTSPCH.PAK` ont des entrées qui sont elles-mêmes des archives : le fichier les
écrit « `..\..\DATA\MIDGAMES\INTRO.PAK#3` ». La partie avant `#` est chargée comme avant ; l'entrée k est lue
avec `PakArchive::InitFromRAM`, qui décompresse ses entrées (type 3 PKWARE pour les images, type 5 pour les voix).
Une archive déjà chargée par le même fichier est réemployée au lieu d'être relue à chaque calque.

```cpp
// Archive d'un calque, d'une palette ou d'un son. « <archive>#<k> » désigne l'entrée k de l'archive, lue elle-même
// comme une archive : INTRO.PAK, ENDGAME.PAK et les banques de STRTSPCH.PAK de Pacific Strike
// (strike_commander_re/analysis/pacific/PACIFIC_CINEMATIQUES.md § 13.3). Une archive déjà chargée est réutilisée.
PakArchive* SCAnimationArchive::FindOrLoadPakArchive(const std::string& name) {
    for (const PakArchiveRef &ref : pakArchives) {
        if (ref.name == name) {
            return ref.archive;
        }
    }
    size_t hash = name.rfind('#');
    if (hash != std::string::npos) {
        PakArchive *parent = FindOrLoadPakArchive(name.substr(0, hash));
        if (parent == nullptr) {
            return nullptr;
        }
        int index = std::atoi(name.substr(hash + 1).c_str());
        PakEntry *inner = parent->GetEntry(index);
        if (inner == nullptr || inner->size == 0) {
            return nullptr;
        }
        PakArchive *archive = new PakArchive();
        archive->InitFromRAM(name.c_str(), inner->data, inner->size);
        PakArchiveRef ref;
        ref.name = name;
        ref.archive = archive;
        pakArchives.push_back(ref);
        return archive;
    }
    AssetManager& Assets = AssetManager::getInstance();
    // Sinon, tenter de charger l'archive depuis les assets
    TreEntry* entry = Assets.GetEntryByName(name.c_str());
    if (entry != nullptr) {
        PakArchive* archive = new PakArchive();
        archive->InitFromRAM(name.c_str(), entry->data, entry->size);

        // Ajouter à la liste des archives chargées
        PakArchiveRef ref;
        ref.name = name;
        ref.archive = archive;
        pakArchives.push_back(ref);

        return archive;
    }

    return nullptr;
}
```

## 3. `RSMidgame::InitFromBEGN` et `parseBEGN`

Les `TEXE` des fichiers Pacific Strike ont la clé `STRTTEXT` ou `ENDTEXTn` et le rang du chunk `TEXT`.
`InitFromBEGN` range les textes d'un fichier `FORM BEGN` sous une clé, avec le lecteur de texte existant
(`parseMG_DATA_TEXT`).

```cpp
// STRTTEXT.IFF et ENDTEXTn.IFF : FORM BEGN, un chunk TEXT par sous-titre, dans l'ordre (Intro_LoadSubtitles_D4FA0,
// Ending_LoadSubtitles_E16DE). Le numéro d'un TEXE est le rang du chunk TEXT.
void RSMidgame::InitFromBEGN(const std::string &key, uint8_t *data, size_t size) {
    this->tmp_key = key;
    this->midgame_texts[key].DATA.clear();
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["BEGN"] = std::bind(&RSMidgame::parseBEGN, this, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
}
```

```cpp
void RSMidgame::parseBEGN(uint8_t *data, size_t size) {
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["TEXT"] = std::bind(&RSMidgame::parseMG_DATA_TEXT, this, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
}
```

## 4. `PSAnimationPlayer`

`SCAnimationPlayer::init` charge les PAK des cinématiques de Strike Commander, `MIDGAMES.IFF`, la police de mid1, et
joue `MID_1.IFF` (`initMid1`). `PSAnimationPlayer` remplace seulement `init` : textes `STRTTEXT` et `ENDTEXT1` à
`ENDTEXT5`, police `CONVFONT` en 0 et 1 (les fichiers emploient la police 1), palettes de départ ; `loadFile` lit un
fichier comme `SCGameFlow::playMidGame`. Le reste (`runFrame`, plans, calques, fondu, sons) est celui de
`SCAnimationPlayer`, comme `PSConvPlayer` pour `SCConvPlayer`.

```cpp
#pragma once
//
//  PSAnimationPlayer.h
//  libRealSpace
//
//  Cinématiques de Pacific Strike (introduction, fins) dans le format de SCAnimationArchive : SCAnimationPlayer avec
//  les polices et les textes de Pacific Strike (strike_commander_re/analysis/pacific/PACIFIC_CINEMATIQUES.md § 13).
//

#include "../strike_commander/precomp.h"

class PSAnimationPlayer : public SCAnimationPlayer {
public:
    PSAnimationPlayer();
    ~PSAnimationPlayer();
    // Polices et textes de Pacific Strike ; ne charge ni les PAK des cinématiques de Strike Commander ni MID_1.IFF.
    void init() override;
    // Charge un fichier de cinématique (./assets/PS_INTRO_1.IFF…) ; rend false s'il n'est pas lu.
    bool loadFile(const std::string &filename);

private:
    void loadSubtitles(const std::string &key, const std::string &filename);
};

```

```cpp
//
//  PSAnimationPlayer.cpp
//  libRealSpace
//

#include "PSAnimationPlayer.h"

PSAnimationPlayer::PSAnimationPlayer() {
}

PSAnimationPlayer::~PSAnimationPlayer() {
}

// Sous-titres : STRTTEXT.IFF (introduction, Intro_LoadSubtitles_D4FA0) et ENDTEXT1.IFF à ENDTEXT5.IFF (fins,
// Ending_LoadSubtitles_E16DE), clés STRTTEXT et ENDTEXTn des TEXE. Polices : 0 et 1 = CONVFONT (le jeu écrit les
// sous-titres avec CONVFONT ; les fichiers emploient la police 1).
void PSAnimationPlayer::init() {
    this->midgame_text_db = new RSMidgame();
    this->loadSubtitles("STRTTEXT", "..\\..\\DATA\\GAMEFLOW\\STRTTEXT.IFF");
    for (int n = 1; n <= 5; n++) {
        std::string key = "ENDTEXT" + std::to_string(n);
        this->loadSubtitles(key, "..\\..\\DATA\\GAMEFLOW\\" + key + ".IFF");
    }
    RSFont *font = FontManager.GetFont("..\\..\\DATA\\FONTS\\CONVFONT.SHP");
    this->fonts.clear();
    this->fonts.push_back(font);
    this->fonts.push_back(font);
    this->original_palette.CopyFromOtherPalette(VGA.getPalette(), false);
    this->previous_palette.CopyFromOtherPalette(VGA.getPalette(), false);
    this->palette.CopyFromOtherPalette(VGA.getPalette(), false);
    this->shot_counter = 0;
    this->fps_counter = 0;
    this->fps = 1;
}

void PSAnimationPlayer::loadSubtitles(const std::string &key, const std::string &filename) {
    TreEntry *entry = Assets.GetEntryByName(filename.c_str());
    if (entry == nullptr) {
        printf("PS MIDGAME: %s introuvable\n", filename.c_str());
        return;
    }
    this->midgame_text_db->InitFromBEGN(key, entry->data, entry->size);
}

bool PSAnimationPlayer::loadFile(const std::string &filename) {
    SCAnimationArchive archive;
    std::vector<MIDGAME_SHOT *> shots;
    if (!archive.LoadFromFile(filename.c_str(), shots)) {
        printf("PS MIDGAME: lecture impossible de %s\n", filename.c_str());
        return false;
    }
    this->midgames_shots[1] = shots;
    for (auto shot : shots) {
        this->resetShot(shot);
    }
    this->shot_counter = 0;
    this->fps = 1;
    this->frame_tick = (uint64_t)SDL_GetTicks() * 60 / 1000;
    printf("PS MIDGAME: %s, %zu plans\n", filename.c_str(), shots.size());
    return true;
}

```

## 5. `PSGameFlow::playIntro` et `PSGameFlow::opPlayEnding`

> **Mise à jour (portage des menus, `IMPL_PS_MENUS.md` § 4.5) :** dans le jeu, l'introduction est jouée par le menu
> principal. `playIntro` est passée telle quelle dans `PSMainMenu::playIntro` (avec sa propre file d'activités) et
> retirée de `PSGameFlow` ; `main.cpp` lance `PSMainMenu`. Les fichiers de `tools/ps_midgame_ref/` sont dans cet état ;
> le code ci-dessous est celui de la première livraison.

L'introduction est mise dans la file `pending_activities` : `PS_INTRO_1.IFF`, conversation 182 (`playConv`, donc
`PSConvPlayer`), `PS_INTRO_2.IFF`, conversation 183. `main.cpp` l'appelle juste après `gameflow->init()` ; le
déroulement commence ensuite. `PLAY_ENDING` avec 1 à 5 joue `PS_ENDING_n.IFF` ; les autres valeurs (funérailles)
restent à porter.

```cpp
// Intro_Play_D6C6E : titres, panorama et scènes 2 à 5 (PS_INTRO_1.IFF), conversation 182, dernière scène
// (PS_INTRO_2.IFF), conversation 183 (strike_commander_re/analysis/pacific/PACIFIC_CINEMATIQUES.md § 11 et § 13).
// Les conversations passent par le lecteur de conversations.
void PSGameFlow::playIntro() {
    const char *parts[2] = {
        "./assets/PS_INTRO_1.IFF",
        "./assets/PS_INTRO_2.IFF"
    };
    const uint8_t conversations[2] = {
        182,
        183
    };
    for (int i = 0; i < 2; i++) {
        PSAnimationPlayer *intro = new PSAnimationPlayer();
        intro->init();
        if (intro->loadFile(parts[i])) {
            this->pending_activities.push(intro);
        } else {
            delete intro;
        }
        this->playConv(conversations[i]);
    }
}
```

```cpp
// PLAY_ENDING (2) : Gameflow_PlayEndingOrFuneral_C798D. n de 1 à 5 : fin n (Gameflow_PlayEndText_E3517), fichier
// PS_ENDING_n.IFF (strike_commander_re/analysis/pacific/PACIFIC_CINEMATIQUES.md § 12 et § 13) ; autre n : funérailles
// (FUNERAL.PAK), pas encore portées.
void PSGameFlow::opPlayEnding(EFCT *instruction) {
    if (!this->scriptExecuting()) {
        return;
    }
    if (instruction->value < 1 || instruction->value > 5) {
        printf("PS GAMEFLOW: PLAY_ENDING %d, funerailles pas encore portees\n", instruction->value);
        return;
    }
    PSAnimationPlayer *ending = new PSAnimationPlayer();
    ending->init();
    std::string filename = "./assets/PS_ENDING_" + std::to_string(instruction->value) + ".IFF";
    if (ending->loadFile(filename)) {
        this->pending_activities.push(ending);
    } else {
        delete ending;
    }
}
```

Dans `main.cpp` :

```cpp
    PSGameFlow *gameflow = new PSGameFlow();
    gameflow->init();
    game->addActivity(gameflow);
    // Introduction (Intro_Play_D6C6E), jouée une fois au lancement, avant le déroulement.
    gameflow->playIntro();
```

## 6. Ce qui reste hors du format

Voir `PACIFIC_CINEMATIQUES.md` § 13.4 : fondus vers le noir et depuis une couleur, passage du gris à la couleur du
panorama, attente de la fin de la musique après chaque fin. L'introduction du jeu n'affiche ses sous-titres que si
la parole est coupée ; les fichiers ont la voix et le texte (comme les `MID_*.IFF` produits avec `--sous-titres`).
