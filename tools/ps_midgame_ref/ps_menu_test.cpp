// Essai des menus de Pacific Strike dans libRealSpace (PSMainMenu, PSRegister, PSInstantAction, SCCredit et
// SCObjectViewer réglés pour Pacific Strike), sur PACIFIC.DAT, dans une fenêtre SDL ouverte sous Xvfb. Les touches
// sont envoyées par xdotool ; chaque écran est enregistré en image PPM (320 × 200, palette de l'écran).
// Usage : xvfb-run -s "-screen 0 1024x768x24" ps_menu_test <dossier contenant PACIFIC.DAT et PS_*.IFF> <dossier des images>
#include "../../strike_commander/precomp.h"
#include "../../pacific_strike/PSAnimationPlayer.h"
#include "../../pacific_strike/PSConvAssetManager.h"
#include "../../pacific_strike/PSConvplayer.h"
#include "../../pacific_strike/PSGameFlow.h"
#include "../../pacific_strike/PSInstantAction.h"
#include "../../pacific_strike/PSMainMenu.h"
#include "../../pacific_strike/PSRegister.h"
#include "../../pacific_strike/PSSound.h"
#include "../../pacific_strike/PSStrike.h"
#include "../../pacific_strike/PSState.h"
#include "../../engine/desktoptimer.h"
#include "../../engine/gametimer.h"
#include <unistd.h>

// Moteur d'essai : une image de GameEngine::run à la fois, et accès à la pile des activités.
class TestEngine : public GameEngine {
public:
    size_t depth(void) {
        return this->activities.size();
    }
    void step(void) {
        GameTimer::getInstance().update();
        this->pumpEvents();
        if (this->activities.empty()) {
            return;
        }
        IActivity *current = this->activities.top();
        if (current->isRunning()) {
            current->focus();
            current->runFrame();
        } else {
            this->activities.pop();
            delete current;
        }
        this->Screen->refresh();
        this->Mouse.flushEvents();
    }
};

static std::string outputFolder;
static int errors = 0;

static void savePpm(const std::string &name) {
    RSVGA &vga = RSVGA::getInstance();
    FrameBuffer *frameBuffer = vga.getFrameBuffer();
    VGAPalette *palette = vga.getPalette();
    std::string path = outputFolder + "/" + name + ".ppm";
    FILE *file = fopen(path.c_str(), "wb");
    if (file == nullptr) {
        return;
    }
    fprintf(file, "P6\n320 200\n255\n");
    for (int i = 0; i < 320 * 200; i++) {
        Texel color = palette->colors[frameBuffer->framebuffer[i]];
        fputc(color.r, file);
        fputc(color.g, file);
        fputc(color.b, file);
    }
    fclose(file);
    printf("image %s\n", path.c_str());
}

static void steps(TestEngine *engine, int count) {
    for (int i = 0; i < count; i++) {
        engine->step();
        SDL_Delay(20);
    }
}

// Touche appuyée pendant trois images puis relâchée.
static void key(TestEngine *engine, const char *name) {
    std::string down = std::string("xdotool keydown ") + name;
    std::string up = std::string("xdotool keyup ") + name;
    system(down.c_str());
    steps(engine, 3);
    system(up.c_str());
    steps(engine, 3);
}

static void typeText(TestEngine *engine, const char *text) {
    std::string command = std::string("xdotool type --delay 30 ") + text;
    system(command.c_str());
    steps(engine, 5);
}

static void expect(bool condition, const char *what) {
    printf("%s : %s\n", condition ? "ok" : "ERREUR", what);
    if (!condition) {
        errors++;
    }
}

