// Essai du chargement de Wings of Glory : WOGAssetManager monte les 7 archives (TRE à noms en clair et XTRE à noms
// hachés), puis :
//   1. chaque hachage de l'index de FLIGHTHD.TRE et de FLIGHTCD.TRE est retrouvé par la recherche en arbre du jeu
//      (XTreArchive::GetEntryByHash) et le fichier se décompresse à la taille annoncée ;
//   2. chaque fichier extrait par tools/xtre_extract.py (dossier <référence>/<archive>/...) est trouvé par son nom
//      (AssetManager::GetEntryByName) avec les mêmes octets ; les fichiers sans nom (INCONNU/<hachage>) par leur hachage ;
//   3. chaque nom des archives à noms en clair est trouvé.
// Usage : wog_load_test <dossier des archives> <dossier de référence de xtre_extract.py>
#include "../realspace/AssetManager.h"
#include "../realspace/XTreArchive.h"
#include "../wings_of_glory/WOGAssetManager.h"
#include <algorithm>
#include <cstdio>
#include <cstring>
#include <filesystem>
#include <fstream>
#include <iterator>
#include <string>
#include <vector>

static int errors = 0;

static void expect(bool condition, const std::string &what) {
    if (!condition) {
        printf("ERREUR : %s\n", what.c_str());
        errors++;
    }
}

static std::vector<uint8_t> readFile(const std::filesystem::path &path) {
    std::ifstream file(path, std::ios::binary);
    return std::vector<uint8_t>(std::istreambuf_iterator<char>(file), std::istreambuf_iterator<char>());
}

static bool sameBytes(TreEntry *entry, const std::vector<uint8_t> &bytes) {
    return entry != nullptr && entry->size == bytes.size() && memcmp(entry->data, bytes.data(), bytes.size()) == 0;
}

int main(int argc, char **argv) {
    setvbuf(stdout, nullptr, _IONBF, 0);
    if (argc < 3) {
        printf("usage : wog_load_test <dossier des archives> <dossier de référence>\n");
        return 1;
    }
    AssetManager::setInstance(std::make_unique<WOGAssetManager>());
    WOGAssetManager &assets = static_cast<WOGAssetManager &>(AssetManager::getInstance());
    std::string base = std::string(argv[1]) + "/";
    assets.SetBase(base.c_str());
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
    expect(assets.xtres.size() == 2, "deux archives XTRE");
    expect(assets.tres.size() == 5, "cinq archives à noms en clair");

    // 1. Tous les hachages des index.
    const char *xtreNames[2] = {
        "FLIGHTHD",
        "FLIGHTCD"
    };
    for (size_t a = 0; a < assets.xtres.size() && a < 2; a++) {
        XTreArchive *xtre = assets.xtres[a];
        std::vector<uint32_t> hashes = xtre->GetHashes();
        int found = 0;
        int collisions = 0;
        for (uint32_t hash : hashes) {
            if (xtre->IsCollision(hash)) {
                collisions++;
                continue;
            }
            TreEntry *entry = xtre->GetEntryByHash(hash);
            char text[64];
            snprintf(text, sizeof(text), "%s : hachage %08X", xtreNames[a], hash);
            expect(entry != nullptr, text);
            if (entry != nullptr) {
                found++;
            }
        }
        printf("%s : %zu fichiers, %zu hachages, %d fichiers retrouvés par l'arbre, %d listes de collisions\n",
               xtreNames[a], xtre->GetNumFiles(), hashes.size(), found, collisions);
    }

    // 2. Fichiers extraits par xtre_extract.py.
    for (int a = 0; a < 2; a++) {
        std::filesystem::path root = std::filesystem::path(argv[2]) / xtreNames[a];
        int named = 0;
        int unnamed = 0;
        std::vector<std::vector<uint8_t>> withoutHash;
        for (auto &item : std::filesystem::recursive_directory_iterator(root)) {
            if (!item.is_regular_file()) {
                continue;
            }
            std::string relative = std::filesystem::relative(item.path(), root).generic_string();
            std::vector<uint8_t> bytes = readFile(item.path());
            if (relative.rfind("SANS_HACHAGE/", 0) == 0) {
                withoutHash.push_back(bytes);
                continue;
            }
            if (relative.rfind("INCONNU/", 0) == 0) {
                uint32_t hash = (uint32_t)strtoul(relative.c_str() + 8, nullptr, 16);
                expect(sameBytes(assets.xtres[a]->GetEntryByHash(hash), bytes), "hachage " + relative);
                unnamed++;
                continue;
            }
            std::string name = "..\\..\\" + relative;
            for (char &c : name) {
                if (c == '/') {
                    c = '\\';
                }
            }
            expect(sameBytes(assets.xtres[a]->GetEntryByName(name.c_str()), bytes), "nom dans l'archive XTRE " + name);
            expect(sameBytes(assets.GetEntryByName(name), bytes), "nom " + name);
            named++;
        }
        // Les fichiers des listes de collisions : xtre_extract.py ne les nomme pas (SANS_HACHAGE/<position>) ; chacun
        // doit être trouvé par son nom et être l'un d'eux.
        if (a == 1) {
            const char *missions[10] = {
                "MISN-18",
                "MISN-19",
                "MISN-20",
                "MISN-21",
                "MISN-28",
                "MISN-29",
                "MISN-30",
                "MISN-31",
                "MISN-38",
                "MISN-40"
            };
            std::vector<TreEntry *> seen;
            for (const char *mission : missions) {
                std::string name = std::string("..\\..\\DATA\\MISSIONS\\") + mission + ".IFF";
                TreEntry *entry = assets.xtres[a]->GetEntryByName(name.c_str());
                bool matches = false;
                for (const std::vector<uint8_t> &bytes : withoutHash) {
                    if (sameBytes(entry, bytes)) {
                        matches = true;
                    }
                }
                bool distinct = std::find(seen.begin(), seen.end(), entry) == seen.end();
                seen.push_back(entry);
                expect(matches && distinct, "liste de collisions : " + name);
            }
            printf("FLIGHTCD : 10 missions des listes de collisions trouvées par leur nom (%zu fichiers sans hachage)\n",
                   withoutHash.size());
        }
        printf("%s : %d fichiers nommés et %d sans nom identiques à xtre_extract.py\n", xtreNames[a], named, unnamed);
    }

    // 3. Noms des archives à noms en clair.
    int plain = 0;
    for (TreArchive *tre : assets.tres) {
        for (TreEntry *entry : tre->entries) {
            expect(assets.GetEntryByName(entry->name) == entry, std::string("nom ") + entry->name);
            plain++;
        }
    }
    printf("archives à noms en clair : %d fichiers trouvés par leur nom\n", plain);

    // 4. Un nom en minuscules, comme le jeu peut le demander avant de le mettre en majuscules.
    expect(assets.GetEntryByName("..\\..\\data\\terrain\\map2.pak") != nullptr, "map2.pak en minuscules");
    expect(assets.GetEntryByName("..\\..\\DATA\\TERRAIN\\ABSENT.PAK") == nullptr, "nom absent");

    printf("%d erreur(s)\n", errors);
    return errors == 0 ? 0 : 1;
}
