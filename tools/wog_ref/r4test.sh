#!/bin/sh
# Essai de vol sans écran (wog_r4_flight_test.cpp) : lié aux objets déjà compilés par build_r4.sh, lancé sous Xvfb.
# Usage : tools/wog_ref/r4test.sh <sortie de build_r4.sh> <R4nkine installé> <dossier de lancement> <dossier des images>
#                                 [mission, défaut MISN-1.IFF] [nombre de tics, défaut 300] [scénario, défaut bas]
#   <dossier de lancement> : contient assets/ (les 7 archives) et default_bindings.cfg ; le journal va dans r4f.log
HERE="$(cd "$(dirname "$0")" && pwd)"
O="$1"
R4="$2"
RUN="$3"
IMG="$4"
LIBRS="$O/librealspace/src"
INC="-I$LIBRS -I$LIBRS/strike_commander -I$LIBRS/realspace -I$LIBRS/engine -I$LIBRS/commons -I$LIBRS/commons/pklib"
INC="$INC -I$LIBRS/commons/Nuked-OPL3 -I$LIBRS/r4bridge -I$LIBRS/r4game -I/usr/include/SDL2 -I/usr/include/imgui"
INC="$INC -I/usr/include/imgui/backends -I$O/shim -I$R4/include"
mkdir -p "$LIBRS/tests_wog"
cp "$HERE/wog_r4_flight_test.cpp" "$LIBRS/tests_wog/"
cd "$O" && g++ -std=c++17 -O1 -w -DSI_NO_CONVERSION $INC "$LIBRS/tests_wog/wog_r4_flight_test.cpp" \
    $(ls obj/*.o | grep -v neowog_r4_main) imgui_stub.o "$R4/lib/libr4nkine.a" -lGL -lGLU -lSDL2 -lSDL2_ttf \
    -lSDL2_mixer -lboost_filesystem -lsimpleini -limgui -lpthread -ldl -Wl,--unresolved-symbols=ignore-all \
    -o wog_r4_flight_test 2>&1 | grep -v "warning\|relocation" | head -5
cd "$RUN" && timeout 300 xvfb-run -a -s "-screen 0 1024x768x24" "$O/wog_r4_flight_test" "$RUN/assets" "$IMG" \
    "${5:-MISN-1.IFF}" "${6:-300}" "${7:-bas}" > r4f.log 2>&1
grep -a "^TEST\|area in\|Segmentation" r4f.log
