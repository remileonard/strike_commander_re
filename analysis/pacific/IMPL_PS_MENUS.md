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
| menu principal | fond, panneau, palette, police, six boutons et leurs touches, boutons Continue Game et Load Game selon les fichiers présents, introduction avant le premier affichage, retour à l'introduction après 2 000 tops (33 s) sans choix, morceau 6 | attente sur le fond seul (`sub_5EE45`) |
| Start New Game | état de la partie remis à zéro, plaque d'identité (3 champs, règles de saisie, grade), puis `PSGameFlow` | `sub_CC810` appelée à la fin de la plaque |
| Continue Game | bouton, contrôle de la signature, reprise de `gensave.tmp` (`README.md` § 3.9) | |
| Load Game | bouton, fenêtre `PSFileRequester` et chargement (`README.md` § 3.9) | |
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

```
ok : police MMSML.SHP chargée à la demande
ok : police TAGFONT.SHP chargée à la demande
ok : introduction mise en file avant le menu (2 cinématiques et 2 conversations)
ok : menu principal en haut de la pile après l'introduction
ok : touche I : Instant Action
ok : Échap sur le choix des cibles : retour au menu
ok : Échap sur le choix de l'avion : retour au menu
ok : Land Attack, touche J : vol de INST-M2.IFF
ok : fin du vol : retour au menu
ok : touche D : générique
ok : fin du générique : retour au menu
ok : touche V : visionneuse d'objets
ok : fin de la visionneuse : retour au menu
ok : touche S : plaque d'identité
ok : nom : SMITH
ok : prénom : JOHN (le chiffre est refusé)
ok : indicatif : ACE
ok : après la plaque : déroulement de la campagne (ou son premier vol)
0 erreur(s)
```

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

```cpp
// Police absente de la liste chargée par init (par exemple FONTS\\MMSML.SHP ou FONTS\\TAGFONT.SHP de Pacific Strike) :
// lue dans les données à la première demande, puis gardée.
RSFont* RSFontManager::GetFont(const char* name){
    auto found = fonts.find(name);
    if (found != fonts.end()) {
        return found->second;
    }
    TreEntry* fontEntry = AssetManager::instance().GetEntryByName(name);
    if (fontEntry == nullptr) {
        return nullptr;
    }
    PakArchive fontArch;
    fontArch.InitFromRAM(name, fontEntry->data, fontEntry->size);
    RSFont *font = new RSFont();
    font->InitFromPAK(&fontArch);
    fonts[name] = font;
    return font;
}
```


### 4.2 `SCMainMenu`

`OnViewObject`, `OnLoadGame`, `OnContinue` et `findLatestSave` étaient privées : elles passent en `protected`, et les
trois premières deviennent virtuelles, pour que `PSMainMenu` les redéfinisse. Le fichier `.cpp` ne change pas.

```cpp
protected:
    virtual void LoadGame(std::string filename);
    virtual void OnTrainingMission();
    virtual void OnStartNewGame();
    // Rendues accessibles et redéfinissables pour le menu de Pacific Strike (PSMainMenu).
    virtual void OnViewObject();
    virtual void OnLoadGame();
    virtual void OnContinue(void);
    std::string findLatestSave();
    SCFileRequester *frequest{nullptr};
    SCState &GameState = SCState::getInstance();
```


### 4.3 `SCCredit`

Deux réglages : `play_music` (le menu de Pacific Strike demande lui-même le morceau 5 avant le générique) et
`show_score` (le générique de `PACIFIC.EXE` ne cite aucune chaîne de score). Les deux valent vrai par défaut : Strike
Commander ne change pas.

```cpp
    bool the_end_only{ false };   // argument 1 de Credits_Play_BDE10
    bool wait_music_end{ false }; // fin de la cinématique 33 (sub_A3C30) : « THE END » attend aussi la fin de la musique
    // Pacific Strike (menu principal) : la musique est demandée par le menu avant le générique, et aucun texte de
    // score n'apparaît dans le générique de PACIFIC.EXE (Credits_Run_C4440).
    bool play_music{ true };
    bool show_score{ true };
```


```cpp
// Première image de l'activité : la musique et l'horloge partent quand le générique s'affiche, pas quand le
// déroulement le met en file.
void SCCredit::begin(void) {
    this->started = true;
    this->escape_latched = false;
    if (this->the_end_only) {
        this->screen = Screen::THE_END;
        this->setShownPalette(std::vector<uint8_t>(768, 0));
        this->startFade(this->credits.palette_rgb, Phase::THE_END_HOLD);
        printf("CREDITS: « THE END » seul\n");
        return;
    }
    if (this->play_music) {
        Mixer.switchBank(0);
        Mixer.playMusic(24);
    }
    this->setShownPalette(this->credits.palette_rgb);
    this->group_y = 200;
    this->first_line = 0;
    this->end_reached = false;
    this->frame_tick = this->now();
    this->screen = Screen::SCROLL;
    this->phase = Phase::SCROLL;
    printf("CREDITS: défilement\n");
}
```


```cpp
// Écran noir, textes du score, fondu depuis le noir ; Échap n'est plus pris (byte_495FC = 0) avant l'attente.
void SCCredit::enterScore(void) {
    if (!this->show_score) {
        this->phase = Phase::DONE;
        return;
    }
    printf("CREDITS: score final %d\n", GameState.score);
    this->screen = Screen::SCORE;
    this->setShownPalette(std::vector<uint8_t>(768, 0));
    this->startFade(this->credits.palette_rgb, Phase::SCORE_WAIT);
}
```


### 4.4 `SCObjectViewer`

Musique de la visionneuse réglable ; par défaut banque 0, morceau 25, comme avant.

```cpp
    float zoomFactor;
    // Musique de la visionneuse : banque 0, morceau 25 dans Strike Commander ; Pacific Strike demande le morceau 7
    // (ObjectViewer_Run_CFD84, Music_SetPendingTune_5ED30), banque 1 comme SET_MUSIC du déroulement.
    uint8_t music_bank{ 0 };
    uint32_t music_track{ 25 };
```


```cpp
void SCObjectViewer::focus(void) {
    this->focused = true;
    if (!this->music_playing) {
        Mixer.switchBank(this->music_bank);
        Mixer.playMusic(this->music_track);
        this->music_playing = true;
    }
}
```


### 4.5 `PSGameFlow` et `main.cpp`

Dans le jeu, l'introduction est jouée par le menu principal (`MainMenu_Run_C9750`), pas par le déroulement :
`PSGameFlow::playIntro` (`IMPL_PS_MIDGAMES.md`) devient `PSMainMenu::playIntro`, sans autre changement, et
disparaît de `PSGameFlow`. `main` crée le menu au lieu du déroulement.

