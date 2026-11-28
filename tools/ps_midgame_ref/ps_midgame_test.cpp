// Essai : lit chaque fichier PS_*.IFF avec SCAnimationArchive (modifié : archives « #k ») et les sous-titres avec
// RSMidgame::InitFromBEGN, sur PACIFIC.DAT, et vérifie que chaque calque, palette et son trouve ses données.
// Usage : ps_midgame_test <dossier contenant PACIFIC.DAT> <fichier PS_*.IFF>...
#include "../../strike_commander/precomp.h"

int main(int argc, char **argv) {
    AssetManager &assets = AssetManager::getInstance();
    std::string base = std::string(argv[1]) + "/";
    assets.SetBase(base.c_str());
    std::vector<std::string> tre = {
        "PACIFIC.DAT"
    };
    assets.init(tre);
    RSMidgame texts;
    const char *keys[6] = {
        "STRTTEXT",
        "ENDTEXT1",
        "ENDTEXT2",
        "ENDTEXT3",
        "ENDTEXT4",
        "ENDTEXT5"
    };
    for (int i = 0; i < 6; i++) {
        std::string name = std::string("..\\..\\DATA\\GAMEFLOW\\") + keys[i] + ".IFF";
        TreEntry *e = assets.GetEntryByName(name.c_str());
        if (e == nullptr) {
            printf("absent : %s\n", name.c_str());
            continue;
        }
        texts.InitFromBEGN(keys[i], e->data, e->size);
        printf("%s : %zu textes, texte 0 = \"%s\"\n", keys[i], texts.midgame_texts[keys[i]].DATA.size(),
               texts.midgame_texts[keys[i]].DATA.empty() ? "" : texts.midgame_texts[keys[i]].DATA[0].c_str());
    }
    int errors = 0;
    for (int a = 2; a < argc; a++) {
        SCAnimationArchive archive;
        std::vector<MIDGAME_SHOT *> shots;
        if (!archive.LoadFromFile(argv[a], shots)) {
            printf("%s : lecture impossible\n", argv[a]);
            errors++;
            continue;
        }
        int layers = 0;
        int images = 0;
        int sounds = 0;
        int palettes = 0;
        int textes = 0;
        for (MIDGAME_SHOT *shot : shots) {
            for (MIDGAME_SHOT_BG *bg : shot->background) {
                layers++;
                if (bg->image == nullptr || bg->image->GetNumImages() == 0) {
                    printf("  calque sans image : entrée %d\n", bg->pak_entry_id);
                    errors++;
                } else {
                    images += (int)bg->image->GetNumImages();
                }
            }
            for (MIDGAME_SHOT_SOUND *s : shot->sounds) {
                if (s->sound != nullptr) {
                    sounds++;
                } else {
                    printf("  son absent : entrée %d\n", s->pak_entry_id);
                }
            }
            for (const MIDGAME_PALETTE_REF &p : shot->palettes) {
                PakEntry *e = p.pak != nullptr ? p.pak->GetEntry(p.entry) : nullptr;
                if (e == nullptr || e->size < 772) {
                    printf("  palette absente : %s %d\n", p.archive.c_str(), p.entry);
                    errors++;
                } else {
                    palettes++;
                }
            }
            for (MIDGAME_TEXT_LINE *t : shot->textes) {
                auto found = texts.midgame_texts.find(t->key);
                if (found == texts.midgame_texts.end() || t->id < 0 || t->id >= (int)found->second.DATA.size()) {
                    printf("  texte absent : %s %d\n", t->key.c_str(), t->id);
                } else {
                    textes++;
                }
            }
        }
        printf("%s : %zu plans, %d calques (%d images), %d palettes, %d sons, %d textes\n", argv[a], shots.size(),
               layers, images, palettes, sounds, textes);
    }
    printf("erreurs : %d\n", errors);
    return errors == 0 ? 0 : 1;
}
