#!/bin/sh
# Compile et installe le moteur R4nkine (dépôt remileonard/r4nkine) sans applications, exemples, essais, assimp, XR
# ni son : c'est ce dont build_r4.sh a besoin (en-têtes + lib/libr4nkine.a).
# Le CMake de R4nkine cherche un module FindStb (fourni ici, r4nkine/FindStb.cmake : stb_image.h de /usr/include/stb)
# et cgltf.h : le télécharger (en-tête unique, https://github.com/jkuhlmann/cgltf) dans un dossier passé en 3e argument.
# Paquets utilisés : cmake, libglm-dev, libstb-dev, libsdl2-dev, libboost-filesystem-dev, libsimpleini-dev, libimgui-dev.
# Usage : tools/wog_ref/build_r4nkine.sh <source de r4nkine> <préfixe d'installation> <dossier contenant cgltf.h>
set -e
HERE="$(cd "$(dirname "$0")" && pwd)"
SRC="$1"
PREFIX="$2"
CGLTF="$3"
BUILD="$PREFIX.build"
cmake -S "$SRC" -B "$BUILD" -DCMAKE_BUILD_TYPE=Release -DR4_BUILD_APPS=OFF -DR4_BUILD_EXAMPLES=OFF \
    -DR4_BUILD_TESTS=OFF -DR4_WITH_ASSIMP=OFF -DR4_BUILD_XR=OFF -DR4_BUILD_AUDIO=OFF \
    -DCMAKE_INSTALL_PREFIX="$PREFIX" -DCMAKE_MODULE_PATH="$HERE/r4nkine" -DCGLTF_INCLUDE_DIR="$CGLTF"
cmake --build "$BUILD" -j8
cmake --install "$BUILD"
ls -la "$PREFIX/lib/libr4nkine.a"