```cpp
int main(int argc, char* argv[]) {
    Config &config = Config::getInstance();
    config.load("./assets/config.ini");
    GameTimer::getInstance().setTimer(std::make_unique<DesktopTimer>());
    SCRenderer::setInstance(std::make_unique<SCRenderer>());
    RSScreen::setInstance(std::make_unique<RSScreen>());
    GameEngine::setInstance(std::make_unique<GameEngine>());

    RSScreen &screen = RSScreen::instance();
    Loader& loader = Loader::getInstance();
    AssetManager& assets = AssetManager::getInstance();

    int width = config.getInt("Window", "width", 800);
    int height = config.getInt("Window", "height", 600);
    bool fullscreen = config.getBool("Window", "fullscreen", false);
    screen.init(width,height,fullscreen);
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
    loader.startLoading([](Loader* loader) {
        AssetManager& assets = AssetManager::getInstance();
        loader->setProgress(0.0f);
        std::vector<std::string> cdTreFiles = {
            "PACIFIC.DAT"
        };
        assets.init(cdTreFiles);
        loader->setProgress(50.0f);
        assets.intel_root_path = "..\\..\\DATA\\INTEL\\";
        assets.mission_root_path = "..\\..\\DATA\\MISSIONS\\";
        assets.object_root_path = "..\\..\\DATA\\OBJECTS\\";
        assets.sound_root_path = "..\\..\\DATA\\SOUND\\";
        assets.texture_root_path = "..\\..\\DATA\\TXM\\";
        assets.gameflow_root_path = "..\\..\\DATA\\GAMEFLOW\\";

        assets.gameflow_filename = assets.gameflow_root_path+"GAMEFLOW.IFF";
        assets.optshps_filename = assets.gameflow_root_path+"OPTSHPS.PAK";
        assets.optpals_filename = assets.gameflow_root_path+"OPTPALS.PAK";
        assets.optfont_filename = assets.gameflow_root_path+"OPTFONT.IFF";
        assets.navmap_filename = "..\\..\\DATA\\COCKPITS\\NAVMAP.IFF";
        assets.conv_pak_filename = assets.gameflow_root_path+"CONVSHPS.PAK";
        assets.option_filename = assets.gameflow_root_path+"OPTIONS.IFF";
        assets.conv_data_filename = assets.gameflow_root_path+"CONVDATA.IFF";
        assets.conv_pal_filename = assets.gameflow_root_path+"CONVPALS.PAK";
        assets.txm_filename = assets.texture_root_path+"TXMPACK.PAK";
        assets.acc_filename = assets.texture_root_path+"ACCPACK.PAK";
        assets.convpak_filename = assets.gameflow_root_path+"CONV.PAK";
        RSMixer::getInstance().init();
        loader->setProgress(60.0f);
        RSFontManager::getInstance().init();
        loader->setProgress(70.0f);
        ConvAssetManager::setInstance(std::make_unique<PSConvAssetManager>());
        ConvAssetManager::getInstance().init();
        loader->setProgress(90.0f);
        RSSound::setInstance(std::make_unique<PSSound>());
        RSSound::getInstance().init();
        loader->setProgress(100.0f);
    });
    while (!loader.isLoadingComplete()) {
        loader.runFrame();
        screen.refresh();
        SDL_PumpEvents();
    }
    GameEngine *game = &GameEngine::instance();
    game->init();
    SCState::getInstance().Reset();
    PSState::getInstance().Reset();
    // Menu principal (MainMenu_Run_C9750) : il joue l'introduction (Intro_Play_D6C6E) avant de s'afficher, puis lance
    // la campagne, Instant Action, la visionneuse d'objets ou le générique.
    PSMainMenu *mainMenu = new PSMainMenu();
    mainMenu->init();
    game->addActivity(mainMenu);
    game->run();

    return EXIT_SUCCESS;
}
```


## 5. Nouvelles classes

### 5.1 `PSMenuKeys`

Chaque bouton du jeu porte le code clavier de sa touche. Une action de clavier est créée par touche, au-dessus de
`InputAction::CUSTOM_ACTION_START`, liée une seule fois même si plusieurs menus la demandent.

```cpp
//
//  PSMenuKeys.h
//  libRealSpace
//
//  Touches de raccourci des boutons des menus de Pacific Strike. Dans PACIFIC.EXE, chaque bouton porte le code
//  clavier de sa touche (mot haut de l'argument de son allocation, strike_commander_re/analysis/pacific/PACIFIC_MENU.md
//  § 4). Ici une action de clavier est créée par touche, à partir de InputAction::CUSTOM_ACTION_START.
//

#pragma once
#include "../strike_commander/precomp.h"

// Action liée à la touche ; la liaison n'est créée qu'une fois, même si plusieurs menus la demandent.
InputAction psMenuKeyAction(SDL_Scancode key);
bool psMenuKeyPressed(SDL_Scancode key);
```


```cpp
//
//  PSMenuKeys.cpp
//  libRealSpace
//

#include "PSMenuKeys.h"
#include <unordered_set>

InputAction psMenuKeyAction(SDL_Scancode key) {
    static std::unordered_set<int> bound;
    InputAction action = CreateAction(InputAction::CUSTOM_ACTION_START, static_cast<int>(key));
    if (bound.find(static_cast<int>(key)) == bound.end()) {
        Keyboard *keyboard = GameEngine::instance().getKeyboard();
        if (keyboard != nullptr) {
            keyboard->registerAction(action);
            keyboard->bindKeyToAction(action, key);
            bound.insert(static_cast<int>(key));
        }
    }
    return action;
}

bool psMenuKeyPressed(SDL_Scancode key) {
    Keyboard *keyboard = GameEngine::instance().getKeyboard();
    if (keyboard == nullptr) {
        return false;
    }
    return keyboard->isActionJustPressed(psMenuKeyAction(key));
}
```


### 5.2 `PSMainMenu`

Dérive de `SCMainMenu`. `runFrame` met en file l'introduction au premier passage, puis la fait jouer activité par
activité (comme `SCGameFlow` avec `pending_activities`) ; ensuite il traite les boutons et les touches et dessine le
menu. À chaque retour au menu (`focus`), les fichiers de sauvegarde sont recherchés de nouveau et le délai repart,
comme quand `MainMenu_DispatchChoice_6140D` rappelle `MainMenu_Run_C9750`. `unFocus` n'arrête pas la musique : le
générique garde le morceau 5 demandé par le menu.

```cpp
//
//  PSMainMenu.h
//  libRealSpace
//
//  Menu principal de Pacific Strike : MainMenu_Run_C9750 (dessin, boutons, délai) et MainMenu_DispatchChoice_6140D
//  (suite donnée au choix) de PACIFIC.EXE, strike_commander_re/analysis/pacific/PACIFIC_MENU.md.
//

#pragma once
#include "../strike_commander/precomp.h"
#include <queue>

class PSMainMenu : public SCMainMenu {
public:
    // Valeur rendue par chaque bouton ([bouton+34] dans MainMenu_Run_C9750) ; 6 = aucun choix.
    enum Choice {
        CHOICE_START_NEW_GAME = 0,
        CHOICE_CONTINUE = 1,
        CHOICE_LOAD_GAME = 2,
        CHOICE_INSTANT_ACTION = 3,
        CHOICE_VIEW_OBJECTS = 4,
        CHOICE_CREDITS = 5,
        CHOICE_NONE = 6
    };

    PSMainMenu();
    ~PSMainMenu();
    void init(void) override;
    void runFrame(void) override;
    void focus(void) override;
    void unFocus(void) override;
    void playIntro(void);

protected:
    void OnStartNewGame() override;
    void OnContinue(void) override;
    void OnLoadGame() override;
    void OnViewObject() override;
    void OnInstantAction(void);
    void OnCredits(void);

private:
    // Une ligne du menu : texte, bouton et touche.
    struct MenuEntry {
        std::string label;
        Point2D text;
        int button_y{ 0 };
        Choice choice{ CHOICE_NONE };
        SDL_Scancode key{ SDL_SCANCODE_UNKNOWN };
        bool shown{ true };
    };

    RLEShape background;
    RLEShape panel;
    RSFont *font{ nullptr };
    std::vector<MenuEntry> entries;
    std::queue<IActivity *> pending_activities;
    // byte_7D13E et byte_7A178 du jeu : l'introduction passe avant le menu quand les deux valent faux.
    bool skip_intro{ false };
    bool intro_played{ false };
    bool has_resume_file{ false };
    bool has_save_files{ false };
    uint64_t idle_start{ 0 };

    uint64_t now(void) const;
    void loadImages(void);
    void checkSaveFiles(void);
    void buildEntries(void);
    void addButton(MenuEntry &entry);
    void choose(Choice choice);
    void checkHotkeys(void);
    void openSavedGame(std::string filename);
    void drawPanel(void);
    void drawMenu(void);
};
```


