// Essai du déroulement de Wings of Glory sous Xvfb : les 7 archives montées par WOGAssetManager, le menu principal
// (WOGMainMenu), un clic sur New Game, le formulaire d'engagement (WOGRegister, nom et prénom tapés), puis le
// déroulement (WOGGameFlow) joué image par image jusqu'au vol ; à chaque changement
// d'activité, son type est écrit et l'écran enregistré (PPM, palette de l'écran). Un clic gauche est simulé quand rien
// ne change pendant un moment : dans une conversation, pour passer au plan suivant ; dans un écran du déroulement, sur
// la zone dont le libellé est le suivant du chemin de la mission 0 jusqu'au vol (bureau du commandant, salle commune,
// terrain, hangar, Sopwith Pup).
// Usage : xvfb-run -a -s "-screen 0 1024x768x24" wog_gameflow_test <dossier des 7 archives> <dossier des images> [images]
#include "../strike_commander/precomp.h"
#include "../engine/desktoptimer.h"
#include "../engine/gametimer.h"
#include "../wings_of_glory/WOGAssetManager.h"
#include "../wings_of_glory/WOGConvAssetManager.h"
#include "../wings_of_glory/WOGConvPlayer.h"
#include "../wings_of_glory/WOGGameFlow.h"
#include "../wings_of_glory/WOGMainMenu.h"
#include "../wings_of_glory/WOGRegister.h"
#include "../wings_of_glory/WOGState.h"
#include "../wings_of_glory/WOGStrike.h"
#include <set>
#include <typeinfo>
#include <unistd.h>

class TestEngine : public GameEngine {
public:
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
            if (!this->activities.empty()) {
                this->activities.top()->focus();
            }
        }
        this->Screen->refresh();
        this->Mouse.flushEvents();
    }
    IActivity *top(void) {
        return this->activities.empty() ? nullptr : this->activities.top();
    }
    size_t depth(void) {
        return this->activities.size();
    }
};

// Accès aux zones de l'écran du déroulement, pour cliquer une zone par son libellé.
class TestGameFlow : public WOGGameFlow {
public:
    bool zoneCenter(const std::string &label, int &x, int &y) {
        if (this->zones == nullptr) {
            return false;
        }
        for (auto zone : *this->zones) {
            if (!zone->active || zone->label == nullptr || *zone->label != label) {
                continue;
            }
            if (zone->quad != nullptr && zone->quad->size() == 4) {
                x = ((*zone->quad)[0]->x + (*zone->quad)[3]->x) / 2;
                y = ((*zone->quad)[0]->y + (*zone->quad)[3]->y) / 2;
            } else {
                x = zone->position.x + zone->dimension.x / 2;
                y = zone->position.y + zone->dimension.y / 2;
            }
            return true;
        }
        return false;
    }
};

static const char *PATH[] = {
    "Talk to the CO",
    "Return to Common Room",
    "Go Outside",
    "Go to Hangar",
    "Fly Sopwith Pup"
};

static std::string outputFolder;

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

// Le moteur prend la position absolue de la souris en mode direct_mouse_control (posé dans main), à la condition qu'elle
// ait bougé : l'événement de mouvement porte un déplacement non nul (fenêtre de 640 × 400 pour l'écran de 320 × 200).
// l'écran X (le vol est dessiné en 3D par OpenGL, hors de l'écran 320 × 200 du VGA) : import d'ImageMagick
static void saveWindow(const std::string &name) {
    std::string path = outputFolder + "/" + name + ".png";
    int x = 0;
    int y = 0;
    SDL_Window *window = SDL_GetWindowFromID(1);
    if (window != nullptr) {
        SDL_GetWindowPosition(window, &x, &y);
    }
    std::string command = "import -window root -crop 640x400+" + std::to_string(x) + "+" + std::to_string(y) + " " + path;
    if (system(command.c_str()) == 0) {
        printf("image %s\n", path.c_str());
    }
}

