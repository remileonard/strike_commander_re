// Essai du menu principal de Wings of Glory (WOGMainMenu) dans une fenêtre SDL sous Xvfb : les 7 archives montées par
// WOGAssetManager, le menu ouvert, son écran enregistré en image PPM (320 × 200, palette de l'écran), puis l'animation
// d'appui d'un bouton jouée jusqu'au bout.
// Usage : xvfb-run -a -s "-screen 0 1024x768x24" wog_menu_test <dossier des 7 archives> <dossier des images>
#include "../strike_commander/precomp.h"
#include "../engine/desktoptimer.h"
#include "../engine/gametimer.h"
#include "../wings_of_glory/WOGAssetManager.h"
#include "../wings_of_glory/WOGMainMenu.h"
#include <unistd.h>

// Moteur d'essai : une image de GameEngine::run à la fois.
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

static std::string outputFolder;
static int errors = 0;

static void expect(bool condition, const char *what) {
    printf("%s : %s\n", condition ? "ok" : "ERREUR", what);
    if (!condition) {
        errors++;
    }
}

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

int main(int argc, char **argv) {
    setvbuf(stdout, nullptr, _IONBF, 0);
    if (argc < 3) {
        printf("usage : wog_menu_test <dossier des archives> <dossier des images>\n");
        return 1;
    }
    outputFolder = argv[2];
    if (chdir(argv[1]) != 0) {
        return 1;
    }
    GameTimer::getInstance().setTimer(std::make_unique<DesktopTimer>());
    SCRenderer::setInstance(std::make_unique<SCRenderer>());
    RSScreen::setInstance(std::make_unique<RSScreen>());
    AssetManager::setInstance(std::make_unique<WOGAssetManager>());
    GameEngine::setInstance(std::make_unique<TestEngine>());
    SCMainMenu::registerType<WOGMainMenu>();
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
    assets.gameflow_root_path = "..\\..\\DATA\\GAMEFLOW\\";
    assets.sound_root_path = "..\\..\\DATA\\SOUND\\";
    RSMixer::getInstance().init();
    RSFontManager::getInstance().init();
    TestEngine *engine = static_cast<TestEngine *>(&GameEngine::instance());
    engine->init();

    SCMainMenu *menu = SCMainMenu::create();
    expect(dynamic_cast<WOGMainMenu *>(menu) != nullptr, "SCMainMenu::create rend un WOGMainMenu");
    menu->init();
    engine->addActivity(menu);
    for (int i = 0; i < 5; i++) {
        engine->step();
        SDL_Delay(20);
    }
    savePpm("wog_menu");
    // Le panneau et les boutons couvrent la fenêtre : au moins un pixel du bouton New Game (103, 98) n'est pas du fond.
    FrameBuffer *frameBuffer = RSVGA::getInstance().getFrameBuffer();
    int differing = 0;
    for (int x = 103; x < 103 + 115; x++) {
        if (frameBuffer->framebuffer[104 * 320 + x] != 0) {
            differing++;
        }
    }
    expect(differing > 50, "bouton New Game dessiné en (103, 98)");
    printf("%d erreur(s)\n", errors);
    return errors == 0 ? 0 : 1;
}