```cpp
//
//  PSMainMenu.cpp
//  libRealSpace
//
//  Menu principal de Pacific Strike (strike_commander_re/analysis/pacific/PACIFIC_MENU.md).
//

#include "PSMainMenu.h"
#include "PSAnimationPlayer.h"
#include "PSConvplayer.h"
#include "PSGameFlow.h"
#include "PSInstantAction.h"
#include "PSMenuKeys.h"
#include "PSRegister.h"
#include "PSState.h"
#include <filesystem>

// Fenêtre du menu (60, 30)-(259, 169) : textes, boutons et ligne sont placés par rapport à son coin.
static const int MENU_X = 60;
static const int MENU_Y = 30;
// Délai sans choix avant le retour à l'introduction : 2 000 tops de l'horloge du jeu (dword_7B29D, 60 par seconde).
static const uint64_t MENU_IDLE_TICKS = 2000;

PSMainMenu::PSMainMenu() {
}

PSMainMenu::~PSMainMenu() {
}

// Horloge du jeu : 60 tops par seconde.
uint64_t PSMainMenu::now(void) const {
    return (uint64_t)SDL_GetTicks() * 60 / 1000;
}

void PSMainMenu::init(void) {
    this->loadImages();
    this->font = FontManager.GetFont("..\\..\\DATA\\FONTS\\MMSML.SHP");
    this->checkSaveFiles();
    this->buildEntries();
    this->idle_start = this->now();
}

// Fond OPTSHPS.PAK entrée 85, panneau entrée 86 posé en (60, 30), palette OPTPALS.PAK entrée 17.
void PSMainMenu::loadImages(void) {
    TreEntry *shapesEntry = Assets.GetEntryByName(Assets.optshps_filename);
    PakArchive shapes;
    shapes.InitFromRAM("OPTSHPS.PAK", shapesEntry->data, shapesEntry->size);
    this->background.InitFromPakEntry(shapes.GetEntry(85));
    this->panel.InitFromPakEntry(shapes.GetEntry(86));
    Point2D panelPosition = {
        MENU_X,
        MENU_Y
    };
    this->panel.SetPosition(&panelPosition);

    this->palette = *VGA.getPalette();
    TreEntry *palettesEntry = Assets.GetEntryByName(Assets.optpals_filename);
    PakArchive palettes;
    palettes.InitFromRAM("OPTPALS.PAK", palettesEntry->data, palettesEntry->size);
    ByteStream paletteReader;
    paletteReader.Set(palettes.GetEntry(17)->data, palettes.GetEntry(17)->size);
    this->palette.ReadPatch(&paletteReader);
}

// Continue Game : fichier de reprise .\gensave.tmp (table des chemins de STRING.IFF : entrées 0, 51 et 88).
// Load Game : au moins un fichier *.sav valide dans le dossier courant. Un fichier est valide si sa signature est bonne
// (sub_757F9).
void PSMainMenu::checkSaveFiles(void) {
    this->has_resume_file = PSState::checkVersion(PSState::RESUME_FILE);
    this->has_save_files = !PSState::listSaves().empty();
}

// Textes (coordonnées dans la fenêtre), boutons (x = 11, 210 × 15) et touches de MainMenu_Run_C9750.
void PSMainMenu::buildEntries(void) {
    this->entries.clear();
    for (SCButton *button : this->buttons) {
        delete button;
    }
    this->buttons.clear();

    MenuEntry startNewGame;
    startNewGame.label = "Start New Game";
    startNewGame.text = {
        47,
        30
    };
    startNewGame.button_y = 23;
    startNewGame.choice = CHOICE_START_NEW_GAME;
    startNewGame.key = SDL_SCANCODE_S;
    this->entries.push_back(startNewGame);

    MenuEntry instantAction;
    instantAction.label = "Instant Action";
    instantAction.text = {
        50,
        47
    };
    instantAction.button_y = 43;
    instantAction.choice = CHOICE_INSTANT_ACTION;
    instantAction.key = SDL_SCANCODE_I;
    this->entries.push_back(instantAction);

    MenuEntry viewObjects;
    viewObjects.label = "View Objects";
    viewObjects.text = {
        56,
        64
    };
    viewObjects.button_y = 59;
    viewObjects.choice = CHOICE_VIEW_OBJECTS;
    viewObjects.key = SDL_SCANCODE_V;
    this->entries.push_back(viewObjects);

    MenuEntry credits;
    credits.label = "Display Credits";
    credits.text = {
        50,
        81
    };
    credits.button_y = 75;
    credits.choice = CHOICE_CREDITS;
    credits.key = SDL_SCANCODE_D;
    this->entries.push_back(credits);

    MenuEntry continueGame;
    continueGame.label = "Continue Game";
    continueGame.text = {
        47,
        98
    };
    continueGame.button_y = 91;
    continueGame.choice = CHOICE_CONTINUE;
    continueGame.key = SDL_SCANCODE_C;
    continueGame.shown = this->has_resume_file;
    this->entries.push_back(continueGame);

    MenuEntry loadGame;
    loadGame.label = "Load Game";
    loadGame.text = {
        50,
        115
    };
    loadGame.button_y = 107;
    loadGame.choice = CHOICE_LOAD_GAME;
    loadGame.key = SDL_SCANCODE_L;
    loadGame.shown = this->has_save_files;
    this->entries.push_back(loadGame);

    for (MenuEntry &entry : this->entries) {
        if (entry.shown) {
            this->addButton(entry);
        }
    }
}

void PSMainMenu::addButton(MenuEntry &entry) {
    SCButton *button = new SCButton();
    Point2D position = {
        MENU_X + 11,
        MENU_Y + entry.button_y
    };
    Point2D dimension = {
        210,
        15
    };
    button->initBehavior(std::bind(&PSMainMenu::choose, this, entry.choice), position, dimension);
    this->buttons.push_back(button);
    psMenuKeyAction(entry.key);
}

// Le menu est redessiné à chaque retour (MainMenu_DispatchChoice_6140D le rappelle) : les fichiers de sauvegarde sont
// recherchés de nouveau et le délai repart. Morceau 6 demandé par le menu, banque 1 comme SET_MUSIC du déroulement.
void PSMainMenu::focus(void) {
    this->focused = true;
    this->checkSaveFiles();
    this->buildEntries();
    this->idle_start = this->now();
    if (this->pending_activities.empty() && this->intro_played) {
        Mixer.switchBank(1);
        Mixer.playMusic(6);
        this->music_playing = true;
    }
}

// La musique n'est pas arrêtée ici : le générique garde le morceau 5 demandé par le menu.
void PSMainMenu::unFocus(void) {
    this->focused = false;
    this->music_playing = false;
}

// Intro_Play_D6C6E : titres, panorama et scènes 2 à 5 (PS_INTRO_1.IFF), conversation 182, dernière scène
// (PS_INTRO_2.IFF), conversation 183. Les conversations passent par le lecteur de conversations.
void PSMainMenu::playIntro(void) {
    const char *parts[2] = {
        "./assets/PS_INTRO_1.IFF",
        "./assets/PS_INTRO_2.IFF"
    };
    const uint8_t conversations[2] = {
        182,
        183
    };
    Mixer.stopMusic();
    for (int i = 0; i < 2; i++) {
        PSAnimationPlayer *intro = new PSAnimationPlayer();
        intro->init();
        if (intro->loadFile(parts[i])) {
            this->pending_activities.push(intro);
        } else {
            delete intro;
        }
        SCConvPlayer *conv = new PSConvPlayer();
        conv->init();
        conv->SetID(conversations[i]);
        this->pending_activities.push(conv);
    }
}

// MainMenu_DispatchChoice_6140D.
void PSMainMenu::choose(Choice choice) {
    switch (choice) {
    case CHOICE_START_NEW_GAME:
        this->OnStartNewGame();
        break;
    case CHOICE_CONTINUE:
        this->OnContinue();
        break;
    case CHOICE_LOAD_GAME:
        this->OnLoadGame();
        break;
    case CHOICE_INSTANT_ACTION:
        this->OnInstantAction();
        break;
    case CHOICE_VIEW_OBJECTS:
        this->OnViewObject();
        break;
    case CHOICE_CREDITS:
        this->OnCredits();
        break;
    default:
        break;
    }
}

// Choix 0 : NewGame_ResetFlags_C84D5 (drapeaux de partie remis à zéro), puis NewGame_EnterPilotName_CCC2F (plaque
// d'identité), puis le déroulement de la campagne.
void PSMainMenu::OnStartNewGame() {
    Mixer.stopMusic();
    GameState.Reset();
    PSState::getInstance().Reset();
    PSGameFlow *gameflow = new PSGameFlow();
    gameflow->init();
    PSRegister *registerActivity = new PSRegister();
    registerActivity->init();
    Game->addActivity(gameflow);
    Game->addActivity(registerActivity);
}

// Choix 1 : le jeu copie le chemin du fichier de reprise dans [partie+1168] et charge la partie (état 5, puis 3).
void PSMainMenu::OnContinue(void) {
    this->openSavedGame(PSState::RESUME_FILE);
}

// Choix 2 : sélecteur de fichier SaveLoad_ChooseFile_DEEAD, puis chargement (état 3).
void PSMainMenu::OnLoadGame() {
    this->drawPanel();
    PSFileRequester *requester = PSFileRequester::create();
    requester->init();
    requester->open(false, std::bind(&PSMainMenu::openSavedGame, this, std::placeholders::_1));
    Game->addActivity(requester);
}

void PSMainMenu::openSavedGame(std::string filename) {
    printf("PS MENU: chargement de %s\n", filename.c_str());
    if (!PSState::getInstance().load(filename)) {
        return;
    }
    Mixer.stopMusic();
    PSGameFlow *gameflow = dynamic_cast<PSGameFlow *>(SCGameFlow::create());
    gameflow->openSavedGame();
    Game->addActivity(gameflow);
}

// Choix 3 : InstantAction_Setup_E10EB.
void PSMainMenu::OnInstantAction(void) {
    PSInstantAction *instantAction = new PSInstantAction();
    instantAction->init();
    Game->addActivity(instantAction);
}

// Choix 4 : ObjectViewer_Run_CFD84, morceau 7.
void PSMainMenu::OnViewObject() {
    SCObjectViewer *viewer = new SCObjectViewer();
    viewer->music_bank = 1;
    viewer->music_track = 7;
    viewer->init();
    Game->addActivity(viewer);
}

// Choix 5 : morceau 5 demandé par le menu, puis Credits_Run_C4440 (MIDGAMES\CREDITS.IFF), sans écran de score.
// Le fond gris (Screen_GrayBackdrop_60DA5) n'est pas porté.
void PSMainMenu::OnCredits(void) {
    Mixer.switchBank(1);
    Mixer.playMusic(5);
    SCCredit *credits = new SCCredit();
    credits->play_music = false;
    credits->show_score = false;
    credits->init();
    Game->addActivity(credits);
}

void PSMainMenu::checkHotkeys(void) {
    for (MenuEntry &entry : this->entries) {
        if (entry.shown && psMenuKeyPressed(entry.key)) {
            this->choose(entry.choice);
            return;
        }
    }
}

// Titre « Pacific Strike » en (55, 10), ligne (10, 20)-(189, 20) couleur 15, puis un texte par bouton affiché.
void PSMainMenu::drawPanel(void) {
    VGA.activate();
    FrameBuffer *frameBuffer = VGA.getFrameBuffer();
    frameBuffer->clear();
    VGA.setPalette(&this->palette);
    frameBuffer->drawShape(&this->background);
    frameBuffer->drawShape(&this->panel);
    frameBuffer->line(MENU_X + 10, MENU_Y + 20, MENU_X + 189, MENU_Y + 20, 15);
    if (this->font != nullptr) {
        std::string title = "Pacific Strike";
        Point2D titlePosition = {
            MENU_X + 55,
            MENU_Y + 10
        };
        frameBuffer->printText(this->font, &titlePosition, (char *)title.c_str(), 0, 0, (uint32_t)title.size(), 1, 0);
        for (MenuEntry &entry : this->entries) {
            if (!entry.shown) {
                continue;
            }
            Point2D position = {
                MENU_X + entry.text.x,
                MENU_Y + entry.text.y
            };
            frameBuffer->printText(this->font, &position, (char *)entry.label.c_str(), 0, 0,
                                   (uint32_t)entry.label.size(), 1, 0);
        }
    }
}

void PSMainMenu::drawMenu(void) {
    this->drawPanel();
    Mouse.draw();
    VGA.vSync();
}

void PSMainMenu::runFrame(void) {
    if (!this->pending_activities.empty()) {
        IActivity *next = this->pending_activities.front();
        this->pending_activities.pop();
        Game->addActivity(next);
        return;
    }
    // byte_7D13E et byte_7A178 à 0 : introduction avant le menu, une seule fois.
    if (!this->skip_intro && !this->intro_played) {
        this->intro_played = true;
        this->playIntro();
        return;
    }
    // 2 000 tops sans choix : le menu rend 6 et remet les deux octets à 0 ; le dispatcher le rappelle et
    // l'introduction repasse.
    if (this->now() - this->idle_start >= MENU_IDLE_TICKS) {
        this->skip_intro = false;
        this->intro_played = false;
        this->idle_start = this->now();
        return;
    }
    this->checkButtons();
    if (this->focused) {
        this->checkHotkeys();
    }
    this->drawMenu();
}
```


