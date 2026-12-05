#!/bin/bash
# Compile toute la bibliothèque libRealSpace (branche r4nkine) avec les fichiers de tools/wog_ref/librealspace copiés
# par-dessus, puis lie l'exécutable neowog_r4 (Wings of Glory : menus, déroulement, vol avec WOGPlane, WOGBrain...).
# Compilation incrémentale : un .o n'est refait que si son .cpp est plus récent ; FORCE=1 refait tout (à faire après
# une modification d'en-tête de base, ex. une fonction rendue virtuelle dans RSEntity.h).
# Usage : tools/wog_ref/build_r4.sh <libRealSpace, branche r4nkine> tools/wog_ref <R4nkine installé> <sortie>
#   <R4nkine installé> : préfixe d'installation fait par tools/wog_ref/build_r4nkine.sh (include/ et lib/libr4nkine.a)
LRS="$1"; REF="$2"; R4="$3"; OUT="$4"
mkdir -p "$OUT/obj" "$OUT/shim/SDL2"
if [ ! -d "$OUT/librealspace" ]; then cp -r "$LRS" "$OUT/librealspace"; fi
cp -r "$REF/librealspace/." "$OUT/librealspace/"
LIBRS="$OUT/librealspace/src"
echo '#include <SDL2/SDL_mixer.h>' > "$OUT/shim/SDL2/SDL_mixer_ext.h"
export INC="-I$LIBRS -I$LIBRS/strike_commander -I$LIBRS/realspace -I$LIBRS/engine -I$LIBRS/commons -I$LIBRS/commons/pklib -I$LIBRS/commons/Nuked-OPL3 -I$LIBRS/r4bridge -I$LIBRS/r4game -I/usr/include/SDL2 -I/usr/include/imgui -I/usr/include/imgui/backends -I$OUT/shim -I$R4/include"
export OUT
one() {
    f="$1"
    o="$OUT/obj/$(basename "$(dirname "$f")")_$(basename "$f" .cpp).o"
    if [ ! -f "$o" ] || [ "$f" -nt "$o" ] || [ -n "$FORCE" ]; then
        g++ -std=c++17 -O1 -w -DSI_NO_CONVERSION $INC -c "$f" -o "$o" 2> "$o.err" || { echo "FAIL $f"; head -5 "$o.err"; }
    fi
}
export -f one
ls $LIBRS/realspace/*.cpp $LIBRS/commons/*.cpp $LIBRS/engine/*.cpp $LIBRS/strike_commander/*.cpp $LIBRS/pacific_strike/*.cpp \
   $LIBRS/wings_of_glory/*.cpp $LIBRS/r4bridge/*.cpp $LIBRS/r4game/*.cpp $LIBRS/executables/neowog_r4/*.cpp \
   | grep -v "Mt32Synth\|R4Mixer" | xargs -P 8 -I{} bash -c 'one "$@"' _ {}
for f in "$LIBRS"/commons/pklib/*.c "$LIBRS"/commons/Nuked-OPL3/*.c; do
    o="$OUT/obj/c_$(basename "$f" .c).o"; [ -f "$o" ] || gcc -w -O1 $INC -c "$f" -o "$o"
done
printf '#include <SDL.h>\nbool ImGui_ImplSDL2_ProcessEvent(const SDL_Event *) {\n    return false;\n}\n' > "$OUT/imgui_stub.cpp"
[ -f "$OUT/imgui_stub.o" ] || g++ -c -I/usr/include/SDL2 "$OUT/imgui_stub.cpp" -o "$OUT/imgui_stub.o"
g++ -o "$OUT/neowog_r4" "$OUT"/obj/*.o "$OUT/imgui_stub.o" "$R4/lib/libr4nkine.a" -lGL -lGLU -lSDL2 -lSDL2_ttf -lSDL2_mixer -lboost_filesystem -lsimpleini -limgui -lpthread -ldl \
   -Wl,--unresolved-symbols=ignore-all 2>&1 | grep -v "warning\|relocation" | head -20
ls -la "$OUT/neowog_r4"
