//
//  WOGMissionParser.h
//  libRealSpace
//
//  Fichier de mission de Wings of Glory (strike_commander_re/analysis/wings/README.md § 8.7 et 8.8, IMPL_WOG_VOL.md).
//
#pragma once
#include "../realspace/RSMission.h"

// Zone de forme P (Mission_ReadAreas de GLORY.EXE) : la boîte de la forme B, puis un polygone de n points (c0, c1)
// absolus, pas ajoutés au point de référence.
struct WOGPolygonArea : public AREA {
    // les points du polygone dans le plan X/Z de libRealSpace : x = c0, z = −c1
    std::vector<Vector3D> points;
    bool contains(const Vector3D &point) const override;
};

// Même lecture que RSMission (PART de 62 octets, SCNE, CAST, PROG, LOAD…), sauf les zones : forme P en plus de S, C
// et B. Les chunks HOME et TYPE, nouveaux, ne sont pas lus (rôle non établi au-delà du rangement en mémoire).
class WOGMissionParser : public RSMission {
protected:
    void parseMISN_AREA(uint8_t *data, size_t size) override;
};