### 5.3 `PSRegister`

Dérive de `SCRegister` (plaque de Strike Commander) ; il en garde l'état de la partie (`player_name`,
`player_firstname`, `player_callsign`) et remplace l'écran et la saisie. Les lettres arrivent par la saisie de texte
de `InputActionSystem`, Retour arrière, Tab et Entrée par ses touches spéciales.

```cpp
//
//  PSRegister.h
//  libRealSpace
//
//  Saisie du nom du pilote de Pacific Strike sur la plaque d'identité : NewGame_EnterPilotName_CCC2F de PACIFIC.EXE
//  (strike_commander_re/analysis/pacific/PACIFIC_MENU.md § 6). Trois champs remplis l'un après l'autre (nom,
//  prénom, indicatif), puis le grade LIEUTENANT_JG écrit dans le quatrième.
//

#pragma once
#include "../strike_commander/precomp.h"

class PSRegister : public SCRegister {
public:
    PSRegister();
    ~PSRegister();
    void init() override;
    void runFrame() override;

private:
    // Champs de la plaque, dans l'ordre de saisie.
    enum Field {
        FIELD_LAST_NAME = 0,
        FIELD_FIRST_NAME = 1,
        FIELD_CALLSIGN = 2,
        FIELD_RANK = 3,
        FIELD_COUNT = 4
    };

    RLEShape tag;
    RSFont *tag_font{ nullptr };
    // Texte de chaque champ : les champs validés et le champ en cours de saisie.
    std::string fields[FIELD_COUNT];
    int current{ FIELD_LAST_NAME };
    bool finished{ false };

    void onTextInput(const char *text);
    void onSpecialKey(SDL_Keycode key);
    void addLetter(char letter);
    void removeLetter(void);
    void nextField(bool enter);
    void finish(void);
    int textWidth(const std::string &text);
};
```