static void click(int x, int y) {
    SDL_Event event;
    SDL_zero(event);
    event.type = SDL_MOUSEMOTION;
    event.motion.x = x * 2;
    event.motion.y = y * 2;
    event.motion.xrel = 1;
    event.motion.yrel = 1;
    SDL_PushEvent(&event);
    SDL_zero(event);
    event.type = SDL_MOUSEBUTTONDOWN;
    event.button.button = SDL_BUTTON_LEFT;
    event.button.state = SDL_PRESSED;
    event.button.x = x * 2;
    event.button.y = y * 2;
    SDL_PushEvent(&event);
}

static void typeText(const char *text) {
    SDL_Event event;
    SDL_zero(event);
    event.type = SDL_TEXTINPUT;
    strncpy(event.text.text, text, sizeof(event.text.text) - 1);
    SDL_PushEvent(&event);
}

static void pressKey(SDL_Keycode key) {
    SDL_Event event;
    SDL_zero(event);
    event.type = SDL_KEYDOWN;
    event.key.state = SDL_PRESSED;
    event.key.keysym.sym = key;
    event.key.keysym.scancode = SDL_GetScancodeFromKey(key);
    SDL_PushEvent(&event);
    SDL_zero(event);
    event.type = SDL_KEYUP;
    event.key.state = SDL_RELEASED;
    event.key.keysym.sym = key;
    event.key.keysym.scancode = SDL_GetScancodeFromKey(key);
    SDL_PushEvent(&event);
}

static void release(int x, int y) {
    SDL_Event event;
    SDL_zero(event);
    event.type = SDL_MOUSEBUTTONUP;
    event.button.button = SDL_BUTTON_LEFT;
    event.button.state = SDL_RELEASED;
    event.button.x = x * 2;
    event.button.y = y * 2;
    SDL_PushEvent(&event);
}