int main(int argc, char **argv) {
    if (argc < 3) {
        printf("usage : ps_menu_test <dossier de PACIFIC.DAT> <dossier des images>\n");
        return 1;
    }
    outputFolder = argv[2];
    if (chdir(argv[1]) != 0) {
        printf("dossier introuvable : %s\n", argv[1]);
        return 1;
    }
    GameTimer::getInstance().setTimer(std::make_unique<DesktopTimer>());
    SCRenderer::setInstance(std::make_unique<SCRenderer>());
    RSScreen::setInstance(std::make_unique<RSScreen>());
    GameEngine::setInstance(std::make_unique<TestEngine>());
    RSScreen &screen = RSScreen::instance();
    screen.init(640, 400, false);
    AssetManager &assets = AssetManager::getInstance();
    assets.SetBase("./");
    std::vector<std::string> tre = {
        "PACIFIC.DAT"
    };
    assets.init(tre);
    assets.intel_root_path = "..\\..\\DATA\\INTEL\\";
    assets.mission_root_path = "..\\..\\DATA\\MISSIONS\\";
    assets.object_root_path = "..\\..\\DATA\\OBJECTS\\";
    assets.sound_root_path = "..\\..\\DATA\\SOUND\\";
    assets.texture_root_path = "..\\..\\DATA\\TXM\\";
    assets.gameflow_root_path = "..\\..\\DATA\\GAMEFLOW\\";
    assets.gameflow_filename = assets.gameflow_root_path + "GAMEFLOW.IFF";
    assets.optshps_filename = assets.gameflow_root_path + "OPTSHPS.PAK";
    assets.optpals_filename = assets.gameflow_root_path + "OPTPALS.PAK";
    assets.optfont_filename = assets.gameflow_root_path + "OPTFONT.IFF";
    assets.conv_pak_filename = assets.gameflow_root_path + "CONVSHPS.PAK";
    assets.option_filename = assets.gameflow_root_path + "OPTIONS.IFF";
    assets.conv_data_filename = assets.gameflow_root_path + "CONVDATA.IFF";
    assets.conv_pal_filename = assets.gameflow_root_path + "CONVPALS.PAK";
    assets.convpak_filename = assets.gameflow_root_path + "CONV.PAK";
    assets.navmap_filename = "..\\..\\DATA\\COCKPITS\\NAVMAP.IFF";
    assets.txm_filename = assets.texture_root_path + "TXMPACK.PAK";
    assets.acc_filename = assets.texture_root_path + "ACCPACK.PAK";
    RSMixer::getInstance().init();
    RSFontManager::getInstance().init();
    ConvAssetManager::setInstance(std::make_unique<PSConvAssetManager>());
    ConvAssetManager::getInstance().init();
    RSSound::setInstance(std::make_unique<PSSound>());
    RSSound::getInstance().init();
    TestEngine *engine = static_cast<TestEngine *>(&GameEngine::instance());
    engine->init();
    SCState::getInstance().Reset();
    PSState::getInstance().Reset();
    system("xdotool mousemove 300 300");

    RSFontManager &fonts = RSFontManager::getInstance();
    expect(fonts.GetFont("..\\..\\DATA\\FONTS\\MMSML.SHP") != nullptr, "police MMSML.SHP chargée à la demande");
    expect(fonts.GetFont("..\\..\\DATA\\FONTS\\TAGFONT.SHP") != nullptr, "police TAGFONT.SHP chargée à la demande");

    // Menu principal : l'introduction (2 cinématiques, 2 conversations) passe d'abord ; l'essai l'interrompt.
    PSMainMenu *menu = new PSMainMenu();
    menu->init();
    engine->addActivity(menu);
    int intro = 0;
    for (int i = 0; i < 40; i++) {
        engine->step();
        IActivity *top = engine->getCurrentActivity();
        if (top != menu && top->isRunning()) {
            if (dynamic_cast<PSAnimationPlayer *>(top) != nullptr || dynamic_cast<SCConvPlayer *>(top) != nullptr) {
                intro++;
            }
            top->stop();
        }
    }
    expect(intro == 4, "introduction mise en file avant le menu (2 cinématiques et 2 conversations)");
    expect(engine->getCurrentActivity() == menu, "menu principal en haut de la pile après l'introduction");
    steps(engine, 3);
    savePpm("ps_menu");

    // Instant Action : panneaux, choix des cibles, retour.
    key(engine, "i");
    expect(dynamic_cast<PSInstantAction *>(engine->getCurrentActivity()) != nullptr, "touche I : Instant Action");
    steps(engine, 2);
    savePpm("ps_ia_panneaux");
    key(engine, "l");
    steps(engine, 2);
    savePpm("ps_ia_cibles");
    key(engine, "Escape");
    steps(engine, 4);
    expect(engine->getCurrentActivity() == menu, "Échap sur le choix des cibles : retour au menu");

    // Gauntlet : choix de l'avion, deux fois l'avion suivant impossible au clavier (flèches à la souris) ; retour.
    key(engine, "i");
    key(engine, "g");
    steps(engine, 2);
    savePpm("ps_ia_avion");
    key(engine, "Escape");
    steps(engine, 4);
    expect(engine->getCurrentActivity() == menu, "Échap sur le choix de l'avion : retour au menu");

    // Land Attack, cibles japonaises : vol de MISSIONS\INST-M2.IFF, puis retour au menu.
    key(engine, "i");
    key(engine, "l");
    key(engine, "j");
    steps(engine, 2);
    expect(dynamic_cast<PSStrike *>(engine->getCurrentActivity()) != nullptr, "Land Attack, touche J : vol de INST-M2.IFF");
    engine->getCurrentActivity()->stop();
    for (int i = 0; i < 20 && engine->getCurrentActivity() != menu; i++) {
        engine->step();
    }
    expect(engine->getCurrentActivity() == menu, "fin du vol : retour au menu");

    // Générique.
    key(engine, "d");
    expect(dynamic_cast<SCCredit *>(engine->getCurrentActivity()) != nullptr, "touche D : générique");
    steps(engine, 150);
    savePpm("ps_generique");
    key(engine, "Escape");
    for (int i = 0; i < 400 && engine->getCurrentActivity() != menu; i++) {
        engine->step();
    }
    expect(engine->getCurrentActivity() == menu, "fin du générique : retour au menu");

    // Visionneuse d'objets.
    key(engine, "v");
    expect(dynamic_cast<SCObjectViewer *>(engine->getCurrentActivity()) != nullptr, "touche V : visionneuse d'objets");
    steps(engine, 5);
    savePpm("ps_objets");
    engine->getCurrentActivity()->stop();
    steps(engine, 4);
    expect(engine->getCurrentActivity() == menu, "fin de la visionneuse : retour au menu");

    // Nouvelle partie : plaque d'identité, trois champs, Entrée sur l'indicatif.
    key(engine, "s");
    expect(dynamic_cast<PSRegister *>(engine->getCurrentActivity()) != nullptr, "touche S : plaque d'identité");
    steps(engine, 2);
    savePpm("ps_plaque_vide");
    typeText(engine, "Smith");
    key(engine, "Tab");
    typeText(engine, "John7");
    key(engine, "Return");
    typeText(engine, "ace");
    steps(engine, 2);
    savePpm("ps_plaque");
    SCState &state = SCState::getInstance();
    key(engine, "Return");
    steps(engine, 4);
    expect(state.player_name == "SMITH", "nom : SMITH");
    expect(state.player_firstname == "JOHN", "prénom : JOHN (le chiffre est refusé)");
    expect(state.player_callsign == "ACE", "indicatif : ACE");
    // La première mission de la campagne commence par un vol (START_FLIGHT dès PSGameFlow::init) : en haut de la pile,
    // le déroulement ou le vol qu'il a lancé.
    IActivity *afterTag = engine->getCurrentActivity();
    expect(dynamic_cast<PSGameFlow *>(afterTag) != nullptr || dynamic_cast<PSStrike *>(afterTag) != nullptr,
           "après la plaque : déroulement de la campagne (ou son premier vol)");

    printf("%d erreur(s)\n", errors);
    return errors == 0 ? 0 : 1;
}
