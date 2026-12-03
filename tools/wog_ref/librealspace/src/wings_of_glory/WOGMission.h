//
//  WOGMission.h
//  libRealSpace
//
//  Mission de Wings of Glory (strike_commander_re/analysis/wings/README.md § 8, IMPL_WOG_VOL.md).
//
#pragma once
#include "../strike_commander/precomp.h"

// SCMission avec le fichier de mission (WOGMissionParser), le terrain (WOGArea) et l'avion du joueur de Wings of
// Glory. SCMission est une base virtuelle, comme pour PSMission : R4WOGMission la partage avec R4Mission.
class WOGMission : public virtual SCMission {
public:
    // nom d'objet de l'avion du joueur dans les fichiers de mission
    static const char *PLAYER_PLANE_MARK;
    // avion d'une mission lancée sans OP2MISN.IFF (149E4h de GLORY.EXE)
    static const char *DEFAULT_PLAYER_PLANE;

    WOGMission();
    WOGMission(std::string missionName, std::unordered_map<std::string, RSEntity *> *objCache);
    void loadMission() override;
    void createAiPlane(SCMissionActors *actor) override;
    // objets de Wings of Glory (WOGEntity)
    RSEntity *createEntity() override;
    // l'avion d'un objet : WOGPlane, le modèle de vol d'EGLORY.EXE
    SCPlane *createPlane(MISN_PART *part);
    // la musique du vol de GLORY.EXE n'est pas lue : pas de musique (SCMission prend la banque 2 de RSMixer, la
    // musique de combat de Strike Commander, absente des fichiers de Wings of Glory)
    void startMusic() override;

protected:
    void onMusicUpdate() override;

public:
    // PLCH → l'avion du joueur (bits 760 à 766 du déroulement, ou CAMEL) ; tout autre nom est rendu tel quel
    static std::string playerPlaneName(const std::string &name);
    // le fichier du cockpit d'un avion du joueur (PUP → PUPCKPT…) ; vide pour un autre avion
    static std::string cockpitName(const std::string &plane);
};
