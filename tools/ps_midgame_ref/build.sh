#!/bin/sh
# Compile libRealSpace avec les fichiers de tools/ps_midgame_ref/librealspace/src copiés par-dessus une copie, puis
# les deux essais :
#   ps_midgame_test : SCAnimationArchive (archives « #k ») et RSMidgame (textes BEGN) sur PACIFIC.DAT ;
#   ps_menu_test    : menu principal, plaque d'identité, Instant Action, générique et visionneuse d'objets, dans une
#                     fenêtre SDL sous Xvfb, touches envoyées par xdotool.
# Demande SDL2, SDL2_ttf, SDL2_mixer, OpenGL, GLU, imgui, SimpleIni (libsimpleini-dev), boost filesystem
# (libboost-filesystem-dev) ; pour lancer ps_menu_test : xvfb et xdotool (paquets Debian ou Ubuntu).
# Mt32Synth (sortie MT-32, demande mt32emu) n'est pas compilé ; ImGui_ImplSDL2_ProcessEvent est remplacé par une
# fonction vide (les essais n'ouvrent pas ImGui).
# Usage : tools/ps_midgame_ref/build.sh <dossier libRealSpace> [dossier de sortie]
# Puis :  ps_midgame_test <dossier de PACIFIC.DAT> <fichier PS_*.IFF>...
#         xvfb-run -a -s "-screen 0 1024x768x24" ps_menu_test <dossier de PACIFIC.DAT, avec assets/PS_*.IFF> <images>
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
OUT="${2:-/tmp/ps_midgame_ref_build}"
rm -rf "$OUT/librealspace" "$OUT/obj"
mkdir -p "$OUT/shim/SDL2" "$OUT/obj"
cp -r "$1" "$OUT/librealspace"
cp -r "$HERE/librealspace/src/." "$OUT/librealspace/src/"
LIBRS="$OUT/librealspace/src"
echo '#include <SDL2/SDL_mixer.h>' > "$OUT/shim/SDL2/SDL_mixer_ext.h"
INC="-I$LIBRS -I$LIBRS/strike_commander -I$LIBRS/realspace -I$LIBRS/engine -I$LIBRS/commons -I$LIBRS/commons/Nuked-OPL3"
INC="$INC -I/usr/include/SDL2 -I/usr/include/imgui -I/usr/include/imgui/backends -I$OUT/shim"
FLAGS="-std=c++17 -O0 -w -DSI_NO_CONVERSION $INC"
for f in "$LIBRS"/realspace/*.cpp "$LIBRS"/commons/*.cpp "$LIBRS"/engine/*.cpp "$LIBRS"/strike_commander/*.cpp \
    "$LIBRS"/pacific_strike/*.cpp; do
    case "$f" in *Mt32Synth.cpp) continue ;; esac
    g++ $FLAGS -c "$f" -o "$OUT/obj/$(basename "$(dirname "$f")")_$(basename "$f" .cpp).o"
done
for f in "$LIBRS"/commons/pklib/*.c "$LIBRS"/commons/Nuked-OPL3/*.c; do
    gcc -w $INC -c "$f" -o "$OUT/obj/c_$(basename "$f" .c).o"
done
g++ $FLAGS -fsyntax-only "$LIBRS"/executables/ps/main.cpp
cat > "$OUT/imgui_stub.cpp" << 'EOF'
#include <SDL.h>
bool ImGui_ImplSDL2_ProcessEvent(const SDL_Event *) {
    return false;
}
EOF
g++ -c -I/usr/include/SDL2 "$OUT/imgui_stub.cpp" -o "$OUT/imgui_stub.o"
LIBS="-lGL -lGLU -lSDL2 -lSDL2_ttf -lSDL2_mixer -lboost_filesystem -lsimpleini -limgui"
mkdir -p "$LIBRS/tests_ps"
cp "$HERE/ps_midgame_test.cpp" "$HERE/ps_menu_test.cpp" "$LIBRS/tests_ps/"
for t in ps_midgame_test ps_menu_test; do
    g++ $FLAGS "$LIBRS/tests_ps/$t.cpp" "$OUT"/obj/*.o "$OUT/imgui_stub.o" $LIBS \
        -Wl,--unresolved-symbols=ignore-all -o "$OUT/$t"
    echo "$OUT/$t"
done
