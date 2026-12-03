//
//  WOGPlane.h
//  libRealSpace
//
//  Modèle de vol de Wings of Glory, lu dans EGLORY.EXE (strike_commander_re/analysis/wings/IMPL_WOG_PHYSIQUE.md).
//
#pragma once
#include "../strike_commander/precomp.h"
#include "../strike_commander/SCJetpPlane.h"
#include "WOGEntity.h"

// SCJetpPlane avec les forces, les commandes, le contact avec le sol, la casse de structure, le carburant et l'huile
// de Wings of Glory. L'intégration (position, matrice d'orientation, vitesse) et la gravité sont celles de
// SCJetpPlane, comme le servo d'attitude, que les deux jeux partagent.
class WOGPlane : public SCJetpPlane {
public:
    // options de réalisme de GLORY.EXE : octets globaux du programme, pas encore reliés au menu ni à la configuration
    // octet BCC60h : décrochage réaliste (portance nulle au-delà du décrochage, avion du joueur)
    bool option_realistic_stall{ true };
    // octet BCC61h : atterrissage facile (limites du contact avec le sol doublées)
    bool option_easy_landing{ false };
    // octet BCC67h : puissance augmentée de l'avion du joueur (+ 1/2 pour 70 ch, + 1/8 sinon)
    bool option_power_bonus{ false };
    // octet BCC68h : casse de structure (vitesse à ne pas dépasser, facteur de charge)
    bool option_structural_damage{ true };
    // octet BFDD4h : effet gyroscopique sur le tangage
    bool option_gyroscopic{ true };
    // octet BFDD8h : dièdre, lacet induit par le roulis, vrille
    bool option_coupling{ true };
    // octet BFDF4h : couple moteur sur le roulis
    bool option_engine_torque{ true };
    // drapeau 765 du jeu : carburant illimité
    bool option_unlimited_fuel{ false };

    WOGPlane(float LmaxDEF, float LminDEF, float Fmax, float Smax, float ELEVF_CSTE, float ROLLFF_CSTE, float s, float W, float fuel_weight, float Mthrust, float b, float ie_pi_AR, int MIN_LIFT_SPEED, RSArea *area, float x, float y, float z);
    void Simulate() override;

protected:
    // Aero_AoAWithIncidence_75E38 : calage fixe ajouté à l'incidence (add 240h)
    static constexpr float FIXED_INCIDENCE_DEG = 2.25f;

    WOGJDYN *wog_jdyn{ nullptr };
    bool wog_loaded{ false };
    // puissance du moteur (W)
    float power_w{ 0.0f };
    // chunk THRS (chevaux), pour l'option de puissance augmentée
    float horsepower{ 0.0f };
    // huile restante (pleine = champ 3)
    float oil{ 0.0f };

    // gains de dégâts (JDYN_UpdateDamageGains_7714C)
    float wog_gain_engine{ 1.0f };
    float wog_gain_wing{ 1.0f };
    float wog_gain_elevator{ 1.0f };
    float wog_gain_rudder{ 1.0f };
    float wog_gain_aileron{ 1.0f };
    // fuites (par seconde) : carburant en kg, huile en part de la quantité pleine
    float fuel_leak_kg_s{ 0.0f };
    float oil_leak{ 0.0f };

    // ailes et gouvernes cassées (bit 10h de [avion+104h])
    bool structure_broken{ false };
    // décrochage en cours (bit 8 de [avion+104h], posé par Aero_ComputeLiftAndSideForce_75E7C)
    bool stalled{ false };
    // durée de la vrille au décrochage (BEE9Ch), bornée à 1 s
    float spin_timer{ 0.0f };

    void loadFromWOGEntity();
    bool isPlayer();
    float throttleFraction();
    float componentHealth(const char *const *names, size_t count, bool &found);
    bool componentDamaged(const char *name);
    bool componentDestroyed(const char *name);
    void updateWOGDamageGains();
    void breakStructure();
    void checkStructure();
    bool groundContactAllowed();
    bool landableGround();
    void burnFuelAndOil(float dt);
    void limitAIStick();
    float signedTenths(float tenths);

    void computeLift() override;
    void computeDrag() override;
    void computeThrust() override;
    void processInput() override;
    void checkStatus() override;
};
