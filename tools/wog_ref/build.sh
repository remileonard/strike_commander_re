#!/bin/sh
# Chargement de Wings of Glory dans libRealSpace (branche r4nkine) : copie de libRealSpace, fichiers de
# tools/wog_ref/librealspace copiés par-dessus, compilation de l'essai wog_load_test (XTreArchive, WOGAssetManager,
# AssetManager) et vérification de la syntaxe de neowog_r4 (main.cpp).
# Demande SDL2, imgui, SimpleIni et, pour neowog_r4, les en-têtes de R4nkine (dépôt remileonard/r4nkine) et glm.
# Usage : tools/wog_ref/build.sh <libRealSpace, branche r4nkine> <dossier include de R4nkine> [dossier de sortie]
# Puis :  python3 tools/xtre_extract.py <archives>/FLIGHTHD.TRE --noms <archives>/WOGDATA1.TRE --extraire <réf>/FLIGHTHD
#         (de même pour FLIGHTCD), puis <sortie>/wog_load_test <dossier des 7 archives> <réf>
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
R4INC="$2"
OUT="${3:-/tmp/wog_ref_build}"
rm -rf "$OUT/librealspace" "$OUT/obj"
mkdir -p "$OUT/shim/SDL2" "$OUT/obj"
cp -r "$1" "$OUT/librealspace"
cp -r "$HERE/librealspace/." "$OUT/librealspace/"
LIBRS="$OUT/librealspace/src"
echo '#include <SDL2/SDL_mixer.h>' > "$OUT/shim/SDL2/SDL_mixer_ext.h"
INC="-I$LIBRS -I$LIBRS/strike_commander -I$LIBRS/realspace -I$LIBRS/engine -I$LIBRS/commons -I$LIBRS/commons/pklib"
INC="$INC -I$LIBRS/r4bridge -I/usr/include/SDL2 -I/usr/include/imgui -I/usr/include/imgui/backends -I$OUT/shim -I$R4INC"
FLAGS="-std=c++17 -O2 -w -DSI_NO_CONVERSION $INC"
g++ $FLAGS -fsyntax-only "$LIBRS/executables/neowog_r4/main.cpp"
for f in realspace/AssetManager.cpp realspace/TreArchive.cpp realspace/XTreArchive.cpp realspace/PakArchive.cpp \
    realspace/Base.cpp wings_of_glory/WOGAssetManager.cpp engine/Loader.cpp commons/ByteStream.cpp \
    commons/LZBuffer.cpp commons/PKWareDecompressor.cpp commons/SpeechDecompressor.cpp commons/md5.cpp; do
    g++ $FLAGS -c "$LIBRS/$f" -o "$OUT/obj/$(echo "$f" | tr / _).o"
done
for f in "$LIBRS"/commons/pklib/*.c; do
    gcc -w -O2 $INC -c "$f" -o "$OUT/obj/c_$(basename "$f" .c).o"
done
mkdir -p "$LIBRS/tests_wog"
cp "$HERE/wog_load_test.cpp" "$LIBRS/tests_wog/"
# AssetManager.cpp tire RSFontManager, RSSound et OpenGL, dont l'essai ne se sert pas.
g++ $FLAGS "$LIBRS/tests_wog/wog_load_test.cpp" "$OUT"/obj/*.o -lSDL2 -Wl,--unresolved-symbols=ignore-all \
    -o "$OUT/wog_load_test"
echo "$OUT/wog_load_test"
