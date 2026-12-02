// Essai du vol de Wings of Glory sur R4nkine sous Xvfb : initialisation de neowog_r4 (écran, VGA, chargement, rendu et
// minuteur de r4game ; archives par WOGAssetManager), puis une mission lancée comme par le déroulement (bit 760 : le
// Pup) avec R4WOGStrike ; la fenêtre est enregistrée (import d'ImageMagick) à quelques images. Avec « haut » en 5e
// argument, la caméra est posée au-dessus du joueur (250 m d'altitude, 1 200 m vers le sud-ouest) et regarde au-delà de lui, vers le nord-est, pour voir
// la carte et les objets de l'aérodrome. Avec « f1 », la touche F1 (vue avant) est appuyée à l'image 30.
// Usage : xvfb-run -a -s "-screen 0 1024x768x24" wog_r4_flight_test <dossier des 7 archives> <dossier des images>
//         [mission] [images]
#include "../strike_commander/precomp.h"
#include "../engine/gametimer.h"
#include "../r4game/R4Loader.h"
#include "../r4game/R4Renderer.h"
#include "../r4game/R4Screen.h"
#include "../r4game/R4Timer.h"
#include "../r4game/R4VGA.h"
#include "../r4game/R4WOGStrike.h"
#include "../wings_of_glory/WOGAssetManager.h"
#include "../wings_of_glory/WOGConvAssetManager.h"
#include "../wings_of_glory/WOGState.h"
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
        }
        this->Screen->refresh();
        this->Mouse.flushEvents();
    }
};

// R4WOGStrike dont la caméra, une fois placée par le jeu, peut être posée au-dessus du joueur.
class TestStrike : public R4WOGStrike {
public:
    bool overview{ false };

protected:
    void afterCameraPlaced() override {
        if (this->overview && this->player_plane != nullptr) {
            Point3D eye = {
                this->player_plane->x - 1200.0f,
                250.0f,
                this->player_plane->z + 1200.0f
            };
            Point3D target = {
                this->player_plane->x + 1500.0f,
                0.0f,
                this->player_plane->z - 1500.0f
            };
            this->camera->SetPosition(&eye);
            this->camera->lookAt(&target);
        }
        R4WOGStrike::afterCameraPlaced();
    }
};

static std::string outputFolder;

// une touche appuyée ou relâchée au serveur X (xdotool) : le moteur lit l'état du clavier (SDL_GetKeyboardState), que
// des événements SDL ajoutés ne changent pas
static void xKey(const char *action, const char *key) {
    std::string command = std::string("xdotool search --sync --onlyvisible --class . windowfocus --sync ") + action + " " + key;
    if (system(command.c_str()) != 0) {
        printf("TEST: xdotool %s %s en echec\n", action, key);
    }
}

static void saveWindow(const std::string &name) {
    int x = 0;
    int y = 0;
    int width = 800;
    int height = 600;
    SDL_Window *window = SDL_GetWindowFromID(1);
    if (window != nullptr) {
        SDL_GetWindowPosition(window, &x, &y);
        SDL_GetWindowSize(window, &width, &height);
    }
    std::string path = outputFolder + "/" + name + ".png";
    std::string command = "import -window root -crop " + std::to_string(width) + "x" + std::to_string(height) + "+" + std::to_string(x) + "+" + std::to_string(y) + " " + path;
    if (system(command.c_str()) == 0) {
        printf("image %s\n", path.c_str());
    }
}

int main(int argc, char **argv) {
    setvbuf(stdout, nullptr, _IONBF, 0);
    if (argc < 3) {
        printf("usage : wog_r4_flight_test <dossier des archives> <dossier des images> [mission] [images]\n");
        return 1;
    }
    outputFolder = argv[2];
    std::string mission = argc > 3 ? argv[3] : "MISN-1.IFF";
    int frames = argc > 4 ? atoi(argv[4]) : 300;
    bool overview = argc > 5 && std::string(argv[5]) == "haut";
    // « f1 » : F1 (vue avant, le cockpit) appuyée à l'image 30
    bool cockpit = argc > 5 && std::string(argv[5]) == "f1";
    if (chdir(argv[1]) != 0) {
        return 1;
    }
    GameTimer::getInstance().setTimer(std::make_unique<R4Timer>());
    SCRenderer::setInstance(std::make_unique<R4Renderer>());
    SCStrike::registerType<TestStrike>();
    RSScreen::setInstance(std::make_unique<R4Screen>());
    RSVGA::setInstance(std::make_unique<R4VGA>());
    Loader::setInstance(std::make_unique<R4Loader>());
    AssetManager::setInstance(std::make_unique<WOGAssetManager>());
    GameEngine::setInstance(std::make_unique<TestEngine>());
    RSScreen::instance().init(800, 600, false);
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
    assets.optshps_filename = assets.gameflow_root_path + "WWISHPS.PAK";
    assets.optpals_filename = assets.gameflow_root_path + "WWIPALS.PAK";
    assets.txm_filename = assets.texture_root_path + "TXMPACK.PAK";
    assets.acc_filename = assets.txm_filename;
    RSMixer::getInstance().init();
    RSFontManager::getInstance().init();
    TestEngine *engine = static_cast<TestEngine *>(&GameEngine::instance());
    engine->init();

    WOGState::getInstance().Reset();
    WOGState::getInstance().flight_from_gameflow = true;
    WOGState::getInstance().setVariable(760, 1);
    SCStrike *strike = SCStrike::create();
    printf("TEST: SCStrike::create rend %s\n", dynamic_cast<R4WOGStrike *>(strike) != nullptr ? "un R4WOGStrike" : "autre chose");
    strike->init();
    dynamic_cast<TestStrike *>(strike)->overview = overview;
    strike->setMission(mission.c_str());
    engine->addActivity(strike);
    for (int i = 0; i < frames; i++) {
        if (cockpit && i == 30) {
            xKey("keydown", "F1");
        }
        if (cockpit && i == 33) {
            xKey("keyup", "F1");
        }
        engine->step();
        if (i == 10 || i == frames / 2 || i == frames - 1) {
            saveWindow("wog_r4_" + std::string(overview ? "haut_" : cockpit ? "f1_" : "") + std::to_string(i));
        }
    }
    printf("TEST: %d images\n", frames);
    return 0;
}