```cpp
//
//  PSRegister.cpp
//  libRealSpace
//
//  NewGame_EnterPilotName_CCC2F de PACIFIC.EXE (strike_commander_re/analysis/pacific/PACIFIC_MENU.md § 6).
//

#include "PSRegister.h"

// Coin haut gauche de chaque champ de la plaque (Widget_ComputeAndStoreBounds_D0EE2 : x = 67, y = 55, 64, 74, 84).
static const int FIELD_X = 67;
static const int FIELD_Y[4] = {
    55,
    64,
    74,
    84
};
// Un champ garde au plus 19 lettres et 50 pixels de large.
static const size_t FIELD_MAX_LETTERS = 19;
static const int FIELD_MAX_WIDTH = 50;

PSRegister::PSRegister() {
}

PSRegister::~PSRegister() {
    InputActionSystem::getInstance().setTextInputCallback(nullptr);
    InputActionSystem::getInstance().setSpecialKeyCallback(nullptr);
    Keyboard *keyboard = Game->getKeyboard();
    if (keyboard != nullptr) {
        keyboard->stopTextInput();
    }
}

// Plaque OPTSHPS.PAK entrée 47, palette OPTPALS.PAK entrée 7, police FONTS\TAGFONT.SHP.
void PSRegister::init() {
    TreEntry *shapesEntry = Assets.GetEntryByName(Assets.optshps_filename);
    PakArchive shapes;
    shapes.InitFromRAM("OPTSHPS.PAK", shapesEntry->data, shapesEntry->size);
    this->tag.InitFromPakEntry(shapes.GetEntry(47));

    this->palette = *VGA.getPalette();
    TreEntry *palettesEntry = Assets.GetEntryByName(Assets.optpals_filename);
    PakArchive palettes;
    palettes.InitFromRAM("OPTPALS.PAK", palettesEntry->data, palettesEntry->size);
    ByteStream paletteReader;
    paletteReader.Set(palettes.GetEntry(7)->data, palettes.GetEntry(7)->size);
    this->palette.ReadPatch(&paletteReader);

    this->tag_font = FontManager.GetFont("..\\..\\DATA\\FONTS\\TAGFONT.SHP");
    for (int i = 0; i < FIELD_COUNT; i++) {
        this->fields[i].clear();
    }
    this->current = FIELD_LAST_NAME;
    this->finished = false;

    InputActionSystem::getInstance().setTextInputCallback(
        std::bind(&PSRegister::onTextInput, this, std::placeholders::_1));
    InputActionSystem::getInstance().setSpecialKeyCallback(
        std::bind(&PSRegister::onSpecialKey, this, std::placeholders::_1));
    Keyboard *keyboard = Game->getKeyboard();
    if (keyboard != nullptr) {
        keyboard->startTextInput(nullptr);
    }
}

int PSRegister::textWidth(const std::string &text) {
    if (this->tag_font == nullptr) {
        return 0;
    }
    return VGA.getFrameBuffer()->getJustifiedTextWidth(this->tag_font, text, 1);
}

void PSRegister::onTextInput(const char *text) {
    if (this->finished || text == nullptr) {
        return;
    }
    for (const char *c = text; *c != '\0'; c++) {
        this->addLetter(*c);
    }
}

// Retour arrière (code 14), Tab (15) et Entrée (28). Dans le jeu, Tab et Entrée agissent au relâchement de la touche ;
// ici à l'appui.
void PSRegister::onSpecialKey(SDL_Keycode key) {
    if (this->finished) {
        return;
    }
    if (key == SDLK_BACKSPACE) {
        this->removeLetter();
    } else if (key == SDLK_TAB) {
        this->nextField(false);
    } else if (key == SDLK_RETURN) {
        this->nextField(true);
    }
}

// Lettre mise en majuscule ; seules A à Z sont prises, tant que le champ a moins de 19 lettres et que le texte
// allongé tient dans 50 pixels.
void PSRegister::addLetter(char letter) {
    char upper = (char)toupper((unsigned char)letter);
    if (upper < 'A' || upper > 'Z') {
        return;
    }
    std::string &text = this->fields[this->current];
    if (text.size() >= FIELD_MAX_LETTERS) {
        return;
    }
    std::string longer = text + upper;
    if (this->textWidth(longer) > FIELD_MAX_WIDTH) {
        return;
    }
    text = longer;
}

// Champ non vide : la dernière lettre est retirée. Champ vide : retour au champ précédent, dont le texte redevient
// modifiable.
void PSRegister::removeLetter(void) {
    std::string &text = this->fields[this->current];
    if (!text.empty()) {
        text.pop_back();
        return;
    }
    if (this->current > FIELD_LAST_NAME) {
        this->current--;
    }
}

// Champ non vide : passage au champ suivant. Sur l'indicatif, Tab ne fait rien de plus (le jeu remet le rang du champ
// à 2) ; Entrée termine la saisie.
void PSRegister::nextField(bool enter) {
    if (this->fields[this->current].empty()) {
        return;
    }
    if (this->current < FIELD_CALLSIGN) {
        this->current++;
        return;
    }
    if (enter) {
        this->finish();
    }
}

// Fin de saisie : grade LIEUTENANT_JG dans le quatrième champ, noms rangés dans l'état de la partie (le jeu les copie
// en dseg 3988, 4008 et 4028).
void PSRegister::finish(void) {
    this->finished = true;
    this->fields[FIELD_RANK] = "LIEUTENANT_JG";
    GameState.player_name = this->fields[FIELD_LAST_NAME];
    GameState.player_firstname = this->fields[FIELD_FIRST_NAME];
    GameState.player_callsign = this->fields[FIELD_CALLSIGN];
    Keyboard *keyboard = Game->getKeyboard();
    if (keyboard != nullptr) {
        keyboard->stopTextInput();
    }
    InputActionSystem::getInstance().setTextInputCallback(nullptr);
    InputActionSystem::getInstance().setSpecialKeyCallback(nullptr);
    this->stop();
}

// Champs validés, puis le champ en cours suivi du curseur « _ » (format %X%Y%S_).
void PSRegister::runFrame() {
    VGA.activate();
    FrameBuffer *frameBuffer = VGA.getFrameBuffer();
    frameBuffer->clear();
    VGA.setPalette(&this->palette);
    frameBuffer->drawShape(&this->tag);
    if (this->tag_font != nullptr) {
        for (int i = 0; i < FIELD_COUNT; i++) {
            std::string text = this->fields[i];
            if (i > this->current && !this->finished) {
                continue;
            }
            if (i == this->current && !this->finished) {
                text += "_";
            }
            if (text.empty()) {
                continue;
            }
            Point2D position = {
                FIELD_X,
                FIELD_Y[i]
            };
            frameBuffer->printText(this->tag_font, &position, (char *)text.c_str(), 0, 0, (uint32_t)text.size(), 1, 0);
        }
    }
    Mouse.draw();
    VGA.vSync();
}
```


