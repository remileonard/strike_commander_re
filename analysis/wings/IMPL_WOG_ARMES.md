# Wings of Glory : tir des armes dans libRealSpace

Source : `EGLORY.EXE` (version anglaise de `GLORY.EXE`), lu au désassembleur sans base IDA. Aucune fonction n'est
encore nommée ; voici les noms proposés :

| Nom proposé | Rôle |
|---|---|
| `WeaponSystem_Construct_41C58` | constructeur du système d'armes : constantes de l'enrayage, 2 mitrailleuses |
| `WeaponSystem_LoadStations_41DF0` | choisit la liste (`WPNS`, `WPNG`, `WPNB`) et crée un poste par entrée |
| `WeaponSystem_PlaceStations_42314` | pose le poste i sur le point d'emport i |
| `WeaponSystem_LoadHardpoint_41B2C` | capacité du point d'emport selon son type |
| `WeaponSystem_LaunchFromStation_429C0` | tir : mitrailleuses, fusées ; bombes par `WeaponSystem_DropBomb_4145C` |
| `WeaponSystem_Tick_43058` | messages de munitions, détente, enrayage et refroidissement |

## 1. Chargement

Le chunk `TYPE` de la mission (un octet, rangé à l'adresse AEBA0h par le chargeur de mission) choisit la liste :

| `TYPE` | Liste | Contenu |
|---|---|---|
| 0 | `WPNS` | mitrailleuses seules |
| 1 | `WPNG` | mitrailleuses et bombes de 20 livres (attaque au sol) |
| 2 | `WPNB` | mitrailleuses et fusées Prieur (ballons) |

Sans la liste demandée, le code prend `WPNS`. Une valeur au-delà de 2 compte pour 0.

L'entrée i de la liste va sur le point d'emport i de `HPTS` (`WeaponSystem_PlaceStations_42314`). La capacité dépend du
type du point (octet 1 de chaque entrée de 13 octets de `HPTS`) :

| Type du point | Arme admise | Capacité |
|---|---|---|
| 0 | mitrailleuse (`8MM`, `LEWIS`) | tout le nombre de la liste |
| 2 | bombe (`20LB`) | 1 |
| 4 | fusée (`PRIEUR`) | 6 |

Une arme posée sur un point qui ne l'accepte pas n'est pas chargée. C'est le cas d'`ENGFIRE`, dernière entrée de toutes
les listes, sur un point de type 5.

Ce que reçoivent les 5 avions du joueur :

| Avion | `TYPE` | Liste | Point d'emport | Type du point | Arme | Nombre chargé |
|---|---|---|---|---|---|---|
| PUP | 0 | `WPNS` | 0 | 0 | `8MM` | 250 |
| PUP | 0 | `WPNS` | 7 | 5 | `ENGFIRE` | 0 (refusé) |
| PUP | 1 | `WPNG` | 0 | 0 | `8MM` | 250 |
| PUP | 1 | `WPNG` | 2 | 2 | `20LB` | 1 |
| PUP | 1 | `WPNG` | 3 | 2 | `20LB` | 1 |
| PUP | 1 | `WPNG` | 4 | 2 | `20LB` | 1 |
| PUP | 1 | `WPNG` | 5 | 2 | `20LB` | 1 |
| PUP | 1 | `WPNG` | 7 | 5 | `ENGFIRE` | 0 (refusé) |
| PUP | 2 | `WPNB` | 0 | 0 | `8MM` | 250 |
| PUP | 2 | `WPNB` | 1 | 4 | `PRIEUR` | 4 |
| PUP | 2 | `WPNB` | 6 | 4 | `PRIEUR` | 4 |
| PUP | 2 | `WPNB` | 7 | 5 | `ENGFIRE` | 0 (refusé) |
| CAMEL | 0 | `WPNS` | 0 | 0 | `8MM` | 250 |
| CAMEL | 0 | `WPNS` | 1 | 0 | `8MM` | 250 |
| CAMEL | 0 | `WPNS` | 8 | 5 | `ENGFIRE` | 0 (refusé) |
| CAMEL | 1 | `WPNG` | 0 | 0 | `8MM` | 250 |
| CAMEL | 1 | `WPNG` | 1 | 0 | `8MM` | 250 |
| CAMEL | 1 | `WPNG` | 3 | 2 | `20LB` | 1 |
| CAMEL | 1 | `WPNG` | 4 | 2 | `20LB` | 1 |
| CAMEL | 1 | `WPNG` | 5 | 2 | `20LB` | 1 |
| CAMEL | 1 | `WPNG` | 6 | 2 | `20LB` | 1 |
| CAMEL | 1 | `WPNG` | 8 | 5 | `ENGFIRE` | 0 (refusé) |
| CAMEL | 2 | `WPNB` | 0 | 0 | `8MM` | 250 |
| CAMEL | 2 | `WPNB` | 1 | 0 | `8MM` | 250 |
| CAMEL | 2 | `WPNB` | 2 | 4 | `PRIEUR` | 4 |
| CAMEL | 2 | `WPNB` | 7 | 4 | `PRIEUR` | 4 |
| CAMEL | 2 | `WPNB` | 8 | 5 | `ENGFIRE` | 0 (refusé) |
| SE5A | 0 | `WPNS` | 0 | 0 | `8MM` | 250 |
| SE5A | 0 | `WPNS` | 1 | 0 | `LEWIS` | 250 |
| SE5A | 0 | `WPNS` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| SE5A | 1 | `WPNG` | 0 | 0 | `8MM` | 250 |
| SE5A | 1 | `WPNG` | 1 | 0 | `LEWIS` | 250 |
| SE5A | 1 | `WPNG` | 2 | 2 | `20LB` | 1 |
| SE5A | 1 | `WPNG` | 3 | 2 | `20LB` | 1 |
| SE5A | 1 | `WPNG` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| SE5A | 2 | `WPNB` | 0 | 0 | `8MM` | 250 |
| SE5A | 2 | `WPNB` | 1 | 0 | `LEWIS` | 250 |
| SE5A | 2 | `WPNB` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| SPADXIII | 0 | `WPNS` | 0 | 0 | `8MM` | 250 |
| SPADXIII | 0 | `WPNS` | 1 | 0 | `8MM` | 250 |
| SPADXIII | 0 | `WPNS` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| SPADXIII | 1 | `WPNG` | 0 | 0 | `8MM` | 250 |
| SPADXIII | 1 | `WPNG` | 1 | 0 | `8MM` | 250 |
| SPADXIII | 1 | `WPNG` | 2 | 2 | `20LB` | 1 |
| SPADXIII | 1 | `WPNG` | 3 | 2 | `20LB` | 1 |
| SPADXIII | 1 | `WPNG` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| SPADXIII | 2 | `WPNB` | 0 | 0 | `8MM` | 250 |
| SPADXIII | 2 | `WPNB` | 1 | 0 | `8MM` | 250 |
| SPADXIII | 2 | `WPNB` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| FOKKDR1 | 0 | `WPNS` | 0 | 0 | `8MM` | 250 |
| FOKKDR1 | 0 | `WPNS` | 1 | 0 | `8MM` | 250 |
| FOKKDR1 | 0 | `WPNS` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| FOKKDR1 | 1 | `WPNG` | 0 | 0 | `8MM` | 250 |
| FOKKDR1 | 1 | `WPNG` | 1 | 0 | `8MM` | 250 |
| FOKKDR1 | 1 | `WPNG` | 2 | 2 | `20LB` | 1 |
| FOKKDR1 | 1 | `WPNG` | 3 | 2 | `20LB` | 1 |
| FOKKDR1 | 1 | `WPNG` | 4 | 5 | `ENGFIRE` | 0 (refusé) |
| FOKKDR1 | 2 | `WPNB` | 0 | 0 | `8MM` | 250 |
| FOKKDR1 | 2 | `WPNB` | 1 | 0 | `8MM` | 250 |
| FOKKDR1 | 2 | `WPNB` | 4 | 5 | `ENGFIRE` | 0 (refusé) |

## 2. Armes

| Objet | Classe d'objet | Numéro d'arme (`WDAT`) | Classe de lancement (`WDAT`) | Intervalle de tir (`WDAT`) |
|---|---|---|---|---|
| `8MM` (« Spandau Gun » sur le `fokkdr1`, sinon « Vickers Gun ») | `TRCR` | 12 | 13 | 25/256 s |
| `LEWIS` (« Lewis Gun ») | `TRCR` | 14 | 13 | 25/256 s |
| `PRIEUR` | `MISS` | 13 | 8 | — |
| `20LB` | `BOMB` | 6 | 9 | — |

`RSEntity` lit déjà ces objets. La vitesse initiale de la balle est celle du `TRCR` : 750 m/s pour `8MM`.

## 3. Tir (`WeaponSystem_LaunchFromStation_429C0`)

**Mitrailleuses (classe 13) :**
- une balle par point d'emport de type 0 qui porte la même arme : les 2 canons synchronisés d'un Camel tirent ensemble ;
  la Lewis du SE5a tire seule ;
- seulement si la minuterie est à 0, puis la minuterie repart de l'intervalle de `WDAT` ;
- seulement s'il y a moins de 190 projectiles en vol (`cmp [BCDF0h], 0BEh`) ;
- pour l'IA seulement : seulement si ses balles en vol sont moins nombreuses qu'un nombre au hasard divisé par 500
  (`rand ÷ 500`, compteur AEB04h) ;
- chaque coup retire une munition, sauf avec les munitions illimitées (le code en retire `[arme+0B0h]`, valeur dont
  la source n'est pas lue ; prise à 1).

**Fusées (classe 8) :** une fusée du poste le plus chargé ; minuterie ; moins de 170 projectiles en vol ; fusées en vol
du même camp (joueur : compteur AEB00h ; autres : AEAFCh) inférieures à un nombre au hasard divisé par 1000.

**Bombes (classe 9) :** une bombe du poste le plus chargé ; minuterie.

## 4. Enrayage (`WeaponSystem_Tick_43058`)

Avion du joueur, sous une option (octet BCC66h). Chaque type de mitrailleuse (canons synchronisés, Lewis) a une chaleur :

- départ à 1, plafond à 95 (constructeur : `mov dword ptr [esi+80h], 100h` / `[esi+8Ch], 5F00h`) ;
- à chaque salve : enrayage si un nombre au hasard de 0 à 99 est inférieur à la chaleur (« GUNS JAMMED »,
  « LEWIS GUN JAMMED »), puis la chaleur monte de 84/256 (`[esi+84h], 54h`) ;
- à chaque tic sans détente, ou détente sur une arme enrayée : les deux chaleurs baissent de 12/256 (`[esi+88h], 0Ch`) ;
  revenue à 1, l'arme se débloque (« GUN JAM CLEARED », « LEWIS GUN JAM CLEARED »).

## 5. Ce qui est porté, et les écarts

| Élément | Où |
|---|---|
| lecture de `WPNG` et `WPNB` | `WOGEntity::parseREAL_OBJT_JETP_WEAP` (copie de celle de `RSEntity`, plus 2 chunks) |
| choix de la liste | `WOGMissionParser::readLoadoutType` (chunk `TYPE`), `WOGEntity::selectLoadout` appelée par `WOGMission::createPlane` |
| postes et capacités | `WOGPlane::InitLoadout`, `WOGPlane::loadStation` |
| tir et plafonds | `WOGPlane::Shoot`, `ShootDirect`, `fireWOG`, `fullestStation`, `countProjectiles`, `launchWOG` |
| enrayage | `WOGPlane::testGunJam`, `WOGPlane::coolGuns` (appelée par `WOGPlane::Simulate`) ; option `option_gun_jam` (activée) |
| munitions illimitées | `SCPlane::infinite_ammo`, déjà dans libRealSpace |

Écarts :
- **Refroidissement :** 1,17 par seconde, multiplié par `dt` (`GUN_COOL_PER_S`). Le code recopié plus bas est antérieur à
  cette écriture : `src/wings_of_glory/WOGPlane.cpp` fait foi.
- **Comptage des projectiles :** les compteurs globaux du jeu sont remplacés par un comptage des projectiles en vol de
  tous les avions de la mission (`weaps_object`).
- **Position et vitesse :** la position de départ suit `PSPlane::launchFromHardpoint`, et la vitesse de la bombe et de la
  fusée suit `SCPlane::launchDirect`. `EGLORY.EXE` multiplie par 15 une matrice avant de poser la balle
  (`mov [ebp-88h], 0F00h`) ; ce rôle n'est pas établi et ce n'est pas porté.
- **Pas encore portés :** la commande qui permute canons synchronisés et Lewis (octet 35 des commandes), et les messages
  à l'écran (seulement dans la console).
- **Dispersion :** aucune n'est ajoutée à la balle (Strike Commander : 0,4° dans `SCPlane::launchDirect`). Les champs de
  dispersion du `TRCR` ne sont pas lus dans `EGLORY.EXE`.

## 6. Fichiers

| Fichier | Nature |
|---|---|
| `realspace/RSEntity.h` | `parseREAL_OBJT_JETP_WEAP` rendue virtuelle |
| `wings_of_glory/WOGEntity.h`, `.cpp` | listes `WPNS`, `WPNG`, `WPNB`, `selectLoadout` |
| `wings_of_glory/WOGMissionParser.h`, `.cpp` | `readLoadoutType` |
| `wings_of_glory/WOGMission.h`, `.cpp` | `loadout_type`, choix de la liste dans `createPlane` |
| `wings_of_glory/WOGPlane.h`, `.cpp` | chargement, tir, enrayage |

Compilé avec la bibliothèque et `neowog_r4`. Pas d'essai, comme demandé.

## 7. Code

### `realspace/RSEntity.h`

```cpp
    virtual void parseREAL_OBJT_JETP_WEAP(uint8_t *data, size_t size);
```

### `wings_of_glory/WOGEntity.h`

```cpp
//
//  WOGEntity.h
//  libRealSpace
//
//  Objet de Wings of Glory : chunks JDYN (98 octets, 31 champs) et THRS (puissance en chevaux) de FORM DYNM, lus
//  comme le fait EGLORY.EXE (strike_commander_re/analysis/wings/IMPL_WOG_PHYSIQUE.md).
//
#pragma once
#include "../strike_commander/precomp.h"

// Chunk JDYN d'un avion de Wings of Glory, converti à la lecture en unités réelles (degrés, mètres, secondes, kg).
// Les numéros sont l'ordre des champs dans le chunk ; la lecture est JDYN_ReadChunkFields_7A24C (EGLORY.EXE).
struct WOGJDYN {
    // 1 : carburant (kg)
    float fuel_kg{ 0.0f };
    // 2 : consommation à pleine manette (kg/s)
    float fuel_burn_kg_s{ 0.0f };
    // 3 : huile (quantité pleine = 1) ; le moteur s'arrête à 0
    float oil{ 0.0f };
    // 4 : rangé en mémoire par le chargeur ; rôle non établi
    int32_t field4{ 0 };
    // 5 : frottement au sol (N), × 4 si cran ≤ 5, ÷ 2 au-dessus
    float ground_friction_n{ 0.0f };
    // 6 : écart maximal de vitesse de roulis par tic (°/s)
    float roll_rate_step_dps{ 0.0f };
    // 7 : vitesse de roulis maximale (°/s)
    float max_roll_rate_dps{ 0.0f };
    // 8 : incidence de décrochage (°)
    uint8_t stall_alpha_deg{ 0 };
    // 9 : calage d'aile affiché par l'écran de mise au point (« iaoa ») ; le calcul prend 2,25° fixes
    uint8_t wing_incidence_deg{ 0 };
    // 10 : vitesse verticale maximale au contact du sol (m/s)
    float ground_max_sink_ms{ 0.0f };
    // 11 : vitesse horizontale maximale au contact du sol (m/s)
    float ground_max_speed_ms{ 0.0f };
    // 12 : inclinaison maximale au sol (°)
    uint8_t ground_max_bank_deg{ 0 };
    // 13 : assiette à cabrer maximale au sol (°)
    uint8_t ground_max_nose_up_deg{ 0 };
    // 14 : assiette à piquer maximale au sol (°)
    uint8_t ground_max_nose_down_deg{ 0 };
    // 15 : vitesse de référence du roulis (m/s)
    float roll_reference_speed_ms{ 0.0f };
    // 16 : coefficient de traînée d'incidence (lu × 2,5)
    float incidence_drag_k{ 0.0f };
    // 17 : portance à incidence nulle
    float lift_at_zero{ 0.0f };
    // 18 : pente de portance (par degré)
    float lift_slope{ 0.0f };
    // 19 : incidence maximale commandée au manche (°)
    uint8_t max_alpha_command_deg{ 0 };
    // 20 : dérapage maximal commandé au palonnier (°)
    uint8_t max_beta_command_deg{ 0 };
    // 21 : facteur de charge maximal (G)
    uint8_t max_g{ 0 };
    // 22 : couple moteur, marge de roulis × manette (°/s)
    float torque_roll_margin{ 0.0f };
    // 23 : couple moteur, roulis × manette (°/s)
    float torque_roll{ 0.0f };
    // 24 : effet gyroscopique ajouté au tangage
    float gyroscopic{ 0.0f };
    // 25 : lacet induit par la vitesse de roulis, et terme de vrille
    float roll_yaw_coupling{ 0.0f };
    // 26 : roulis induit par la vitesse latérale (dièdre)
    float dihedral{ 0.0f };
    // 27 : assiette visée au sol à basse vitesse (°)
    float ground_attitude_deg{ 0.0f };
    // 28 : vitesse sous laquelle l'assiette au sol s'applique (m/s)
    float ground_attitude_speed_ms{ 0.0f };
    // 29 : rangé en mémoire par le chargeur ; rôle non établi
    float field29{ 0.0f };
    // 30 : vitesse à ne jamais dépasser (m/s)
    float never_exceed_speed_ms{ 0.0f };
    // 31 : vitesse de l'IA (m/s) : la manœuvre QuickTurn vise cette vitesse + 5 (× 3 pour un pilote d'habileté > 16),
    // le vol sur trajet (77F94) avance à cette vitesse + 5, et une manœuvre de reprise (85208) prend la main en dessous
    uint16_t ai_speed_ms{ 0 };
};

class WOGEntity : public RSEntity {
public:
    // taille du chunk JDYN de Wings of Glory
    static const size_t JDYN_SIZE = 98;

    WOGJDYN *wog_jdyn{ nullptr };
    // chunk THRS : puissance du moteur (chevaux)
    float horsepower{ 0.0f };

    // chargements de FORM WEAP (WeaponSystem_LoadStations_41DF0 d'EGLORY.EXE) : WPNS (mitrailleuses seules), WPNG
    // (bombes, attaque au sol), WPNB (fusées Prieur, ballons) ; même format que WPNS de Strike Commander
    std::vector<WEAPS *> weaps_standard;
    std::vector<WEAPS *> weaps_ground;
    std::vector<WEAPS *> weaps_balloon;

    ~WOGEntity();
    // TYPE de la mission : 0 → WPNS, 1 → WPNG (bombes), 2 → WPNB (fusées) ; WPNS si la liste demandée manque. Remplace weaps, lu par
    // InitLoadout.
    void selectLoadout(uint8_t missionType);

protected:
    void parseREAL_OBJT_JETP_WEAP(uint8_t *data, size_t size) override;
    void parseWPNG(uint8_t *data, size_t size);
    void parseWPNB(uint8_t *data, size_t size);
    void parseREAL_OBJT_JETP_DYNM_THRS(uint8_t *data, size_t size) override;
    void parseREAL_OBJT_JETP_DYNM_JDYN(uint8_t *data, size_t size) override;
};
```

### `wings_of_glory/WOGEntity.cpp`

```cpp
//
//  WOGEntity.cpp
//  libRealSpace
//
//  Lecture des chunks JDYN et THRS de Wings of Glory (strike_commander_re/analysis/wings/IMPL_WOG_PHYSIQUE.md).
//
#include "WOGEntity.h"

namespace {
// valeurs par défaut des champs IA de Strike Commander (PlayerComponent_ResetVisualStateDefaults_A5620) : les champs
// de l'IA de GLORY.EXE ne sont pas lus, SCAIBrain les prend dans la structure JDYN de Strike Commander
const int16_t STRIKE_AI_SPEED_MAX = 500;
const int16_t STRIKE_AI_SPEED_MIN = 100;
const int16_t STRIKE_AI_SPEED_CRUISE = 231;
const float STRIKE_AI_ENGAGE_RANGE = 11005.0f;
const uint8_t STRIKE_AI_UNKNOWN_8A = 3;
const uint8_t STRIKE_AI_DECISION_WEIGHT = 2;
// TYPE de la mission (octet AEBA0h d'EGLORY.EXE, chunk TYPE lu par le chargeur de mission)
const uint8_t LOADOUT_GROUND = 1;
const uint8_t LOADOUT_BALLOON = 2;
// champ 16 : FixMul(valeur, 280h) à la lecture
const float INCIDENCE_DRAG_SCALE = 2.5f;
} // namespace

WOGEntity::~WOGEntity() {
    delete this->wog_jdyn;
}

// THRS de 4 octets : puissance en chevaux (24.8). Aero_PropellerThrust_75C2C en fait des watts.
void WOGEntity::parseREAL_OBJT_JETP_DYNM_THRS(uint8_t *data, size_t size) {
    if (size != 4) {
        RSEntity::parseREAL_OBJT_JETP_DYNM_THRS(data, size);
        return;
    }
    ByteStream bs(data, size);
    this->horsepower = bs.ReadFixedFloatLE();
}

// JDYN_ReadChunkFields_7A24C : 31 champs, little-endian. Les champs 1 à 4 sont des entiers décalés de 8 bits
// (shl 8) à la lecture : la valeur réelle est le mot ÷ 256. Les autres i32 sont du 24.8 (÷ 256).
void WOGEntity::parseREAL_OBJT_JETP_DYNM_JDYN(uint8_t *data, size_t size) {
    if (size != JDYN_SIZE) {
        RSEntity::parseREAL_OBJT_JETP_DYNM_JDYN(data, size);
        return;
    }
    ByteStream bs(data, size);
    WOGJDYN *dyn = new WOGJDYN();
    dyn->fuel_kg = bs.ReadInt32LE() / 256.0f;
    dyn->fuel_burn_kg_s = bs.ReadInt32LE() / 256.0f;
    dyn->oil = bs.ReadInt32LE() / 256.0f;
    dyn->field4 = bs.ReadInt32LE();
    // le code fait (valeur 24.8) shl 8 : le mot du fichier est la force en newtons
    dyn->ground_friction_n = (float)bs.ReadInt32LE();
    dyn->roll_rate_step_dps = bs.ReadFixedFloatLE();
    dyn->max_roll_rate_dps = bs.ReadFixedFloatLE();
    dyn->stall_alpha_deg = bs.ReadByte();
    dyn->wing_incidence_deg = bs.ReadByte();
    dyn->ground_max_sink_ms = bs.ReadFixedFloatLE();
    dyn->ground_max_speed_ms = bs.ReadFixedFloatLE();
    dyn->ground_max_bank_deg = bs.ReadByte();
    dyn->ground_max_nose_up_deg = bs.ReadByte();
    dyn->ground_max_nose_down_deg = bs.ReadByte();
    dyn->roll_reference_speed_ms = bs.ReadFixedFloatLE();
    dyn->incidence_drag_k = bs.ReadFixedFloatLE() * INCIDENCE_DRAG_SCALE;
    dyn->lift_at_zero = bs.ReadFixedFloatLE();
    dyn->lift_slope = bs.ReadFixedFloatLE();
    dyn->max_alpha_command_deg = bs.ReadByte();
    dyn->max_beta_command_deg = bs.ReadByte();
    dyn->max_g = bs.ReadByte();
    dyn->torque_roll_margin = bs.ReadFixedFloatLE();
    dyn->torque_roll = bs.ReadFixedFloatLE();
    dyn->gyroscopic = bs.ReadFixedFloatLE();
    dyn->roll_yaw_coupling = bs.ReadFixedFloatLE();
    dyn->dihedral = bs.ReadFixedFloatLE();
    dyn->ground_attitude_deg = bs.ReadFixedFloatLE();
    dyn->ground_attitude_speed_ms = bs.ReadFixedFloatLE();
    dyn->field29 = bs.ReadFixedFloatLE();
    dyn->never_exceed_speed_ms = bs.ReadFixedFloatLE();
    dyn->ai_speed_ms = bs.ReadUShort();
    delete this->wog_jdyn;
    this->wog_jdyn = dyn;

    // structure JDYN de Strike Commander, lue par SCCockpit (facteur de charge, carburant) et SCAIBrain : les
    // champs qui ont le même rôle dans les deux jeux, et les valeurs par défaut de Strike pour l'IA
    JDYN *strike = new JDYN();
    strike->fuel_capacity = (uint32_t)dyn->fuel_kg;
    strike->rate_limit_dps = dyn->roll_rate_step_dps;
    strike->max_turn_rate_dps = dyn->max_roll_rate_dps;
    strike->stall_alpha_deg = dyn->stall_alpha_deg;
    strike->wing_incidence_deg = dyn->wing_incidence_deg;
    strike->control_speed_ms = dyn->roll_reference_speed_ms;
    strike->induced_drag_k = dyn->incidence_drag_k;
    strike->lift_gain = dyn->lift_slope;
    strike->pitch_stick_gain = dyn->max_alpha_command_deg;
    strike->yaw_authority = dyn->max_beta_command_deg;
    strike->max_g = dyn->max_g;
    strike->ai_speed_max = STRIKE_AI_SPEED_MAX;
    strike->ai_speed_min = STRIKE_AI_SPEED_MIN;
    strike->ai_speed_cruise = STRIKE_AI_SPEED_CRUISE;
    strike->ai_engage_range = STRIKE_AI_ENGAGE_RANGE;
    strike->ai_unknown_8a = STRIKE_AI_UNKNOWN_8A;
    strike->ai_decision_weight = STRIKE_AI_DECISION_WEIGHT;
    this->jdyn = strike;
}

// copie de RSEntity::parseREAL_OBJT_JETP_WEAP, avec WPNG et WPNB
void WOGEntity::parseREAL_OBJT_JETP_WEAP(uint8_t *data, size_t size) {
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["INFO"] = std::bind(&WOGEntity::parseREAL_OBJT_JETP_WEAP_INFO, this, std::placeholders::_1, std::placeholders::_2);
    handlers["DCOY"] = std::bind(&WOGEntity::parseREAL_OBJT_JETP_WEAP_DCOY, this, std::placeholders::_1, std::placeholders::_2);
    handlers["WPNS"] = std::bind(&WOGEntity::parseREAL_OBJT_JETP_WEAP_WPNS, this, std::placeholders::_1, std::placeholders::_2);
    handlers["WPNG"] = std::bind(&WOGEntity::parseWPNG, this, std::placeholders::_1, std::placeholders::_2);
    handlers["WPNB"] = std::bind(&WOGEntity::parseWPNB, this, std::placeholders::_1, std::placeholders::_2);
    handlers["HPTS"] = std::bind(&WOGEntity::parseREAL_OBJT_JETP_WEAP_HPTS, this, std::placeholders::_1, std::placeholders::_2);
    handlers["DAMG"] = std::bind(&WOGEntity::parseREAL_OBJT_JETP_WEAP_DAMG, this, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
    this->weaps_standard = this->weaps;
}

// WPNG (bombes) : même lecture que WPNS (RSEntity::parseREAL_OBJT_JETP_WEAP_WPNS), rangée à part
void WOGEntity::parseWPNG(uint8_t *data, size_t size) {
    std::vector<WEAPS *> saved = this->weaps;
    this->weaps.clear();
    this->parseREAL_OBJT_JETP_WEAP_WPNS(data, size);
    this->weaps_ground = this->weaps;
    this->weaps = saved;
}

// WPNB (fusées) : même lecture que WPNS, rangée à part
void WOGEntity::parseWPNB(uint8_t *data, size_t size) {
    std::vector<WEAPS *> saved = this->weaps;
    this->weaps.clear();
    this->parseREAL_OBJT_JETP_WEAP_WPNS(data, size);
    this->weaps_balloon = this->weaps;
    this->weaps = saved;
}

void WOGEntity::selectLoadout(uint8_t missionType) {
    if (missionType == LOADOUT_GROUND && !this->weaps_ground.empty()) {
        this->weaps = this->weaps_ground;
        return;
    }
    if (missionType == LOADOUT_BALLOON && !this->weaps_balloon.empty()) {
        this->weaps = this->weaps_balloon;
        return;
    }
    if (!this->weaps_standard.empty()) {
        this->weaps = this->weaps_standard;
    }
}
```

### `wings_of_glory/WOGMissionParser.h`

```cpp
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
// et B. Le chunk HOME, nouveau, n'est pas lu (rôle non établi). Le chunk TYPE (un octet) choisit le chargement des
// avions : readLoadoutType.
class WOGMissionParser : public RSMission {
public:
    // octet du chunk TYPE de FORM MISN (chargeur de mission d'EGLORY.EXE, mov byte ptr [0AEBA0h], al) ; 0 sans chunk ou
    // au-delà de 2
    static uint8_t readLoadoutType(uint8_t *data, size_t size);

protected:
    void parseMISN_AREA(uint8_t *data, size_t size) override;
};
```

### `wings_of_glory/WOGMissionParser.cpp`

```cpp
//
//  WOGMissionParser.cpp
//  libRealSpace
//
//  Fichier de mission de Wings of Glory (strike_commander_re/analysis/wings/README.md § 8.7 et 8.8, IMPL_WOG_VOL.md).
//
#include "../strike_commander/precomp.h"
#include "WOGMissionParser.h"
#include <cmath>

// Test de la forme P (méthode +8 de la zone, 10B2Ch) : la boîte de la forme B, puis le point dans le polygone par
// comptage des côtés croisés (impair = dedans).
bool WOGPolygonArea::contains(const Vector3D &point) const {
    if (point.y < this->position.y || point.y > this->position.y + this->height) {
        return false;
    }
    if (point.x < this->position.x - this->west || point.x > this->position.x + this->east) {
        return false;
    }
    if (point.z < this->position.z - this->north || point.z > this->position.z + this->south) {
        return false;
    }
    bool inside = false;
    size_t count = this->points.size();
    for (size_t i = 0, j = count - 1; i < count; j = i++) {
        const Vector3D &a = this->points[i];
        const Vector3D &b = this->points[j];
        if ((a.z > point.z) != (b.z > point.z)) {
            float crossing = a.x + (point.z - a.z) * (b.x - a.x) / (b.z - a.z);
            if (point.x < crossing) {
                inside = !inside;
            }
        }
    }
    return inside;
}

// Mission_ReadAreas (14208h) et Area_ReadCommon (13FE4h) de GLORY.EXE : forme (1 octet), nom de 32 octets, point de
// référence (3 int32 24.8), puis selon la forme : S 1 int32 (49 octets), C 2 int32 (53), B 5 int32 (65), P 5 int32,
// un mot n et n × 2 int32 (67 + 8 × n). Une autre lettre arrête le jeu (erreur 900Fh) ; ici la lecture s'arrête.
// Le jeu français lit FARE avant AREA ; les deux chunks ne diffèrent que par les noms des zones.
void WOGMissionParser::parseMISN_AREA(uint8_t *data, size_t size) {
    size_t offset = 0;
    int cpt = 0;
    while (offset < size) {
        unsigned char shape = data[offset];
        size_t length = 0;
        if (shape == 'S') {
            length = 49;
        } else if (shape == 'C') {
            length = 53;
        } else if (shape == 'B') {
            length = 65;
        } else if (shape == 'P' && offset + 67 <= size) {
            uint16_t count = (uint16_t)(data[offset + 65] | (data[offset + 66] << 8));
            length = 67 + 8 * (size_t)count;
        }
        if (length == 0 || offset + length > size) {
            printf("WOGMission: zone de forme %c illisible a l'octet %zu\n", shape, offset);
            break;
        }
        ByteStream stream(data + offset, length);
        AREA *area = nullptr;
        WOGPolygonArea *polygon = nullptr;
        if (shape == 'P') {
            polygon = new WOGPolygonArea();
            area = polygon;
        } else {
            area = new AREA();
        }
        area->id = ++cpt;
        area->AreaType = stream.ReadByte();
        for (int k = 0; k < 32; k++) {
            area->AreaName[k] = stream.ReadByte();
        }
        area->AreaName[32] = '\0';
        for (int k = 0; k < 32 && area->AreaName[k] != '\0'; k++) {
            area->AreaName[k] = (char)toupper((unsigned char)area->AreaName[k]);
        }
        float c0 = stream.ReadFixedFloatLE();
        float c1 = stream.ReadFixedFloatLE();
        float c2 = stream.ReadFixedFloatLE();
        area->position.x = c0 * BLOCK_COORD_SCALE;
        area->position.z = -c1 * BLOCK_COORD_SCALE;
        area->position.y = c2 * HEIGH_MAP_SCALE;
        if (shape == 'S') {
            area->radius = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->AreaWidth = (unsigned int)area->radius;
            area->AreaHeight = area->AreaWidth;
        } else if (shape == 'C') {
            area->height = stream.ReadFixedFloatLE() * HEIGH_MAP_SCALE;
            area->radius = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->AreaWidth = (unsigned int)area->height;
            area->AreaHeight = (unsigned int)area->radius;
        } else {
            area->east = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->west = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->north = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->south = stream.ReadFixedFloatLE() * BLOCK_COORD_SCALE;
            area->height = stream.ReadFixedFloatLE() * HEIGH_MAP_SCALE;
            area->AreaWidth = (unsigned int)area->east;
            area->AreaHeight = (unsigned int)area->south;
        }
        if (polygon != nullptr) {
            uint16_t count = stream.ReadUShort();
            for (uint16_t k = 0; k < count; k++) {
                float p0 = stream.ReadFixedFloatLE();
                float p1 = stream.ReadFixedFloatLE();
                Vector3D point = {
                    p0 * BLOCK_COORD_SCALE,
                    0.0f,
                    -p1 * BLOCK_COORD_SCALE
                };
                polygon->points.push_back(point);
            }
        }
        this->mission_data.areas.push_back(area);
        offset += length;
    }
}

namespace {
// lecteur du chunk TYPE ; une seule mission est lue à la fois
uint8_t loadout_type_read = 0;
const uint8_t LOADOUT_TYPE_MAX = 2;

void readTYPE(uint8_t *data, size_t size) {
    if (data != nullptr && size >= 1) {
        loadout_type_read = data[0];
    }
}

void readMISN(uint8_t *data, size_t size) {
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["TYPE"] = std::bind(&readTYPE, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
}
} // namespace

uint8_t WOGMissionParser::readLoadoutType(uint8_t *data, size_t size) {
    loadout_type_read = 0;
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["MISN"] = std::bind(&readMISN, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
    // chargeur de mission : cmp al, 2 / jbe → sinon 0
    if (loadout_type_read > LOADOUT_TYPE_MAX) {
        return 0;
    }
    return loadout_type_read;
}
```

### `wings_of_glory/WOGPlane.h`

```cpp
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

    // octet BCC66h : enrayage des mitrailleuses (avion du joueur) ; les munitions illimitées (octet BCC63h) sont
    // SCPlane::infinite_ammo
    bool option_gun_jam{ true };

    WOGPlane(float LmaxDEF, float LminDEF, float Fmax, float Smax, float ELEVF_CSTE, float ROLLFF_CSTE, float s, float W, float fuel_weight, float Mthrust, float b, float ie_pi_AR, int MIN_LIFT_SPEED, RSArea *area, float x, float y, float z);
    void Simulate() override;
    // WeaponSystem_LoadStations_41DF0 et la pose des postes (421BC, 41B2C) d'EGLORY.EXE
    void InitLoadout() override;
    void Shoot(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission) override;
    void ShootDirect(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission) override;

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

    // mitrailleuses : 0 = canons synchronisés (masque 2048), 1 = Lewis (masque 8192)
    static const int GUN_KINDS = 2;
    // WeaponSystem_Tick_43058 : chaleur ([système+90h], [système+94h]), enrayage ([système+98h], [système+99h])
    float gun_heat[GUN_KINDS];
    bool gun_jammed[GUN_KINDS];
    // détente tenue pendant ce tic (sinon les mitrailleuses refroidissent)
    bool gun_trigger_held{ false };

    int loadStation(size_t hardpoint, RSEntity::WEAPS *weapon);
    void fireWOG(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission);
    void launchWOG(int hardpoint, SCMissionActors *target, SCMission *mission);
    int fullestStation(uint8_t weaponId);
    int countProjectiles(SCMission *mission, int launchClass, int shooterFilter);
    void testGunJam(int kind);
    void coolGuns(float dt);
    float signedTenths(float tenths);

    void computeLift() override;
    void computeDrag() override;
    void computeThrust() override;
    void processInput() override;
    void checkStatus() override;
};
```

### `wings_of_glory/WOGPlane.cpp` : constantes, constructeur, `Simulate` et fonctions des armes

```cpp
// armes de Wings of Glory : numéro d'arme du chunk WDAT (masque du code = 1 << (numéro − 1))
const uint8_t WEAPON_SYNCHRONIZED_GUN = 12;
const uint8_t WEAPON_LEWIS_GUN = 14;
const uint8_t WEAPON_ROCKET = 13;
const uint8_t WEAPON_BOMB = 6;
// classe de lancement du chunk WDAT ([arme+74h] dans WeaponSystem_LaunchFromStation_429C0)
const uint8_t LAUNCH_ROCKET = 8;
const uint8_t LAUNCH_BOMB = 9;
const uint8_t LAUNCH_GUN = 13;
// type du point d'emport (octet 1 de HPTS) et capacité (fonction 41B2C : mov esi, 6 / mov esi, 1)
const int HARDPOINT_GUN = 0;
const int HARDPOINT_BOMB = 2;
const int HARDPOINT_ROCKET = 4;
const int BOMB_CAPACITY = 1;
const int ROCKET_CAPACITY = 6;
// plafonds de projectiles en vol (cmp [BCDF0h], 0BEh / 0AAh) et tirages (rand ÷ 500, rand ÷ 1000)
const int MAX_PROJECTILES_GUN = 190;
const int MAX_PROJECTILES_ROCKET = 170;
const int AI_GUN_RANDOM_DIVISOR = 500;
const int ROCKET_RANDOM_DIVISOR = 1000;
const int RANDOM_RANGE = 32768;
// enrayage (WeaponSystem_Tick_43058, constructeur 41C58) : chaleur de 1 à 95, + 84/256 par coup, − 12/256 par tic
// sans tir ; enrayage si un nombre au hasard de 0 à 99 est inférieur à la chaleur
const float GUN_HEAT_MIN = 1.0f;
const float GUN_HEAT_MAX = 95.0f;
const float GUN_HEAT_PER_SHOT = 84.0f / 256.0f;
const float GUN_COOL_PER_TICK = 12.0f / 256.0f;
const int JAM_PERCENT = 100;
// vitesse de la balle sans TRCR (valeur de SCPlane::launchDirect pour le canon de Strike Commander)
const float DEFAULT_BULLET_SPEED = 1000.0f;
// filtre de countProjectiles
const int SHOOTER_ANY = 0;
const int SHOOTER_PLAYER = 1;
const int SHOOTER_OTHERS = 2;
WOGPlane::WOGPlane(float LmaxDEF, float LminDEF, float Fmax, float Smax, float ELEVF_CSTE, float ROLLFF_CSTE, float s, float W, float fuel_weight, float Mthrust, float b, float ie_pi_AR, int MIN_LIFT_SPEED, RSArea *area, float x, float y, float z)
    : SCJetpPlane(LmaxDEF, LminDEF, Fmax, Smax, ELEVF_CSTE, ROLLFF_CSTE, s, W, fuel_weight, Mthrust, b, ie_pi_AR, MIN_LIFT_SPEED, area, x, y, z) {
    for (int i = 0; i < GUN_KINDS; i++) {
        this->gun_heat[i] = GUN_HEAT_MIN;
        this->gun_jammed[i] = false;
    }
}

void WOGPlane::Simulate() {
    this->loadFromWOGEntity();
    if (this->wog_loaded) {
        this->updateWOGDamageGains();
    }
    SCJetpPlane::Simulate();
    if (this->wog_loaded) {
        float dt = GameTimer::getInstance().getDeltaTime();
        if (dt <= 0.0f) {
            dt = 1.0f / ORIGINAL_FPS;
        }
        this->burnFuelAndOil(dt);
        this->coolGuns(dt);
    }
}

// Chargement : l'entrée i de la liste (WPNS, WPNG ou WPNB, choisie par WOGMission) va sur le point d'emport i
// (fonction 42314 : un poste par point d'emport, dans l'ordre).
void WOGPlane::InitLoadout() {
    std::vector<HPTS *> &hardpoints = this->object->entity->hpts;
    std::vector<RSEntity::WEAPS *> &weapons = this->object->entity->weaps;
    this->weaps_load.resize(hardpoints.size());
    for (size_t i = 0; i < this->weaps_load.size(); i++) {
        this->weaps_load[i] = nullptr;
    }
    size_t count = (std::min)(weapons.size(), hardpoints.size());
    for (size_t i = 0; i < count; i++) {
        this->loadStation(i, weapons[i]);
    }
    for (size_t i = 0; i < this->weaps_load.size(); i++) {
        if (this->weaps_load[i] != nullptr) {
            printf("WOGPlane: %s point %zu (type %d) : %d %s\n", this->object->member_name.c_str(), i, this->weaps_load[i]->hpts_type, this->weaps_load[i]->nb_weap, this->weaps_load[i]->name.c_str());
        }
    }
}

// fonction 41B2C : capacité selon le type du point d'emport ; une arme que le point n'accepte pas n'est pas chargée
int WOGPlane::loadStation(size_t hardpoint, RSEntity::WEAPS *weapon) {
    if (weapon == nullptr || weapon->objct == nullptr || weapon->objct->wdat == nullptr || weapon->nb_weap <= 0) {
        return 0;
    }
    uint8_t weaponId = weapon->objct->wdat->weapon_id;
    int type = this->object->entity->hpts[hardpoint]->id;
    int capacity = 0;
    if (type == HARDPOINT_GUN && (weaponId == WEAPON_SYNCHRONIZED_GUN || weaponId == WEAPON_LEWIS_GUN)) {
        capacity = weapon->nb_weap;
    } else if (type == HARDPOINT_BOMB && weaponId == WEAPON_BOMB) {
        capacity = BOMB_CAPACITY;
    } else if (type == HARDPOINT_ROCKET && weaponId == WEAPON_ROCKET) {
        capacity = ROCKET_CAPACITY;
    }
    int loaded = (std::min)(weapon->nb_weap, capacity);
    if (loaded <= 0) {
        return 0;
    }
    SCWeaponLoadoutHardPoint *station = new SCWeaponLoadoutHardPoint();
    station->objct = weapon->objct;
    station->nb_weap = loaded;
    station->hpts_type = type;
    station->name = weapon->name;
    station->position = Vector3D((float)this->object->entity->hpts[hardpoint]->x, (float)this->object->entity->hpts[hardpoint]->y, (float)this->object->entity->hpts[hardpoint]->z);
    station->hud_pos.x = 0;
    station->hud_pos.y = 0;
    this->weaps_load[hardpoint] = station;
    return loaded;
}

void WOGPlane::Shoot(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission) {
    this->fireWOG(weapon_hard_point_id, target, mission);
}

void WOGPlane::ShootDirect(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission) {
    this->fireWOG(weapon_hard_point_id, target, mission);
}

// poste le plus chargé portant cette arme ; −1 sinon
int WOGPlane::fullestStation(uint8_t weaponId) {
    int fullest = -1;
    int count = 0;
    for (int i = 0; i < (int)this->weaps_load.size(); i++) {
        SCWeaponLoadoutHardPoint *station = this->weaps_load[i];
        if (station != nullptr && station->objct->wdat->weapon_id == weaponId && station->nb_weap > count) {
            fullest = i;
            count = station->nb_weap;
        }
    }
    return fullest;
}

// projectiles en vol dans la mission (classe de lancement, −1 : toutes), tirés par le joueur, par les autres, ou tous
int WOGPlane::countProjectiles(SCMission *mission, int launchClass, int shooterFilter) {
    int count = 0;
    if (mission == nullptr) {
        return 0;
    }
    for (auto actor : mission->actors) {
        if (actor == nullptr || actor->plane == nullptr) {
            continue;
        }
        bool player = actor->actor_name == "PLAYER";
        if (shooterFilter == SHOOTER_PLAYER && !player) {
            continue;
        }
        if (shooterFilter == SHOOTER_OTHERS && player) {
            continue;
        }
        for (auto projectile : actor->plane->weaps_object) {
            if (projectile == nullptr || !projectile->alive) {
                continue;
            }
            if (launchClass >= 0 && (projectile->obj == nullptr || projectile->obj->wdat == nullptr || projectile->obj->wdat->launch_class != launchClass)) {
                continue;
            }
            count++;
        }
    }
    return count;
}

// WeaponSystem_LaunchFromStation_429C0 : mitrailleuses (classe 13), fusées (8), bombes (9 : branche 4145C)
void WOGPlane::fireWOG(int weapon_hard_point_id, SCMissionActors *target, SCMission *mission) {
    if (weapon_hard_point_id < 0 || (size_t)weapon_hard_point_id >= this->weaps_load.size()) {
        return;
    }
    SCWeaponLoadoutHardPoint *selected = this->weaps_load[weapon_hard_point_id];
    if (selected == nullptr || selected->objct == nullptr || selected->objct->wdat == nullptr) {
        return;
    }
    RSEntity *launcher = selected->objct;
    uint8_t weaponId = launcher->wdat->weapon_id;
    uint8_t launchClass = launcher->wdat->launch_class;
    int slot = this->weaponTimerSlot(launcher);
    bool player = this->isPlayer();
    if (launchClass == LAUNCH_GUN) {
        int kind = weaponId == WEAPON_LEWIS_GUN ? 1 : 0;
        this->gun_firing = true;
        // détente tenue sur une mitrailleuse enrayée : elle refroidit (WeaponSystem_Tick_43058)
        if (this->gun_jammed[kind]) {
            return;
        }
        this->gun_trigger_held = true;
        if (slot < 0 || this->weapon_timers[slot] > 0.0f) {
            return;
        }
        if (countProjectiles(mission, -1, SHOOTER_ANY) >= MAX_PROJECTILES_GUN) {
            return;
        }
        // IA : balles en vol des autres avions < nombre au hasard ÷ 500 (le joueur passe toujours)
        if (!player && countProjectiles(mission, LAUNCH_GUN, SHOOTER_OTHERS) >= (std::rand() % RANDOM_RANGE) / AI_GUN_RANDOM_DIVISOR) {
            return;
        }
        bool fired = false;
        for (int i = 0; i < (int)this->weaps_load.size(); i++) {
            SCWeaponLoadoutHardPoint *station = this->weaps_load[i];
            if (station == nullptr || station->objct->wdat->weapon_id != weaponId || station->hpts_type != HARDPOINT_GUN || station->nb_weap <= 0) {
                continue;
            }
            this->launchWOG(i, target, mission);
            fired = true;
        }
        if (!fired) {
            return;
        }
        if (player && this->option_gun_jam) {
            this->testGunJam(kind);
        }
    } else if (launchClass == LAUNCH_ROCKET) {
        if (slot < 0 || this->weapon_timers[slot] > 0.0f) {
            return;
        }
        if (countProjectiles(mission, -1, SHOOTER_ANY) >= MAX_PROJECTILES_ROCKET) {
            return;
        }
        // fusées en vol du même camp (joueur : AEB00h, autres : AEAFCh) < nombre au hasard ÷ 1000
        int shooters = player ? SHOOTER_PLAYER : SHOOTER_OTHERS;
        if (countProjectiles(mission, LAUNCH_ROCKET, shooters) >= (std::rand() % RANDOM_RANGE) / ROCKET_RANDOM_DIVISOR) {
            return;
        }
        int fullest = this->fullestStation(weaponId);
        if (fullest < 0) {
            return;
        }
        this->launchWOG(fullest, nullptr, mission);
    } else if (launchClass == LAUNCH_BOMB) {
        if (slot < 0 || this->weapon_timers[slot] > 0.0f) {
            return;
        }
        int fullest = this->fullestStation(weaponId);
        if (fullest < 0) {
            return;
        }
        this->launchWOG(fullest, target, mission);
    } else {
        return;
    }
    this->weapon_timers[slot] += (std::max)(launcher->wdat->fire_interval, ORIGINAL_FRAME_SECONDS);
}

// Un projectile depuis le point d'emport : position du point tournée par l'orientation de l'avion (comme
// PSPlane::launchFromHardpoint) ; balle : vitesse de l'avion + nez × vitesse initiale du TRCR ; bombe et fusée : comme
// la MK-82 et le panier LAU-3 de SCPlane::launchDirect.
void WOGPlane::launchWOG(int hardpoint, SCMissionActors *target, SCMission *mission) {
    SCWeaponLoadoutHardPoint *station = this->weaps_load[hardpoint];
    RSEntity *weaponObject = station->objct;
    SCSimulatedObject *projectile = nullptr;
    Vector3D velocity;
    uint8_t launchClass = weaponObject->wdat->launch_class;
    if (launchClass == LAUNCH_GUN) {
        projectile = new GunSimulatedObject();
        float speed = DEFAULT_BULLET_SPEED;
        if (weaponObject->tracer_info != nullptr && weaponObject->tracer_info->muzzle_speed > 0.0f) {
            speed = weaponObject->tracer_info->muzzle_speed;
        }
        velocity = this->getWeaponIntialVector(speed);
        if (mission != nullptr) {
            mission->playOrUpdateEffect(SoundEffectIds::GUN_FIRE, this, this->position);
        }
    } else if (launchClass == LAUNCH_BOMB) {
        projectile = new GunSimulatedObject();
        velocity = this->getWeaponIntialVector(1.0f);
        if (mission != nullptr) {
            mission->playEffect(SoundEffectIds::MK82_DROP, this->position);
        }
    } else {
        projectile = new SCSimulatedObject();
        velocity = this->getWeaponIntialVector(1.0f);
        float ticks = this->tps > 0 ? (float)this->tps : ORIGINAL_FPS;
        velocity.Scale(1.0f / ticks);
        projectile->guidance = false;
        projectile->no_gravity = false;
        if (mission != nullptr) {
            mission->playEffect(SoundEffectIds::POD_SHOOT, this->position);
        }
    }
    projectile->mission = mission;
    projectile->shooter = this->pilot;
    projectile->target = target;
    if (!this->infinite_ammo) {
        station->nb_weap--;
    }
    projectile->obj = weaponObject;
    Vector3D local(station->position.z / 256.0f, station->position.y / 256.0f, station->position.x / 256.0f);
    Matrix orientation;
    orientation.Identity();
    orientation.rotateM(tenthOfDegreeToRad(this->yaw + 900.0f), 0, 1, 0);
    orientation.rotateM(tenthOfDegreeToRad(this->pitch), 0, 0, 1);
    orientation.rotateM(tenthOfDegreeToRad(-this->roll), 1, 0, 0);
    projectile->x = this->x + local.x * orientation.v[0][0] + local.y * orientation.v[1][0] + local.z * orientation.v[2][0];
    projectile->y = this->y + local.x * orientation.v[0][1] + local.y * orientation.v[1][1] + local.z * orientation.v[2][1];
    projectile->z = this->z + local.x * orientation.v[0][2] + local.y * orientation.v[1][2] + local.z * orientation.v[2][2];
    projectile->azimuthf = this->yaw;
    projectile->elevationf = this->pitch;
    projectile->vx = velocity.x;
    projectile->vy = velocity.y;
    projectile->vz = velocity.z;
    projectile->weight = weaponObject->weight_in_kg;
    this->weaps_object.push_back(projectile);
    if (mission != nullptr) {
        mission->onWeaponSpawned(projectile);
    }
}

// WeaponSystem_Tick_43058 : tirage, puis chaleur + 84/256 (au plus 95)
void WOGPlane::testGunJam(int kind) {
    if (std::rand() % JAM_PERCENT < (int)this->gun_heat[kind]) {
        this->gun_jammed[kind] = true;
        if (kind == 1) {
            printf("WOGPlane: LEWIS GUN JAMMED\n");
        } else {
            printf("WOGPlane: GUNS JAMMED\n");
        }
    }
    this->gun_heat[kind] += GUN_HEAT_PER_SHOT;
    if (this->gun_heat[kind] > GUN_HEAT_MAX) {
        this->gun_heat[kind] = GUN_HEAT_MAX;
    }
}

// sans détente : les deux chaleurs baissent de 12/256 par tic du jeu (ramené à dt à 25 tics par seconde, la fréquence
// de SCJetpPlane) ; revenue à 1, la mitrailleuse se débloque
void WOGPlane::coolGuns(float dt) {
    if (this->gun_trigger_held) {
        this->gun_trigger_held = false;
        return;
    }
    for (int kind = 0; kind < GUN_KINDS; kind++) {
        this->gun_heat[kind] -= GUN_COOL_PER_TICK * dt * ORIGINAL_FPS;
        if (this->gun_heat[kind] > GUN_HEAT_MIN) {
            continue;
        }
        this->gun_heat[kind] = GUN_HEAT_MIN;
        if (this->gun_jammed[kind]) {
            this->gun_jammed[kind] = false;
            if (kind == 1) {
                printf("WOGPlane: LEWIS GUN JAM CLEARED\n");
            } else {
                printf("WOGPlane: GUN JAM CLEARED\n");
            }
        }
    }
}
```

### `wings_of_glory/WOGMission.cpp` : `createPlane`

```cpp
// Avion d'un objet : modèle de vol d'EGLORY.EXE (WOGPlane). Les valeurs du constructeur de SCPlane sont remplacées
// par celles du fichier au premier tic (WOGPlane::loadFromWOGEntity) ; masse et carburant servent d'ici là.
SCPlane *WOGMission::createPlane(MISN_PART *part) {
    RSEntity *entity = part->entity;
    BoudingBox *box = entity->GetBoudingBpx();
    float halfSpan = (box->max.z - box->min.z) / 2.0f;
    float maxG = 0.0f;
    float fuelKg = 0.0f;
    float rollRate = 0.0f;
    float pitchRate = 0.0f;
    WOGEntity *wogEntity = dynamic_cast<WOGEntity *>(entity);
    // chargement de la mission (WPNS, WPNG ou WPNB), lu par WOGPlane::InitLoadout
    if (wogEntity != nullptr) {
        wogEntity->selectLoadout(this->loadout_type);
    }
    if (wogEntity != nullptr && wogEntity->wog_jdyn != nullptr) {
        maxG = (float)wogEntity->wog_jdyn->max_g;
        fuelKg = wogEntity->wog_jdyn->fuel_kg;
        rollRate = wogEntity->wog_jdyn->max_roll_rate_dps;
        pitchRate = (float)wogEntity->wog_jdyn->max_alpha_command_deg;
    }
    return new WOGPlane(maxG, -maxG / 2.0f, 40.0f, 60.0f, pitchRate, rollRate, entity->wing_area, (float)entity->weight_in_kg, fuelKg, 0.0f, halfSpan, 0.83f, 0, this->area, part->position.x, part->position.y, part->position.z);
}
```

Dans `WOGMission::loadMission`, juste après la lecture du fichier de mission :

```cpp
    this->loadout_type = WOGMissionParser::readLoadoutType(mission_tre->data, mission_tre->size);
```

## Impact des projectiles (2027-01-02)

Sources : `COLLIDE.CPP`, `VOLUME.CPP`. `WOGMission::usesHitBoxes` répond toujours oui : le seuil commun de 50 m de `SCSimulatedObject::CheckCollision` ne sert plus dans Wings of Glory. `SCSimulatedObject::touchesHitBoxes` teste le trajet du projectile entre deux images.

| Objet visé | Test |
|---|---|
| avec volumes `EXTE` | sphère de l'objet, puis chacun de ses volumes |
| sans volume, rayon connu | sphère de l'objet |
| sans chunk `EXTE` | jamais touché |

- Le réglage EASY GUN HITS suit la règle de Strike Commander (`WOG_OPTIONS.md`). L'endroit où `EGLORY.EXE` lit ce réglage n'a pas été trouvé.
- `WOGPlane::launchWOG` initialise la position précédente du projectile (`SCSimulatedObject::startPath`) : une roquette est testée avant son premier déplacement.

Une roquette part toujours sans cible (`WOGPlane::fireWOG`), comme dans la source où `WeaponType::acquire` n'en donne aucune à la `PRIEUR` : elle est testée contre tous les objets sur son trajet.

Compilé, tests unitaires passés ; pas essayé en jeu.

## Souffle des explosions (2027-01-02)

Sources : `EXPLODE.CPP`, `TRACER.CPP` (`TracerType::impact`), `GWEAPUPD.CPP` (`GroundWeapon::shoot`), `DAMAGEHT.CPP`.

**Objets atteints** (`WOGMission::blastReaches`) : l'explosion est une sphère de contact, de rayon `EXTE` de son objet (40 m pour `GRNDEX4`, `EXPLODE1` et `FLAK`). Elle doit toucher un volume de l'objet visé.

**Dégâts** (`WOGMission::spreadBlast`) : puissance × (rayon − écart) ÷ rayon, tronqués à l'entier. L'écart est la distance au centre de l'objet moins le rayon de sa sphère, au moins 0.

| Arme | Rayon | Puissance |
|---|---|---|
| `20LB` | 15 m | 50 |
| `50LB` | 20 m | 150 |
| `PRIEUR` | 15 m | 25 |
| `AFLAK` | 15 m | 1 |
| `HFLAK` | 15 m | 1 |

- Aucun camp n'est épargné, le tireur compris. Les ballons sont insensibles au souffle.
- Les points reçus par le joueur sont divisés par 2, avec un minimum de 1 (`DamageSystems::hit`).
- L'objet touché directement reçoit le choc puis le souffle (`WOGMission::detonate`).
- **DCA** : le dernier octet du chunk `INFO` de `TRCR` (octet 32) marque les obus qui éclatent en fin de vie. `WOGMissionActorsSwpn` règle leur durée de vol sur la distance de l'avion visé, à 12/256 près. La source multiplie cette durée par 1,098 et freine l'obus de 7/256 de sa vitesse par image ; les obus de libRealSpace n'ont presque pas de frottement, ce facteur n'est donc pas repris.

**Objets détruits** (`WOGMission::explodeObject`) : ils soufflent avec leur propre chunk `EXPL`, et sont les auteurs de ce souffle (aucune victoire pour le joueur).

| Objet | Moment du souffle |
|---|---|
| objet au sol | à sa destruction |
| ballon ou Zeppelin | à sa destruction |
| épave de ballon ou de Zeppelin | quand elle touche le sol |
| avion de l'IA | quand il s'écrase au sol, pas quand il est abattu (`JetPlaneType::destroy`) |

**Choc direct** (`WOGMission::directPoints`), `Bomb::impactDamage` et `Missile::impactDamage` :

- points de l'arme (chunk `DAMG`, 10 s'il est absent) × vitesse² ÷ 200, au plus × 10 ; la vitesse est la somme des vecteurs vitesse de l'arme et de l'avion touché ;
- une roquette y ajoute 60 à 100 % de la puissance de son explosion ;
- à partir de 45 m/s : 100 points pour une bombe, 515 à 525 pour une roquette.

**Joueur** : tous les points reçus sont divisés par 2, avec un minimum de 1 (`DamageSystems::hit`).

**Camps** (`WOGMission::canHit`) : aucun camp n'est épargné. Un objet absent de la scène n'est pas touché. Une balle tirée sur un ballon de son propre camp ne lui fait rien, sauf si le tireur est le joueur. Une piste ne craint pas les tirs directs (`RunwayType::hit`).

Pistes : le `DAMG` de `GRUNWAY` vaut 65535 (indestructible) ; il est lu par `WOGEntity::parseRunway`. Dans la source, le souffle d'une bombe lui retire 1 ou 2 points ; ici il ne lui retire rien.

Compilé, tests unitaires passés ; pas essayé en jeu.

## Cratères (2027-01-02)

Source : `TerrainView::addCrater` (8D614h), `WeaponType::hit` (4776Ch) et `JetPlaneType::hit` (39BB8h).

- **Image :** `TXM\CRATER.TXM` (dans `FLIGHTHD.TRE`), largeur et hauteur sur 2 octets chacune (36 × 37), puis un octet par point ; 255 = transparent. `WOGArea::loadCraterTexture` en fait la seule image de surimpression de la carte : Wings of Glory n'a pas d'`ACCPACK.PAK`, et `TXMPACK.PAK` était chargé à sa place.
- **Forme :** un carré centré sur l'impact, de deux rayons de côté dans le plan X/Z, avec l'image entière. 20 cratères au plus, le plus ancien remplacé.
- **Rayon :** premier nombre du chunk `EXPL` après le nom (15 m pour `20LB`, 20 m pour `50LB`, 15 m pour `PRIEUR`) ; la moitié pour un avion écrasé (25 m pour un Camel), 20 m sans `EXPL`.
- **Roquettes :** elles laissent un cratère ; la limite de `RSArea::addCrater` (numéro d'arme 11) ne s'applique pas à `WOGArea`.

Sols sans cratère : le numéro est celui de la texture de la case, ou la nature du sol quand la case n'a pas de texture propre.

| Premier numéro | Dernier numéro |
|---|---|
| 0 | 0 |
| 6 | 14 |
| 136 | 147 |
| 162 | 165 |
| 185 | 186 |
| 191 | 199 |
| 246 | 247 |

Code : `WOGArea::addCrater`, `canCrater`, `storeCrater`, `loadCraterTexture` ; `WOGPlane::makeCrashCrater`. Fonctions rendues virtuelles : `RSArea::addCrater`, `SCPlane::makeCrashCrater`. Non porté : l'attente de 5 images avant l'affichage et la distance d'affichage de 1500 m.