int main(int argc, char **argv) {
    setvbuf(stdout, nullptr, _IONBF, 0);
    if (argc < 3) {
        printf("usage : wog_gameflow_test <dossier des archives> <dossier des images> [images]\n");
        return 1;
    }
    outputFolder = argv[2];
    int frames = argc > 3 ? atoi(argv[3]) : 3000;
    if (chdir(argv[1]) != 0) {
        return 1;
    }
    GameTimer::getInstance().setTimer(std::make_unique<DesktopTimer>());
    SCRenderer::setInstance(std::make_unique<SCRenderer>());
    RSScreen::setInstance(std::make_unique<RSScreen>());
    AssetManager::setInstance(std::make_unique<WOGAssetManager>());
    GameEngine::setInstance(std::make_unique<TestEngine>());
    SCMainMenu::registerType<WOGMainMenu>();
    SCGameFlow::registerType<TestGameFlow>();
    SCRegister::registerType<WOGRegister>();
    SCConvPlayer::registerType<WOGConvPlayer>();
    SCStrike::registerType<WOGStrike>();
    RSScreen::instance().init(640, 400, false);
    AssetManager &assets = AssetManager::getInstance();
    assets.SetBase("./");
    std::vector<std::string> archives = {
        "WOGDATA1.TRE",
        "WOGDATA2.TRE",
        "WOGDATA3.TRE",
        "WOGDAT3F.TRE",
        "WOGDAT3G.TRE",
        "FLIGHTHD.TRE",
        "FLIGHTCD.TRE"
    };
    assets.init(archives);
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
    assets.conv_pak_filename = assets.gameflow_root_path + "CONVSHPS.PAK";
    assets.conv_data_filename = assets.gameflow_root_path + "CONVDATA.IFF";
    assets.conv_pal_filename = assets.gameflow_root_path + "CONVPALS.PAK";
    assets.convpak_filename = assets.gameflow_root_path + "CONV.PAK";
    assets.txm_filename = assets.texture_root_path + "TXMPACK.PAK";
    assets.acc_filename = assets.txm_filename;
    RSMixer::getInstance().init();
    RSFontManager::getInstance().init();
    ConvAssetManager::setInstance(std::make_unique<WOGConvAssetManager>());
    ConvAssetManager::getInstance().init();
    TestEngine *engine = static_cast<TestEngine *>(&GameEngine::instance());
    engine->init();
    engine->direct_mouse_control = true;

    SCMainMenu *menu = SCMainMenu::create();
    menu->init();
    engine->addActivity(menu);

    IActivity *previous = nullptr;
    size_t previousDepth = 0;
    int still = 0;
    int shot = 0;
    std::set<size_t> clicked;
    int clickX = 160;
    int clickY = 100;
    for (int i = 0; i < frames; i++) {
        engine->step();
        SDL_Delay(5);
        IActivity *current = engine->top();
        if (current != previous || engine->depth() != previousDepth) {
            const char *kind = current == nullptr ? "(aucune)" : typeid(*current).name();
            printf("TEST: image %d, activite %s, pile %zu\n", i, kind, engine->depth());
            previous = current;
            previousDepth = engine->depth();
            still = 0;
            if (dynamic_cast<SCStrike *>(current) != nullptr) {
                printf("TEST: vol atteint\n");
                for (int k = 0; k < 300; k++) {
                    engine->step();
                    if (k == 60 || k == 299) {
                        saveWindow("wog_flow_" + std::to_string(shot++) + "_vol");
                    }
                }
                return 0;
            }
        }
        still++;
        if (still == 8) {
            savePpm("wog_flow_" + std::to_string(shot++));
        }
        // menu : clic sur New Game (bouton de 115 × 13 en (103, 98)) ; formulaire : nom, Entrée, prénom, Entrée
        if (dynamic_cast<WOGMainMenu *>(current) != nullptr && still == 30) {
            click(103 + 57, 98 + 6);
        }
        if (dynamic_cast<WOGMainMenu *>(current) != nullptr && still == 32) {
            release(103 + 57, 98 + 6);
        }
        if (dynamic_cast<WOGRegister *>(current) != nullptr) {
            if (still == 20) {
                typeText("Leonard");
            }
            if (still == 30) {
                savePpm("wog_flow_" + std::to_string(shot++) + "_formulaire");
                pressKey(SDLK_RETURN);
            }
            if (still == 40) {
                typeText("Remi");
            }
            if (still == 50) {
                savePpm("wog_flow_" + std::to_string(shot++) + "_formulaire");
                pressKey(SDLK_RETURN);
            }
            continue;
        }
        TestGameFlow *flow = dynamic_cast<TestGameFlow *>(current);
        if (still % 120 == 60) {
            clickX = 160;
            clickY = 100;
            if (flow != nullptr) {
                // la première zone active du chemin qui n'a pas encore été cliquée ; sinon la plus avancée
                bool found = false;
                for (size_t k = 0; k < sizeof(PATH) / sizeof(PATH[0]) && !found; k++) {
                    if (clicked.count(k) == 0 && flow->zoneCenter(PATH[k], clickX, clickY)) {
                        printf("TEST: clic sur « %s » en (%d, %d)\n", PATH[k], clickX, clickY);
                        clicked.insert(k);
                        found = true;
                    }
                }
                for (int k = (int)(sizeof(PATH) / sizeof(PATH[0])) - 1; k >= 0 && !found; k--) {
                    if (flow->zoneCenter(PATH[k], clickX, clickY)) {
                        printf("TEST: clic sur « %s » en (%d, %d)\n", PATH[k], clickX, clickY);
                        found = true;
                    }
                }
            }
            click(clickX, clickY);
        }
        if (still % 120 == 62) {
            release(clickX, clickY);
        }
        if (still % 120 == 100 && dynamic_cast<TestGameFlow *>(current) != nullptr) {
            savePpm("wog_flow_" + std::to_string(shot++));
        }
    }
    printf("TEST: %d images jouees sans atteindre le vol\n", frames);
    return 0;
}