### 5.4 `PSInstantAction`

Une activité pour les trois écrans d'Instant Action. Les boutons sont tenus par la classe (et non par
`IActivity::buttons`) pour leurs touches et pour les images attachées aux boutons du choix des cibles.

```cpp
//
//  PSInstantAction.h
//  libRealSpace
//
//  Instant Action de Pacific Strike (strike_commander_re/analysis/pacific/PACIFIC_MENU.md § 7) :
//  - InstantAction_Setup_E10EB : trois panneaux Land Attack, Ship Attack et Gauntlet ;
//  - InstantAction_ChooseTargets_DFF70 : cibles japonaises ou américaines (Land Attack et Ship Attack) ;
//  - InstantAction_ChoosePlane_E079D : choix de l'avion (Gauntlet).
//  La mission choisie est volée telle qu'elle est dans MISSIONS\ : l'écran de préparation de mission (MEDIT) et la
//  réécriture de la mission avec l'avion choisi ne sont pas encore portés.
//

#pragma once
#include "../strike_commander/precomp.h"

class PSInstantAction : public IActivity {
public:
    PSInstantAction();
    ~PSInstantAction();
    void init(void) override;
    void runFrame(void) override;

private:
    enum Screen {
        SCREEN_PANELS = 0,
        SCREEN_TARGETS = 1,
        SCREEN_PLANE = 2
    };
    // Valeurs rendues par les boutons, celles du jeu.
    enum Value {
        PANEL_GAUNTLET = 0,
        PANEL_EXIT = 3,
        PANEL_LAND_ATTACK = 4,
        PANEL_SHIP_ATTACK = 5,
        TARGETS_USA = 1,
        TARGETS_JAPAN = 2,
        TARGETS_EXIT = 3,
        PLANE_EXIT = 8,
        PLANE_NEXT = 9,
        PLANE_PREVIOUS = 10,
        PLANE_PLAY = 99
    };
    // Bouton : zone, valeur, touche et, pour les cibles, image montrée pendant l'appui.
    struct MenuButton {
        Point2D position;
        Point2D dimension;
        int value{ 0 };
        SDL_Scancode key{ SDL_SCANCODE_UNKNOWN };
        RLEShape *pressed{ nullptr };
    };

    Screen screen{ SCREEN_PANELS };
    int panel_choice{ PANEL_LAND_ATTACK };
    int plane{ 0 };
    std::vector<std::string> plane_names;
    std::vector<MenuButton> screen_buttons;
    int pressed_button{ -1 };

    VGAPalette panels_palette;
    VGAPalette menu_palette;
    RLEShape panels;
    RLEShape targets_box;
    RLEShape targets_usa;
    RLEShape targets_japan;
    RLEShape menu_background;
    RLEShape menu_panel;
    RLEShape arrow_up;
    RLEShape arrow_down;
    RSFont *font{ nullptr };

    void loadPalette(VGAPalette &target, int entry);
    void loadPlaneNames(void);
    void showScreen(Screen next);
    void addButton(int x, int y, int width, int height, int value, SDL_Scancode key, RLEShape *pressed);
    int checkScreenButtons(void);
    void onValue(int value);
    void onPanelValue(int value);
    void onTargetsValue(int value);
    void onPlaneValue(int value);
    void fly(const char *missionFile);
    void printText(int x, int y, const std::string &text);
    void drawPanels(FrameBuffer *frameBuffer);
    void drawTargets(FrameBuffer *frameBuffer);
    void drawPlane(FrameBuffer *frameBuffer);
};
```


