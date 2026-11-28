#!/bin/sh
# Compile la vérification de PSAnimationPlayer, PSGameFlow et main.cpp (sans édition de liens), puis l'essai
# ps_midgame_test (SCAnimationArchive et RSMidgame modifiés) contre libRealSpace, avec les fichiers de
# tools/ps_midgame_ref/librealspace/src copiés par-dessus une copie de libRealSpace.
# Demande SDL2, SDL2_ttf, SDL2_mixer, OpenGL, GLU, imgui et SimpleIni (paquets Debian ou Ubuntu).
# Usage : tools/ps_midgame_ref/build.sh <dossier libRealSpace> [dossier de sortie]
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${2:-/tmp/ps_midgame_ref_build}"
rm -rf "$OUT/librealspace"
mkdir -p "$OUT/shim/SDL2"
cp -r "$1" "$OUT/librealspace"
cp -r "$HERE/librealspace/src/." "$OUT/librealspace/src/"
LIBRS="$OUT/librealspace/src"
echo '#include <SDL2/SDL_mixer.h>' > "$OUT/shim/SDL2/SDL_mixer_ext.h"
INC="-I$LIBRS -I$LIBRS/strike_commander -I$LIBRS/realspace -I$LIBRS/engine -I$LIBRS/commons -I$LIBRS/commons/Nuked-OPL3"
INC="$INC -I/usr/include/SDL2 -I/usr/include/imgui -I/usr/include/imgui/backends -I$OUT/shim"
FLAGS="-std=c++17 -O0 -w -DSI_NO_CONVERSION $INC"
for f in "$LIBRS"/pacific_strike/PSAnimationPlayer.cpp "$LIBRS"/pacific_strike/PSGameFlow.cpp "$LIBRS"/executables/ps/main.cpp \
    "$LIBRS"/strike_commander/SCAnimationPlayer.cpp "$LIBRS"/strike_commander/SCGameFlow.cpp; do
    g++ $FLAGS -fsyntax-only "$f"
done
mkdir -p "$OUT/obj"
# Mt32Synth demande boost : pas utile à l'essai.
for f in "$LIBRS"/realspace/*.cpp "$LIBRS"/commons/*.cpp "$LIBRS"/engine/*.cpp; do
    case "$f" in *Mt32Synth.cpp) continue ;; esac
    g++ $FLAGS -c "$f" -o "$OUT/obj/$(basename "$(dirname "$f")")_$(basename "$f" .cpp).o"
done
for f in "$LIBRS"/commons/pklib/*.c "$LIBRS"/commons/Nuked-OPL3/*.c; do
    gcc -w $INC -c "$f" -o "$OUT/obj/c_$(basename "$f" .c).o"
done
mkdir -p "$LIBRS/tests_ps"
cp "$HERE/ps_midgame_test.cpp" "$LIBRS/tests_ps/"
g++ $FLAGS "$LIBRS/tests_ps/ps_midgame_test.cpp" "$OUT"/obj/*.o -lGL -lGLU -lSDL2 -lSDL2_ttf -lSDL2_mixer \
    -Wl,--unresolved-symbols=ignore-all -o "$OUT/ps_midgame_test"
echo "$OUT/ps_midgame_test"