```cpp
//
//  PSInstantAction.cpp
//  libRealSpace
//
//  Instant Action de Pacific Strike (strike_commander_re/analysis/pacific/PACIFIC_MENU.md § 7).
//

#include "PSInstantAction.h"
#include "PSMenuKeys.h"
#include "PSStrike.h"

// Fenêtre du choix des cibles (88, 35) et du choix de l'avion (60, 30) : boutons et textes placés par rapport à son
// coin.
static const int TARGETS_X = 88;
static const int TARGETS_Y = 35;
static const int PLANE_X = 60;
static const int PLANE_Y = 30;
// Rang le plus haut du choix de l'avion : 10 avions américains (chunk PLAN de STRING.IFF) puis 14 japonais (JPLN, sans
// le dernier, A6M-5 Kamikaze).
static const int PLANE_LAST = 23;
static const int PLANE_FIRST_JAPANESE = 10;

// Image k d'une entrée de PAK qui est une forme à plusieurs images.
static void loadImage(RLEShape &shape, PakArchive &pak, int entry, int image, int x, int y) {
    PakEntry *pakEntry = pak.GetEntry(entry);
    PakArchive images;
    images.InitFromRAM("images", pakEntry->data, pakEntry->size);
    shape.init(images.GetEntry(image)->data, images.GetEntry(image)->size);
    Point2D position = {
        x,
        y
    };
    shape.SetPosition(&position);
}

PSInstantAction::PSInstantAction() {
}

PSInstantAction::~PSInstantAction() {
}

void PSInstantAction::loadPalette(VGAPalette &target, int entry) {
    target = *VGA.getPalette();
    TreEntry *palettesEntry = Assets.GetEntryByName(Assets.optpals_filename);
    PakArchive palettes;
    palettes.InitFromRAM("OPTPALS.PAK", palettesEntry->data, palettesEntry->size);
    ByteStream paletteReader;
    paletteReader.Set(palettes.GetEntry(entry)->data, palettes.GetEntry(entry)->size);
    target.ReadPatch(&paletteReader);
}

// Noms des avions : chunks PLAN puis JPLN du FORM STRN de GAMEFLOW\STRING.IFF, 20 octets par nom, rangés l'un à la
// suite de l'autre (Strings_Get_CA536).
void PSInstantAction::loadPlaneNames(void) {
    this->plane_names.clear();
    TreEntry *stringsEntry = Assets.GetEntryByName(Assets.gameflow_root_path + "STRING.IFF");
    if (stringsEntry == nullptr || stringsEntry->size < 12) {
        return;
    }
    const char *chunks[2] = {
        "PLAN",
        "JPLN"
    };
    for (int c = 0; c < 2; c++) {
        size_t offset = 12;
        while (offset + 8 <= stringsEntry->size) {
            uint8_t *chunk = stringsEntry->data + offset;
            uint32_t size = ((uint32_t)chunk[4] << 24) | ((uint32_t)chunk[5] << 16) | ((uint32_t)chunk[6] << 8) |
                            (uint32_t)chunk[7];
            if (memcmp(chunk, chunks[c], 4) == 0) {
                for (uint32_t name = 0; name + 20 <= size; name += 20) {
                    char text[21];
                    memcpy(text, chunk + 8 + name, 20);
                    text[20] = '\0';
                    this->plane_names.push_back(std::string(text));
                }
                break;
            }
            offset += 8 + size + (size & 1);
        }
    }
}

void PSInstantAction::init(void) {
    TreEntry *shapesEntry = Assets.GetEntryByName(Assets.optshps_filename);
    PakArchive shapes;
    shapes.InitFromRAM("OPTSHPS.PAK", shapesEntry->data, shapesEntry->size);
    loadImage(this->panels, shapes, 137, 0, 0, 0);
    loadImage(this->targets_box, shapes, 139, 0, TARGETS_X, TARGETS_Y);
    loadImage(this->targets_usa, shapes, 139, 1, 163, 69);
    loadImage(this->targets_japan, shapes, 139, 2, 113, 69);
    loadImage(this->menu_background, shapes, 85, 0, 0, 0);
    loadImage(this->menu_panel, shapes, 86, 0, PLANE_X, PLANE_Y);

    TreEntry *saveLoadEntry = Assets.GetEntryByName(Assets.gameflow_root_path + "SAVELOAD.PAK");
    if (saveLoadEntry != nullptr) {
        PakArchive saveLoad;
        saveLoad.InitFromRAM("SAVELOAD.PAK", saveLoadEntry->data, saveLoadEntry->size);
        loadImage(this->arrow_up, saveLoad, 1, 0, PLANE_X + 90, PLANE_Y + 42);
        loadImage(this->arrow_down, saveLoad, 0, 0, PLANE_X + 90, PLANE_Y + 88);
    }

    this->loadPalette(this->panels_palette, 19);
    this->loadPalette(this->menu_palette, 17);
    this->font = FontManager.GetFont("..\\..\\DATA\\FONTS\\MMSML.SHP");
    this->loadPlaneNames();
    this->showScreen(SCREEN_PANELS);
}

void PSInstantAction::addButton(int x, int y, int width, int height, int value, SDL_Scancode key,
                                RLEShape *pressed) {
    MenuButton button;
    button.position = {
        x,
        y
    };
    button.dimension = {
        width,
        height
    };
    button.value = value;
    button.key = key;
    button.pressed = pressed;
    this->screen_buttons.push_back(button);
    if (key != SDL_SCANCODE_UNKNOWN && key != SDL_SCANCODE_ESCAPE && key != SDL_SCANCODE_RETURN) {
        psMenuKeyAction(key);
    }
}

// Boutons de chaque écran : position, taille, valeur et touche lues dans InstantAction_Setup_E10EB,
// InstantAction_ChooseTargets_DFF70 et InstantAction_ChoosePlane_E079D.
void PSInstantAction::showScreen(Screen next) {
    this->screen = next;
    this->screen_buttons.clear();
    this->pressed_button = -1;
    if (next == SCREEN_PANELS) {
        this->addButton(10, 7, 93, 181, PANEL_LAND_ATTACK, SDL_SCANCODE_L, nullptr);
        this->addButton(114, 7, 90, 181, PANEL_SHIP_ATTACK, SDL_SCANCODE_S, nullptr);
        this->addButton(215, 7, 92, 181, PANEL_GAUNTLET, SDL_SCANCODE_G, nullptr);
        this->addButton(0, 195, 319, 199, PANEL_EXIT, SDL_SCANCODE_ESCAPE, nullptr);
    } else if (next == SCREEN_TARGETS) {
        this->addButton(TARGETS_X + 71, TARGETS_Y + 34, 50, 25, TARGETS_USA, SDL_SCANCODE_U, &this->targets_usa);
        this->addButton(TARGETS_X + 32, TARGETS_Y + 34, 50, 25, TARGETS_JAPAN, SDL_SCANCODE_J, &this->targets_japan);
        this->addButton(TARGETS_X + 42, TARGETS_Y + 76, 100, 20, TARGETS_EXIT, SDL_SCANCODE_ESCAPE, nullptr);
    } else {
        this->plane = 0;
        this->addButton(PLANE_X + 90, PLANE_Y + 42, 15, 10, PLANE_PREVIOUS, SDL_SCANCODE_UNKNOWN, nullptr);
        this->addButton(PLANE_X + 90, PLANE_Y + 88, 15, 10, PLANE_NEXT, SDL_SCANCODE_UNKNOWN, nullptr);
        this->addButton(PLANE_X + 46, PLANE_Y + 59, 10, 10, PLANE_PLAY, SDL_SCANCODE_RETURN, nullptr);
        this->addButton(PLANE_X + 150, PLANE_Y + 113, 100, 20, PLANE_EXIT, SDL_SCANCODE_ESCAPE, nullptr);
        this->addButton(PLANE_X + 16, PLANE_Y + 118, 80, 20, PLANE_PLAY, SDL_SCANCODE_P, nullptr);
    }
}

// Clic (au relâchement du bouton de la souris) ou touche : valeur du bouton, -1 sinon. Les flèches du choix de
// l'avion sont désactivées au premier et au dernier avion.
int PSInstantAction::checkScreenButtons(void) {
    Keyboard *keyboard = Game->getKeyboard();
    for (size_t i = 0; i < this->screen_buttons.size(); i++) {
        MenuButton &button = this->screen_buttons[i];
        if (this->screen == SCREEN_PLANE) {
            if (button.value == PLANE_PREVIOUS && this->plane == 0) {
                continue;
            }
            if (button.value == PLANE_NEXT && this->plane == PLANE_LAST) {
                continue;
            }
        }
        if (button.key == SDL_SCANCODE_ESCAPE) {
            if (keyboard != nullptr && keyboard->isActionJustPressed(InputAction::KEY_ESCAPE)) {
                return button.value;
            }
        } else if (button.key == SDL_SCANCODE_RETURN) {
            if (keyboard != nullptr && keyboard->isActionJustPressed(InputAction::KEY_RETURN)) {
                return button.value;
            }
        } else if (button.key != SDL_SCANCODE_UNKNOWN && psMenuKeyPressed(button.key)) {
            return button.value;
        }
    }
    this->pressed_button = -1;
    for (size_t i = 0; i < this->screen_buttons.size(); i++) {
        MenuButton &button = this->screen_buttons[i];
        if (this->screen == SCREEN_PLANE) {
            if (button.value == PLANE_PREVIOUS && this->plane == 0) {
                continue;
            }
            if (button.value == PLANE_NEXT && this->plane == PLANE_LAST) {
                continue;
            }
        }
        Point2D mouse = Mouse.getPosition();
        if (mouse.x < button.position.x || mouse.x > button.position.x + button.dimension.x ||
            mouse.y < button.position.y || mouse.y > button.position.y + button.dimension.y) {
            continue;
        }
        Mouse.setMode(SCMouse::VISOR);
        if (Mouse.buttons[MouseButton::LEFT].event == MouseButton::PRESSED) {
            this->pressed_button = (int)i;
        }
        if (Mouse.buttons[MouseButton::LEFT].event == MouseButton::RELEASED) {
            Mouse.buttons[MouseButton::LEFT].event = MouseButton::NONE;
            return button.value;
        }
        return -1;
    }
    Mouse.setMode(SCMouse::CURSOR);
    return -1;
}

void PSInstantAction::onValue(int value) {
    if (this->screen == SCREEN_PANELS) {
        this->onPanelValue(value);
    } else if (this->screen == SCREEN_TARGETS) {
        this->onTargetsValue(value);
    } else {
        this->onPlaneValue(value);
    }
}

// InstantAction_Setup_E10EB : Gauntlet ouvre le choix de l'avion, Land Attack et Ship Attack le choix des cibles,
// Échap rend faux au menu.
void PSInstantAction::onPanelValue(int value) {
    if (value == PANEL_GAUNTLET) {
        this->showScreen(SCREEN_PLANE);
    } else if (value == PANEL_LAND_ATTACK || value == PANEL_SHIP_ATTACK) {
        this->panel_choice = value;
        this->showScreen(SCREEN_TARGETS);
    } else if (value == PANEL_EXIT) {
        this->stop();
    }
}

// Cibles américaines : mission « j » (INST-M2J pour Land Attack, INST-M1J pour Ship Attack) ; cibles japonaises :
// INST-M2 ou INST-M1. Dans le jeu, la mission passe ensuite par l'écran de préparation MEDIT (sub_DB462), pas encore
// porté. Échap ferme l'écran d'Instant Action.
void PSInstantAction::onTargetsValue(int value) {
    if (value == TARGETS_EXIT) {
        this->stop();
        return;
    }
    bool landAttack = (this->panel_choice == PANEL_LAND_ATTACK);
    if (value == TARGETS_USA) {
        this->fly(landAttack ? "INST-M2J.IFF" : "INST-M1J.IFF");
    } else if (value == TARGETS_JAPAN) {
        this->fly(landAttack ? "INST-M2.IFF" : "INST-M1.IFF");
    }
}

// Flèches : avion précédent ou suivant, de 0 à 23. Play : avion américain (rangs 0 à 9) dans INST-MG, japonais dans
// INST-MGJ (InstantAction_LaunchGauntlet_DFE10). Dans le jeu, la mission est réécrite avec l'avion choisi ; cette
// réécriture n'est pas encore portée.
void PSInstantAction::onPlaneValue(int value) {
    if (value == PLANE_PREVIOUS) {
        this->plane--;
        if (this->plane < 0) {
            this->plane = 0;
        }
    } else if (value == PLANE_NEXT) {
        this->plane++;
        if (this->plane > PLANE_LAST) {
            this->plane = PLANE_LAST;
        }
    } else if (value == PLANE_EXIT) {
        this->stop();
    } else if (value == PLANE_PLAY) {
        printf("PS INSTANT ACTION: avion %d (%s), pas encore applique a la mission\n", this->plane,
               this->plane < (int)this->plane_names.size() ? this->plane_names[this->plane].c_str() : "?");
        this->fly(this->plane < PLANE_FIRST_JAPANESE ? "INST-MG.IFF" : "INST-MGJ.IFF");
    }
}

// Vol de la mission ; au retour, le menu principal reprend la main.
void PSInstantAction::fly(const char *missionFile) {
    printf("PS INSTANT ACTION: mission %s\n", missionFile);
    PSStrike *strike = new PSStrike();
    strike->init();
    strike->setMission(missionFile);
    this->stop();
    Game->addActivity(strike);
}

void PSInstantAction::printText(int x, int y, const std::string &text) {
    if (this->font == nullptr || text.empty()) {
        return;
    }
    Point2D position = {
        x,
        y
    };
    VGA.getFrameBuffer()->printText(this->font, &position, (char *)text.c_str(), 0, 0, (uint32_t)text.size(), 1, 0);
}

void PSInstantAction::drawPanels(FrameBuffer *frameBuffer) {
    VGA.setPalette(&this->panels_palette);
    frameBuffer->drawShape(&this->panels);
}

// Fenêtre OPTSHPS.PAK entrée 139, image 0, en (88, 35) ; images 1 et 2 montrées pendant l'appui sur un bouton.
void PSInstantAction::drawTargets(FrameBuffer *frameBuffer) {
    this->drawPanels(frameBuffer);
    frameBuffer->drawShape(&this->targets_box);
    if (this->pressed_button >= 0 && this->pressed_button < (int)this->screen_buttons.size()) {
        RLEShape *pressed = this->screen_buttons[this->pressed_button].pressed;
        if (pressed != nullptr) {
            frameBuffer->drawShape(pressed);
        }
    }
}

// Panneau du menu principal (OPTSHPS.PAK 86, palette 17) : « Choose Plane », ligne, nom de l'avion, flèches de
// SAVELOAD.PAK, « Play » et « Exit ».
void PSInstantAction::drawPlane(FrameBuffer *frameBuffer) {
    VGA.setPalette(&this->menu_palette);
    frameBuffer->drawShape(&this->menu_background);
    frameBuffer->drawShape(&this->menu_panel);
    frameBuffer->line(PLANE_X + 10, PLANE_Y + 20, PLANE_X + 189, PLANE_Y + 20, 15);
    this->printText(PLANE_X + 55, PLANE_Y + 10, "Choose Plane");
    if (this->plane < (int)this->plane_names.size()) {
        this->printText(PLANE_X + 51, PLANE_Y + 64, this->plane_names[this->plane]);
    }
    this->printText(PLANE_X + 16, PLANE_Y + 118, "Play");
    this->printText(PLANE_X + 155, PLANE_Y + 118, "Exit");
    if (this->plane > 0) {
        frameBuffer->drawShape(&this->arrow_up);
    }
    if (this->plane < PLANE_LAST) {
        frameBuffer->drawShape(&this->arrow_down);
    }
}

void PSInstantAction::runFrame(void) {
    int value = this->checkScreenButtons();
    if (value >= 0) {
        this->onValue(value);
        if (!this->isRunning()) {
            return;
        }
    }
    VGA.activate();
    FrameBuffer *frameBuffer = VGA.getFrameBuffer();
    frameBuffer->clear();
    if (this->screen == SCREEN_PANELS) {
        this->drawPanels(frameBuffer);
    } else if (this->screen == SCREEN_TARGETS) {
        this->drawTargets(frameBuffer);
    } else {
        this->drawPlane(frameBuffer);
    }
    Mouse.draw();
    VGA.vSync();
}
```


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
