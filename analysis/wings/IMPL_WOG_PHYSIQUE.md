# Wings of Glory : modèle de vol dans libRealSpace

Source : `EGLORY.EXE`, version anglaise de `GLORY.EXE`. Le programme de vol est en 32 bits Phar Lap, avec un en-tête
P3 compacté. Il a été décompacté, puis lu au désassembleur, sans base IDA. Aucune de ses fonctions n'a de nom dans
l'archive : ceux de ce document sont proposés et portent l'adresse en suffixe.

Le code de vol reprend en grande partie celui de Strike Commander :
- le servo d'attitude en `±2·√(q'·écart)` ;
- la portance perpendiculaire à la vitesse ;
- la vitesse de roulis maximale réduite près du décrochage ;
- le contact avec le sol ;
- les gains de dégâts ;
- la masse totale.

Ce qui change, ce sont les champs du chunk `JDYN` (98 octets au lieu de 73) et le chunk `THRS`, qui donne une
puissance au lieu d'une poussée.

## 1. Fonctions lues

| Nom proposé | Rôle |
|---|---|
| `Dynamics_Load_7A47C` | lit `FORM DYNM` : chunks `DYNM`, `ATMO`, `STBL`, `THRS`, `JDYN` |
| `JDYN_ReadChunkFields_7A24C` | lit les 31 champs de `JDYN` |
| `PhysicsTicks_789EC` | tic physique : manette, carburant, huile, sol, structure |
| `Aero_SumForces_764C0` | poussée + portance + traînée, divisées par la masse, plus la gravité ; facteur de charge |
| `Aero_PropellerThrust_75C2C` | poussée de l'hélice |
| `Aero_AoAWithIncidence_75E38` | incidence + 2,25° |
| `Aero_DynamicPressure_75930` | ½ v² × densité (table indexée par tranches de 256 m d'altitude) |
| `Aero_ComputeLiftAndSideForce_75E7C` | portance et force latérale |
| `Aero_ComputeDrag_7621C` | traînée |
| `Aero_AttitudeServo_75A38` | servo d'incidence et de dérapage |
| `Aero_PitchCommand_7672C` | consigne d'incidence |
| `Aero_YawCommand_76B40` | consigne de dérapage |
| `Aero_RollCommand_76898` | consigne de roulis |
| `Aero_MaxRollRate_79B1C` | vitesse de roulis maximale |
| `Aero_GroundContactTest_76CE4` | contact avec le sol |
| `JDYN_UpdateDamageGains_7714C` | gains de dégâts et fuites |
| `JDYN_TotalMass_75E00` | masse à vide + carburant + charge |
| `JDYN_JumpToPoint_76F08` | saut à un point : position et carburant brûlé pendant le trajet |

## 2. Chunks de `FORM DYNM`

| Chunk | Sens | Conversion à la lecture | PUP | CAMEL | SE5A | SPADXIII | FOKKDR1 |
|---|---|---|---|---|---|---|---|
| `DYNM` | masse à vide (kg) | ÷ 256 | 676 | 692 | 898 | 603 | 586 |
| `ATMO` | coefficient de traînée parasite | ÷ 256 | 1,078 | 0,961 | 1,156 | 1,027 | 0,828 |
| `STBL` | gain du servo, `q' = q × STBL / 100` | ÷ 256 | 1,60 | 2,00 | 1,60 | 1,75 | 2,10 |
| `THRS` | puissance (chevaux), 4 octets | ÷ 256 | 70 | 91 | 168 | 164 | 77 |

`RSEntity` lit déjà `DYNM`, `ATMO` et `STBL` correctement. `WOGEntity` lit `THRS` et `JDYN`.

## 3. Les 31 champs de `JDYN`

Les champs 1 à 4 sont décalés de 8 bits à la lecture (`shl 8`) ; les autres i32 sont du 24.8.

| # | Type | Champ de `WOGJDYN` | Sens | Conversion | PUP | CAMEL | SE5A | SPADXIII | FOKKDR1 |
|---|---|---|---|---|---|---|---|---|---|
| 1 | i32 | `fuel_kg` | carburant (kg) | ÷ 256 | 72 | 72 | 105 | 125 | 65 |
| 2 | i32 | `fuel_burn_kg_s` | consommation à pleine manette (kg/s) | ÷ 256 | 0,0078 | 0,0078 | 0,0078 | 0,0117 | 0,0078 |
| 3 | i32 | `oil` | huile ; le moteur s'arrête à 0 | ÷ 256 | 1 | 1 | 1 | 1 | 1 |
| 4 | i32 | `field4` | rangé en mémoire par le chargeur ; rôle non établi | — | 1 | 1 | 1 | 1 | 1 |
| 5 | i32 | `ground_friction_n` | frottement au sol (N) | entier tel quel | 700 | 700 | 870 | 750 | 550 |
| 6 | i32 | `roll_accel_dps2` | accélération maximale de roulis (°/s²) | ÷ 256 | 49 | 70 | 48 | 48 | 63 |
| 7 | i32 | `max_roll_rate_dps` | vitesse de roulis maximale (°/s) | ÷ 256 | 49 | 70 | 48 | 48 | 63 |
| 8 | u8 | `stall_alpha_deg` | incidence de décrochage (°) | tel quel | 15 | 15 | 15 | 15 | 15 |
| 9 | u8 | `wing_incidence_deg` | calage d'aile affiché par l'écran de mise au point (`iaoa`) | tel quel | 1 | 1 | 1 | 1 | 1 |
| 10 | i32 | `ground_max_sink_ms` | vitesse verticale maximale au contact du sol (m/s) | ÷ 256 | 8 | 8 | 8 | 8 | 8 |
| 11 | i32 | `ground_max_speed_ms` | vitesse horizontale maximale au contact du sol (m/s) | ÷ 256 | 50 | 50 | 50 | 50 | 50 |
| 12 | u8 | `ground_max_bank_deg` | inclinaison maximale au sol (°) | tel quel | 15 | 17 | 15 | 16 | 15 |
| 13 | u8 | `ground_max_nose_up_deg` | assiette à cabrer maximale au sol (°) | tel quel | 22 | 23 | 21 | 20 | 20 |
| 14 | u8 | `ground_max_nose_down_deg` | assiette à piquer maximale au sol (°) | tel quel | 12 | 12 | 11 | 11 | 12 |
| 15 | i32 | `roll_reference_speed_ms` | vitesse de référence du roulis (m/s) | ÷ 256 | 38 | 42 | 46 | 47 | 43 |
| 16 | i32 | `incidence_drag_k` | coefficient de traînée d'incidence | × 2,5 ÷ 256 | 0,098 | 0,049 | 0,059 | 0,049 | 0,049 |
| 17 | i32 | `lift_at_zero` | portance à incidence nulle | ÷ 256 | 6,28 | 4,60 | 4,79 | 4,31 | 4,48 |
| 18 | i32 | `lift_slope` | pente de portance (par degré) | ÷ 256 | 1,35 | 1,25 | 1,30 | 1,31 | 1,30 |
| 19 | u8 | `max_alpha_command_deg` | incidence maximale commandée au manche (°) | tel quel | 30 | 30 | 30 | 30 | 30 |
| 20 | u8 | `max_beta_command_deg` | dérapage maximal commandé au palonnier (°) | tel quel | 15 | 15 | 15 | 12 | 18 |
| 21 | u8 | `max_g` | facteur de charge maximal (G) | tel quel | 7 | 10 | 11 | 13 | 10 |
| 22 | i32 | `torque_roll_margin` | couple moteur : marge de roulis × manette | ÷ 256 | 10 | 20 | 0 | 0 | 20 |
| 23 | i32 | `torque_roll` | couple moteur : roulis × manette | ÷ 256 | 10 | 20 | 0 | 0 | 20 |
| 24 | i32 | `gyroscopic` | effet gyroscopique ajouté au tangage | ÷ 256 | 0 | 6 | 1 | 1 | 6 |
| 25 | i32 | `roll_yaw_coupling` | lacet induit par la vitesse de roulis, et terme de vrille | ÷ 256 | 0,297 | 0,25 | 0,27 | 0,25 | 0,297 |
| 26 | i32 | `dihedral` | roulis induit par la vitesse latérale (dièdre) | ÷ 256 | 9 | 9 | 9 | 7 | 7 |
| 27 | i32 | `ground_attitude_deg` | assiette visée au sol à basse vitesse (°) | ÷ 256 | 15 | 15 | 15 | 15 | 15 |
| 28 | i32 | `ground_attitude_speed_ms` | vitesse sous laquelle l'assiette au sol s'applique (m/s) | ÷ 256 | 16 | 16 | 16 | 16 | 16 |
| 29 | i32 | `field29` | rangé en mémoire par le chargeur ; rôle non établi | ÷ 256 | 5 | 5 | 5 | 5 | 5 |
| 30 | i32 | `never_exceed_speed_ms` | vitesse à ne jamais dépasser (m/s) | ÷ 256 | 90 | 110 | 125 | 140 | 100 |
| 31 | u16 | `ai_speed_ms` | vitesse de l'IA (m/s) : voir `WOG_IA.md` § 2 | tel quel | 28 | 30 | 36 | 37 | 33 |

`WOGEntity` remplit aussi la structure `JDYN` de Strike Commander, que `SCCockpit` et `SCAIBrain` lisent. Elle prend
les champs qui ont le même rôle dans les deux jeux (carburant, roulis, décrochage, facteur de charge…). Pour l'IA, elle
prend les valeurs par défaut de Strike : 500, 100, 231, 11005, 3 et 2. L'IA de `GLORY.EXE` prend ses réglages
ailleurs (`INTEL.IFF`, profils des pilotes) et ne lit que le champ 31 de `JDYN` : voir `WOG_IA.md`.

## 4. Formules

Repère : celui de `SCJetpPlane`. Dans le monde, Y est l'altitude. Dans le corps de l'avion, `vx` est l'envergure,
`vy` la normale et `vz` le nez, compté en négatif.

- **Poussée** (`Aero_PropellerThrust_75C2C`) :
  - puissance = chevaux × 550 × 4,445 / 3,277 W ;
  - poussée = puissance / max(vitesse, 20 m/s) × (cran / 10) × gain moteur ;
  - poussée nulle sans carburant ou sans huile.
- **Incidence de calcul :** α + 2,25° (`add 0x240`). Le champ 9 n'entre dans aucun calcul.
- **Portance :** L = (champ 18 × α + champ 17) × q × gain des ailes.
  - α est d'abord borné à ±(décrochage + 6°).
  - Au-dessus du décrochage, α devient décrochage − (α − décrochage)/2.
  - En dessous de −décrochage, α devient −2 × décrochage − α. Le code n'a pas la division par 2 de ce côté.
  - Décrochage réaliste (joueur) : portance nulle si |α| > décrochage + 6° et altitude > 5 m.
- **Force latérale :** (champ 17 / 8) × β × q. Elle est nulle si |β| > décrochage + 6° (décrochage réaliste, joueur).
- **Traînée :** D = q × [k(1 + |α|/2 + α²/16) + k(1 + |β|/2 + β²/16)/8 + ATMO].
  - k est le champ 16 ; α et β sont bornés à ±(décrochage + 5°).
  - Au sol, on ajoute le frottement : champ 5 × 4 si le cran est ≤ 5, ÷ 2 au-dessus. Il est multiplié par la vitesse
    du nez quand elle est entre 0 et 1 m/s.
- **Tangage :** consigne d'incidence = manche × champ 19 × gain de la profondeur. Il n'y a pas de loi en facteur de
  charge comme dans Strike Commander.
  - Option gyroscope (joueur, en vol) : + 2 × champ 24 × cos²(inclinaison) × cos(assiette).
- **Lacet :** consigne de dérapage = palonnier × champ 20 × gain de la dérive.
  - Option couplages (joueur) : − vitesse de roulis × champ 25.
- **Servo :** celui de Strike Commander, avec `q' = q × STBL / 100`.
  - vitesse visée = ±2·√(q'·écart) ;
  - accélération bornée à ±3·q'.
- **Roulis :** consigne = vitesse de roulis maximale (`SCJetpPlane::maxRollRate`, champs 7, 8 et 15) × manche ×
  gain des ailerons. L'écart est limité par le champ 6.
  - Au décrochage (joueur, 1 s au plus) : − 16 × vitesse de lacet + vitesse de roulis / 4.
  - Option couplages, en vol : − vitesse latérale × champ 26. Au décrochage, ce terme est multiplié par 65536 et on
    ajoute min(roulis, roulis maximal / 4) × champ 25 × 256.
  - Option couple moteur, en vol : limite ± manette × champ 22, et consigne + manette × champ 23.
- **Au sol :**
  - roulis ramené à 0 ;
  - lacet = palonnier (ou manche) × vitesse / 4 ;
  - sous le champ 28, l'assiette est ramenée vers le champ 27, à 25°/s au plus dans libRealSpace.
- **Contact avec le sol** (`Aero_GroundContactTest_76CE4`) : l'avion se pose si toutes ces conditions sont réunies.
  Sinon il s'écrase.
  - descente < champ 10 ;
  - |inclinaison| < champ 12 ;
  - −champ 14 < assiette < champ 13 ;
  - vitesse horizontale < champ 11 ;
  - type de sol admis : texture de la case de la grille (sa classe si la texture vaut 255) égale à 1, 2, 174 à 179,
    224 à 241 ou 248.

  Avec l'option atterrissage facile (joueur), les limites sont doublées.
- **Structure** (option, joueur) : la casse a lieu si la vitesse dépasse le champ 30, ou si la charge dépasse le
  champ 21, ou si elle descend sous −0,8 × champ 21.
  - Les composants `TWING`, `MWING`, `BWING`, `ELEVATOR`, `RUDDER` et `AILERON` perdent chacun 230/256 de leur
    résistance (au moins 1) ; message « Your Wings Tear ».
  - Pour l'IA, ou sans l'option, la vitesse est seulement bornée au champ 30, au double après la casse.
- **Gains de dégâts** (`JDYN_UpdateDamageGains_7714C`), calculés à partir de l'état = résistance restante / résistance :
  - `RUDDER`, `ELEVATOR`, `AILERON` : gain = état ;
  - ailes (`TWING` + `MWING` + `BWING`) : gain = 0,75 × état + 0,25 ;
  - `ENGINE` : gain = 0,75 × état + 0,25, ou 0 s'il est détruit ;
  - fuite de carburant = 9/256 × dégâts de `FUEL`, + 9/256 si `FUELLINE` est touché (kg/s) ;
  - fuite d'huile = 0,00390625 du réservoir par seconde si `OILLINE` est détruit (vide en 4 min 16 s).
- **Moteur sans huile** (2027-01-02, `WOGPlane::heatEngine`, `igniteEngine`, `burnStructure`) :
  - la poussée et le son s'arrêtent, la manette garde sa position ;
  - si `ENGINE` n'est pas détruit, la température monte de 10 par seconde à pleins gaz (en proportion des gaz) et baisse de
    1 par seconde gaz coupés ;
  - au-dessus de 75 : « Engine Overheating » ;
  - au-dessus de 100 : une chance sur 4 par seconde de prendre feu ; « Engine On Fire », `ENGINE` détruit, morceau 5 pour le
    joueur ;
  - en feu : chaque seconde, `TWING`, `MWING`, `BWING` ou `ELEVATOR` perd 18 % de sa résistance (valeur choisie, proche du
    jeu à 15 images par seconde, où le tirage se fait à chaque image) ;
  - en feu : fumée 5, la même que celle d'un avion abattu.
- **Fumée d'un avion endommagé** (2027-01-02, `WOGPlane::updateDamageSmoke`) : modèle 9 à partir de 10 % de dégâts, puis un
  modèle de plus tous les 5 %, jusqu'au modèle 16 à 45 %. Un élément détruit compte double dans ce pourcentage. La casse des
  ailes par excès de vitesse ou de charge ne change pas la fumée.
- **Carburant :** à chaque tic, on retire (champ 2 × cran / 10 + fuite) × dt, sauf avec l'option carburant illimité.

## 5. Options

Le code de `GLORY.EXE` teste des octets globaux pour chaque option. Leur lien avec le menu n'est pas encore lu.
`WOGPlane` les implémente toutes, chacune derrière un booléen public (`option_…`). Les réglages ci-dessous sont
provisoires, en attendant la configuration :

| Booléen | Octet ou drapeau de `GLORY.EXE` | Réglage |
|---|---|---|
| `option_realistic_stall` | BCC60h | activé |
| `option_easy_landing` | BCC61h | désactivé |
| `option_power_bonus` | BCC67h | désactivé |
| `option_structural_damage` | BCC68h | activé |
| `option_gyroscopic` | BFDD4h | activé |
| `option_coupling` | BFDD8h | activé |
| `option_engine_torque` | BFDF4h | activé |
| `option_unlimited_fuel` | drapeau 765 | désactivé |

## 6. Écarts et points non lus

- **Temps :** la physique de libRealSpace est calculée à chaque image, avec le temps réellement écoulé et sans limite de
  FPS. Toutes les valeurs du modèle sont par seconde : tangage, lacet et roulis sont des accélérations (°/s²) multipliées
  par `dt`. Aucune cadence d'images n'entre dans les formules (`ORIGINAL_FPS` supprimé le 2027-01-02). Le code recopié
  plus bas dans ce document est antérieur à cette correction : `src/wings_of_glory/WOGPlane.cpp` fait foi.
- **Tenue du nez (avion du joueur) :** le nez ne remonte que si l'incidence demandée dépasse l'incidence réelle de plus
  de 2,5° (`NOSE_UP_HOLD_DEG`), et seul le dépassement compte ; vers le bas, aucun seuil. Dans EGLORY.EXE, une petite
  rotation du nez vers le haut se perd dans les arrondis de la matrice d'orientation : plein gaz avec BIGGER ENGINE,
  manche au neutre, l'avion garde le nez presque à plat (constaté en jeu par Rémi avec ROTARY ENGINE désactivé). Sans ce seuil, le calcul en
  flottants laisse le nez suivre la trajectoire et l'avion monte en permanence. Le seuil de 2,5° est une valeur réglée
  par simulation, pas un champ du jeu.
- **Roulis des pilotes ordinateur :** `WOGPilot::rollStickFromError` tient compte de la vitesse de roulis actuelle pour
  arriver sur l'inclinaison voulue sans la dépasser.
- **Assiette au sol :** ramenée vers le champ 27 à 25°/s au plus.
- **Roulis au sol :** ailes redressées à la vitesse du champ 7 (°/s), valeur choisie pour libRealSpace.
- **Signe du facteur de charge :** le code compare `−accélération normale / g` aux limites. `WOGPlane` compare la charge
  de portance de `SCJetpPlane` (positive en tirant). Le signe n'est pas vérifié.
- **`OILLINE` absent :** la fonction 3DAB8 répond « détruit » quand aucun composant ne porte ce nom ; `WOGPlane` exige au
  moins un composant.
- **Pilote mort :** le composant `PLAYER` détruit donne au pilote des commandes au hasard. Ce n'est pas porté.
- **Messages :** les messages du cockpit (« Stalling », « Out of Fuel »…) et le son 11 de la casse sont seulement
  écrits dans la console.

## 7. Fichiers

Tous les fichiers sont rangés sous `tools/wog_ref/librealspace/src/` et compilés avec la bibliothèque et `neowog_r4`.

| Fichier | Nature |
|---|---|
| `realspace/RSEntity.h` | `parseREAL_OBJT_JETP_DYNM_THRS` et `parseREAL_OBJT_JETP_DYNM_JDYN` rendues virtuelles ; seul changement dans le code existant |
| `wings_of_glory/WOGEntity.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGPlane.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGMission.h`, `.cpp` | `createEntity` renvoie une `WOGEntity` ; `createPlane` crée un `WOGPlane` (remplace le `SCSimplePlane` provisoire) |

Le code entier des fichiers nouveaux et des fonctions changées suit.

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

    ~WOGEntity();

protected:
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
    float signedTenths(float tenths);

    void computeLift() override;
    void computeDrag() override;
    void computeThrust() override;
    void processInput() override;
    void checkStatus() override;
};
```

### `wings_of_glory/WOGPlane.cpp`

```cpp
//
//  WOGPlane.cpp
//  libRealSpace
//
//  Modèle de vol de Wings of Glory, lu dans EGLORY.EXE (strike_commander_re/analysis/wings/IMPL_WOG_PHYSIQUE.md).
//  Repères : ceux de SCJetpPlane. Monde : X/Z horizontal, Y = altitude. Corps : vx = envergure, vy = normale,
//  vz = −nez. Les noms de fonctions entre parenthèses sont ceux proposés pour EGLORY.EXE.
//
#include "WOGPlane.h"
#include "WOGArea.h"
#include "../engine/gametimer.h"
#include <algorithm>
#include <cmath>

namespace {
const float RAD_TO_DEG = 57.29578f;
const float G_SI = 9.797f;
// Aero_PropellerThrust_75C2C : FixDiv(FixMul(FixMul(22600h, THRS), 472h), 347h) = ch × 550 × 4,445 / 3,277 (W)
const float HORSEPOWER_FT_LBF_S = 550.0f;
const float LBF_TO_N = 4.445f;
const float M_TO_FT = 3.277f;
// vitesse sous laquelle la puissance n'est plus divisée par la vitesse (cmp [esi+70h], 1400h)
const float THRUST_MIN_SPEED_MS = 20.0f;
// option de puissance augmentée : + 1/2 pour l'avion de 70 ch (cmp [esi+5Ch], 4600h), + 1/8 sinon
const float POWER_BONUS_REFERENCE_HP = 70.0f;
const float POWER_BONUS_REFERENCE = 0.5f;
const float POWER_BONUS_OTHER = 0.125f;
// Aero_ComputeLiftAndSideForce_75E7C : borne de l'incidence = décrochage + 6° (add 600h) ; altitude minimale du
// décrochage réaliste : 5 m (cmp [edi+20h], 500h)
const float LIFT_ALPHA_MARGIN_DEG = 6.0f;
const float STALL_MIN_ALTITUDE_M = 5.0f;
// Aero_ComputeDrag_7621C : borne de l'incidence et du dérapage = décrochage + 5° (add 500h)
const float DRAG_ALPHA_MARGIN_DEG = 5.0f;
// frottement au sol : cran de manette au-dessus duquel il est divisé par 2 (cmp byte ptr [esi+68h], 5), sinon × 4
const float GROUND_FRICTION_NOTCH = 5.0f;
const float GROUND_FRICTION_HIGH = 0.5f;
const float GROUND_FRICTION_LOW = 4.0f;
// PhysicsTicks_789EC : casse de structure sous −0,8 × facteur de charge maximal (FFFFFF34h)
const float NEGATIVE_G_FACTOR = -204.0f / 256.0f;
// dégâts de la casse sur chaque composant : 230/256 de sa résistance, au moins 1 (mov [ebp-78h], 0E6h)
const float STRUCTURE_DAMAGE_FRACTION = 230.0f / 256.0f;
// JDYN_UpdateDamageGains_7714C : fuite de carburant = 9 × dégâts du réservoir, + 9 si la conduite est touchée
// (/256 kg/s) ; gains des ailes et du moteur = 0,75 × état + 0,25 (lea ecx,[ecx+ecx*2] / sar 2 / add 40h)
const float FUEL_LEAK_TANK = 9.0f / 256.0f;
const float FUEL_LEAK_LINE = 9.0f / 256.0f;
const float OIL_LEAK_LINE = 1.0f / 65536.0f;
const float OIL_LEAK_ENGINE = 10.0f / 65536.0f;
const float OIL_LEAK_ENGINE_THRESHOLD = 0.25f;
const float DAMAGE_GAIN_SCALE = 0.75f;
const float DAMAGE_GAIN_FLOOR = 0.25f;
// Aero_AttitudeServo_75A38 : vitesse visée = ±2·√(q'·écart), accélération bornée à ±3·q'
const float SERVO_SQRT_GAIN = 2.0f;
const float SERVO_ACCEL_GAIN = 3.0f;
// fréquence du tic d'origine prise par SCJetpPlane pour le servo (dword_70454 de STRIKE.EXE) ; la fréquence du tic
// de GLORY.EXE n'est pas lue
const float ORIGINAL_FPS = 25.0f;
// Aero_RollCommand_76898 : vrille au décrochage pendant 1 s au plus (cmp [BEE9Ch], 100h) ; lacet × 16 (shl 4),
// roulis / 4 (sar 2) ; terme de vrille borné au quart du roulis maximal, puis × 256 (shl 8) ; dièdre × 65536
// au décrochage (shl 10h)
const float SPIN_DURATION_S = 1.0f;
const float SPIN_YAW_FACTOR = 16.0f;
const float SPIN_ROLL_FACTOR = 0.25f;
const float SPIN_COUPLING_SCALE = 256.0f;
const float STALL_DIHEDRAL_SCALE = 65536.0f;
// Aero_PitchCommand_7672C : effet gyroscopique = 2 × champ 24 × cos²(inclinaison) × cos(assiette) (lea [ecx+eax*2])
const float GYROSCOPIC_FACTOR = 2.0f;
// PhysicsTicks_789EC, au sol : lacet = palonnier × vitesse / 4 (sar 2) ; assiette ramenée vers le champ 27 d'au plus
// 1° par tic (100h)
const float GROUND_YAW_DIVISOR = 4.0f;
const float GROUND_ATTITUDE_STEP_DEG = 1.0f;
// Aero_GroundContactTest_76CE4 : types de sol où l'avion peut se poser (texture de la case, ou sa classe)
const uint8_t LANDABLE_GROUND_1 = 1;
const uint8_t LANDABLE_GROUND_2 = 2;
const uint8_t LANDABLE_RANGE_1_MIN = 174;
const uint8_t LANDABLE_RANGE_1_MAX = 179;
const uint8_t LANDABLE_RANGE_2_MIN = 224;
const uint8_t LANDABLE_RANGE_2_MAX = 241;
const uint8_t LANDABLE_GROUND_3 = 248;
// composants des gains de dégâts (noms du chunk SYSM)
const char *const WING_COMPONENTS[] = {
    "TWING",
    "MWING",
    "BWING"
};
const size_t WING_COMPONENT_COUNT = 3;
// composants abîmés par la casse de structure (table de sauts de PhysicsTicks_789EC, 6 entrées)
const char *const STRUCTURE_COMPONENTS[] = {
    "TWING",
    "MWING",
    "BWING",
    "ELEVATOR",
    "RUDDER",
    "AILERON"
};
const size_t STRUCTURE_COMPONENT_COUNT = 6;
} // namespace

WOGPlane::WOGPlane(float LmaxDEF, float LminDEF, float Fmax, float Smax, float ELEVF_CSTE, float ROLLFF_CSTE, float s, float W, float fuel_weight, float Mthrust, float b, float ie_pi_AR, int MIN_LIFT_SPEED, RSArea *area, float x, float y, float z)
    : SCJetpPlane(LmaxDEF, LminDEF, Fmax, Smax, ELEVF_CSTE, ROLLFF_CSTE, s, W, fuel_weight, Mthrust, b, ie_pi_AR, MIN_LIFT_SPEED, area, x, y, z) {
}

// Valeurs de DYNM, ATMO, STBL (lues par RSEntity) et de JDYN, THRS (lues par WOGEntity).
void WOGPlane::loadFromWOGEntity() {
    if (this->wog_loaded) {
        return;
    }
    if (this->object == nullptr || this->object->entity == nullptr) {
        return;
    }
    // masse à vide, STBL, ATMO, AIRDENS.TBL ; les champs de la structure JDYN de Strike remplie par WOGEntity
    this->loadFromEntity();
    WOGEntity *entity = dynamic_cast<WOGEntity *>(this->object->entity);
    if (entity == nullptr || entity->wog_jdyn == nullptr) {
        printf("WOGPlane: %s sans JDYN de Wings of Glory\n", this->object->member_name.c_str());
        return;
    }
    this->wog_jdyn = entity->wog_jdyn;
    this->horsepower = entity->horsepower;
    this->power_w = entity->horsepower * HORSEPOWER_FT_LBF_S * LBF_TO_N / M_TO_FT;
    this->fuel_capacity_kg = this->wog_jdyn->fuel_kg;
    this->fuel_kg = this->wog_jdyn->fuel_kg;
    this->fuel = (int)this->fuel_kg;
    this->oil = this->wog_jdyn->oil;
    // la consommation de Strike (SCJetpPlane::Simulate) est remplacée par burnFuelAndOil
    this->sfc = 0.0f;
    // Aero_MaxRollRate_79B1C est celui de SCJetpPlane::maxRollRate : champs 7, 8 et 15
    this->max_turn_rate_dps = this->wog_jdyn->max_roll_rate_dps;
    this->stall_alpha_deg = (float)this->wog_jdyn->stall_alpha_deg;
    this->control_speed_ms = this->wog_jdyn->roll_reference_speed_ms;
    this->rate_limit_dps = this->wog_jdyn->roll_rate_step_dps;
    this->updateMass();
    this->wog_loaded = true;
    printf("WOGPlane: %s, %.0f kg, %.0f ch, %.1f kg de carburant\n", this->object->member_name.c_str(), this->mass_kg, this->horsepower, this->fuel_kg);
}

bool WOGPlane::isPlayer() {
    return this->pilot != nullptr && this->pilot->actor_name == "PLAYER";
}

// cran de manette / 10 ([avion+64h] = cran × 256 / 10)
float WOGPlane::throttleFraction() {
    return (this->thrust / 10) / 10.0f;
}

float WOGPlane::signedTenths(float tenths) {
    float value = fmodf(tenths, 3600.0f);
    if (value > 1800.0f) {
        value -= 3600.0f;
    }
    if (value < -1800.0f) {
        value += 3600.0f;
    }
    return value / 10.0f;
}

// part de résistance restante d'un ou plusieurs composants (somme des valeurs courantes / somme des valeurs du
// fichier), comme les sommes de dégâts des fonctions 3DB6C et 3DB10 d'EGLORY.EXE
float WOGPlane::componentHealth(const char *const *names, size_t count, bool &found) {
    float current = 0.0f;
    float initial = 0.0f;
    found = false;
    for (auto &system : this->object->entity->sysm) {
        for (auto &sub_system : system.second) {
            bool match = false;
            for (size_t i = 0; i < count; i++) {
                if (sub_system.first == names[i]) {
                    match = true;
                }
            }
            if (!match) {
                continue;
            }
            found = true;
            initial += (float)sub_system.second;
            auto health_system = this->system_health.find(system.first);
            if (health_system == this->system_health.end() || health_system->second.find(sub_system.first) == health_system->second.end()) {
                current += (float)sub_system.second;
            } else {
                current += (float)health_system->second[sub_system.first];
            }
        }
    }
    if (initial <= 0.0f) {
        return 1.0f;
    }
    return current / initial;
}

// fonction 3DA60 : un composant du nom a reçu des dégâts
bool WOGPlane::componentDamaged(const char *name) {
    bool found = false;
    const char *names[] = {
        name
    };
    float health = this->componentHealth(names, 1, found);
    return found && health < 1.0f;
}

// fonction 3DAB8 : les composants du nom sont détruits. Écart : la fonction répond vrai quand aucun composant ne
// porte ce nom ; ici il en faut au moins un.
bool WOGPlane::componentDestroyed(const char *name) {
    bool found = false;
    const char *names[] = {
        name
    };
    float health = this->componentHealth(names, 1, found);
    return found && health <= 0.0f;
}

// JDYN_UpdateDamageGains_7714C : gains 1 et fuites nulles pour un avion intact
void WOGPlane::updateWOGDamageGains() {
    bool found = false;
    this->fuel_leak_kg_s = 0.0f;
    this->oil_leak = 0.0f;
    this->wog_gain_engine = 1.0f;
    this->wog_gain_wing = 1.0f;
    this->wog_gain_elevator = 1.0f;
    this->wog_gain_rudder = 1.0f;
    this->wog_gain_aileron = 1.0f;

    const char *fuel[] = {
        "FUEL"
    };
    float fuelHealth = this->componentHealth(fuel, 1, found);
    if (found && fuelHealth < 1.0f) {
        this->fuel_leak_kg_s = FUEL_LEAK_TANK * (1.0f - fuelHealth);
    }
    if (this->componentDamaged("FUELLINE")) {
        this->fuel_leak_kg_s += FUEL_LEAK_LINE;
    }

    const char *rudder[] = {
        "RUDDER"
    };
    float rudderHealth = this->componentHealth(rudder, 1, found);
    if (found && rudderHealth < 1.0f) {
        this->wog_gain_rudder = rudderHealth;
    }
    const char *elevator[] = {
        "ELEVATOR"
    };
    float elevatorHealth = this->componentHealth(elevator, 1, found);
    if (found && elevatorHealth < 1.0f) {
        this->wog_gain_elevator = elevatorHealth;
    }
    const char *aileron[] = {
        "AILERON"
    };
    float aileronHealth = this->componentHealth(aileron, 1, found);
    if (found && aileronHealth < 1.0f) {
        this->wog_gain_aileron = aileronHealth;
    }
    float wingHealth = this->componentHealth(WING_COMPONENTS, WING_COMPONENT_COUNT, found);
    if (found && wingHealth < 1.0f) {
        this->wog_gain_wing = DAMAGE_GAIN_SCALE * wingHealth + DAMAGE_GAIN_FLOOR;
    }

    if (this->componentDestroyed("OILLINE")) {
        this->oil_leak += OIL_LEAK_LINE;
    }
    const char *engine[] = {
        "ENGINE"
    };
    float engineHealth = this->componentHealth(engine, 1, found);
    if (found && engineHealth < 1.0f) {
        float engineDamage = 1.0f - engineHealth;
        // le code prend FixMul(1, dégâts) : la partie entière des dégâts
        if (engineDamage > OIL_LEAK_ENGINE_THRESHOLD) {
            this->oil_leak += OIL_LEAK_ENGINE * floorf(engineDamage);
        }
        if (engineHealth <= 0.0f) {
            this->wog_gain_engine = 0.0f;
        } else {
            this->wog_gain_engine = DAMAGE_GAIN_SCALE * engineHealth + DAMAGE_GAIN_FLOOR;
        }
    }
}

// Aero_PropellerThrust_75C2C : poussée = puissance / max(vitesse, 20 m/s) × manette × gain moteur
void WOGPlane::computeThrust() {
    if (!this->wog_loaded) {
        SCJetpPlane::computeThrust();
        return;
    }
    float speed = this->velocity.Length();
    float thrust = 0.0f;
    if (speed > THRUST_MIN_SPEED_MS) {
        thrust = this->power_w / speed;
    } else {
        thrust = this->power_w / THRUST_MIN_SPEED_MS;
    }
    thrust *= this->throttleFraction();
    if (thrust < 0.0f) {
        thrust = 0.0f;
    }
    if (this->option_power_bonus && this->isPlayer()) {
        if (this->horsepower == POWER_BONUS_REFERENCE_HP) {
            thrust += thrust * POWER_BONUS_REFERENCE;
        } else {
            thrust += thrust * POWER_BONUS_OTHER;
        }
    }
    thrust *= this->wog_gain_engine;
    // PhysicsTicks_789EC : moteur arrêté sans carburant ou sans huile
    if (this->fuel_kg <= 0.0f || this->oil <= 0.0f) {
        thrust = 0.0f;
    }
    this->thrust_force = thrust;
    this->thrust_vector = Vector3D(0.0f, 0.0f, -thrust);
}

// Aero_ComputeLiftAndSideForce_75E7C
void WOGPlane::computeLift() {
    if (!this->wog_loaded) {
        SCJetpPlane::computeLift();
        return;
    }
    float V = sqrtf(this->vx * this->vx + this->vy * this->vy + this->vz * this->vz);
    if (V < 0.5f) {
        this->alpha_deg = 0.0f;
        this->beta_deg = 0.0f;
        this->alpha_eff_deg = 0.0f;
        this->ae = 0.0f;
        this->dynamic_pressure = 0.0f;
        this->lift_force = 0.0f;
        this->lift_vector = Vector3D(0.0f, 0.0f, 0.0f);
        this->side_vector = Vector3D(0.0f, 0.0f, 0.0f);
        this->wing_stall = 0;
        return;
    }
    this->alpha_deg = -RAD_TO_DEG * (this->vy / V);
    this->beta_deg = -RAD_TO_DEG * (this->vx / V);
    // Aero_DynamicPressure_75930 : ½ v² × densité de AIRDENS.TBL à l'altitude
    this->dynamic_pressure = 0.5f * this->airDensity(this->y) * V * V;

    float stall = (float)this->wog_jdyn->stall_alpha_deg;
    float limit = stall + LIFT_ALPHA_MARGIN_DEG;
    float alpha = this->alpha_deg + FIXED_INCIDENCE_DEG;
    bool player = this->isPlayer();

    bool hardStall = false;
    if (this->option_realistic_stall && player) {
        if (fabsf(alpha) > limit && this->y > STALL_MIN_ALTITUDE_M) {
            hardStall = true;
            if (!this->stalled && !this->structure_broken) {
                printf("WOGPlane: Stalling\n");
            }
        } else if (this->stalled && !this->structure_broken) {
            printf("WOGPlane: Recovered From Stall\n");
        }
    }
    this->stalled = hardStall;
    this->wing_stall = hardStall ? 1 : 0;

    Vector3D lift(0.0f, 0.0f, 0.0f);
    if (!hardStall) {
        alpha = (std::clamp)(alpha, -limit, limit);
        // au-delà du décrochage la portance retombe ; côté négatif le code n'a pas la division par 2
        if (alpha > stall) {
            alpha = stall + (stall - alpha) / 2.0f;
        } else if (alpha < -stall) {
            alpha = -2.0f * stall - alpha;
        }
        float coefficient = this->wog_jdyn->lift_slope * alpha + this->wog_jdyn->lift_at_zero;
        this->lift_force = coefficient * this->dynamic_pressure * this->wog_gain_wing;
        Vector3D direction(0.0f, -this->vz, this->vy);
        direction.Normalize();
        lift = direction * this->lift_force;
    } else {
        this->lift_force = 0.0f;
    }
    this->alpha_eff_deg = alpha;
    this->ae = alpha;
    this->lift_vector = lift;

    // force latérale : (champ 17 / 8) × β × q ; nulle au-delà de la borne si l'option est active (joueur)
    Vector3D side(0.0f, 0.0f, 0.0f);
    bool sideStall = this->option_realistic_stall && player && fabsf(this->beta_deg) > limit;
    if (!sideStall) {
        float sideForce = (this->wog_jdyn->lift_at_zero / 8.0f) * this->beta_deg * this->dynamic_pressure;
        Vector3D direction(-this->vz, 0.0f, this->vx);
        direction.Normalize();
        side = direction * sideForce;
    }
    this->side_vector = side;
    this->Lmax = stall;
    this->Lmin = -stall;
}

// Aero_ComputeDrag_7621C : D = q × [ k(1 + |α|/2 + α²/16) + k(1 + |β|/2 + β²/16)/8 + ATMO ], plus le frottement au sol
void WOGPlane::computeDrag() {
    if (!this->wog_loaded) {
        SCJetpPlane::computeDrag();
        return;
    }
    float limit = (float)this->wog_jdyn->stall_alpha_deg + DRAG_ALPHA_MARGIN_DEG;
    float alpha = this->alpha_deg + FIXED_INCIDENCE_DEG;
    if (alpha > 90.0f) {
        alpha -= 180.0f;
    } else if (alpha < -90.0f) {
        alpha += 180.0f;
    }
    alpha = (std::clamp)(alpha, -limit, limit);
    float beta = this->beta_deg;
    if (beta > 90.0f) {
        beta -= 180.0f;
    } else if (beta < -90.0f) {
        beta += 180.0f;
    }
    beta = (std::clamp)(beta, -limit, limit);

    float k = this->wog_jdyn->incidence_drag_k;
    float alphaTerm = k + k * fabsf(alpha) / 2.0f + k * alpha * alpha / 16.0f;
    float betaTerm = k + k * fabsf(beta) / 2.0f + k * beta * beta / 16.0f;
    this->Cd = alphaTerm + betaTerm / 8.0f + this->parasite_drag;
    this->drag_force = this->Cd * this->dynamic_pressure;

    if (this->on_ground) {
        float friction = this->wog_jdyn->ground_friction_n;
        if ((float)(this->thrust / 10) > GROUND_FRICTION_NOTCH) {
            friction *= GROUND_FRICTION_HIGH;
        } else {
            friction *= GROUND_FRICTION_LOW;
        }
        float forwardSpeed = -this->vz;
        if (forwardSpeed >= 0.0f && forwardSpeed < 1.0f) {
            friction *= forwardSpeed;
        }
        this->drag_force += friction;
    }

    float V = sqrtf(this->vx * this->vx + this->vy * this->vy + this->vz * this->vz);
    if (V > 0.01f) {
        Vector3D direction(this->vx / V, this->vy / V, this->vz / V);
        this->drag_vector = direction * (-this->drag_force);
    } else {
        this->drag_vector = Vector3D(0.0f, 0.0f, 0.0f);
    }
}

// Aero_PitchCommand_7672C, Aero_YawCommand_76B40, Aero_AttitudeServo_75A38, Aero_RollCommand_76898, et le bloc
// « au sol » de PhysicsTicks_789EC. Manche et palonnier normalisés à ±1 comme dans SCJetpPlane::processInput.
void WOGPlane::processInput() {
    if (!this->wog_loaded) {
        SCJetpPlane::processInput();
        return;
    }
    float dt = GameTimer::getInstance().getDeltaTime();
    if (dt <= 0.0f) {
        dt = 1.0f / ORIGINAL_FPS;
    }
    float refY = 150.0f;
    float refX = 200.0f;
    RSScreen &scr = RSScreen::instance();
    if (scr.height > 2) {
        refY = scr.height / 2.0f;
    }
    if (scr.width > 2) {
        refX = scr.width / 2.0f;
    }
    this->elevator = (std::clamp)(-(this->control_stick_y / refY), -1.0f, 1.0f);
    this->rollers = (std::clamp)(-(this->control_stick_x / refX), -1.0f, 1.0f);
    if (this->stick_normalized) {
        this->elevator = (std::clamp)(-this->stick_norm_y, -1.0f, 1.0f);
        this->rollers = (std::clamp)(-this->stick_norm_x, -1.0f, 1.0f);
    }
    float pedal = (std::clamp)(this->rudder / 10.0f, -1.0f, 1.0f);
    float V = sqrtf(this->vx * this->vx + this->vy * this->vy + this->vz * this->vz);
    bool player = this->isPlayer();
    float bankDeg = this->signedTenths(this->roll);
    float pitchDeg = this->signedTenths(this->pitch);

    // consigne d'incidence : manche × champ 19 × gain de la gouverne de profondeur
    float alphaCommand = -this->elevator * (float)this->wog_jdyn->max_alpha_command_deg * this->wog_gain_elevator;
    // effet gyroscopique, en vol, avion du joueur
    if (this->option_gyroscopic && player && !this->on_ground) {
        float cosBank = cosf(bankDeg / RAD_TO_DEG);
        float cosPitch = cosf(pitchDeg / RAD_TO_DEG);
        alphaCommand += GYROSCOPIC_FACTOR * this->wog_jdyn->gyroscopic * cosBank * cosBank * cosPitch;
    }
    this->alpha_command_deg = alphaCommand;

    // consigne de dérapage : palonnier × champ 20 × gain de la dérive ; lacet induit par le roulis (joueur)
    float betaCommand = pedal * (float)this->wog_jdyn->max_beta_command_deg * this->wog_gain_rudder;
    if (this->option_coupling && player) {
        betaCommand -= this->roll_speed * this->wog_jdyn->roll_yaw_coupling;
    }

    // servo d'attitude, celui de STRIKE.EXE : q' = q × STBL / 100
    float qServo = this->dynamic_pressure * this->stability_gain / 100.0f;
    if (qServo < 0.0f) {
        qServo = 0.0f;
    }
    float servoStep = (std::min)(ORIGINAL_FPS * dt, 1.0f);
    float maxAccel = SERVO_ACCEL_GAIN * qServo * dt;

    float errPitch = alphaCommand - this->alpha_deg;
    float targetPitchRate = copysignf(SERVO_SQRT_GAIN * sqrtf(qServo * fabsf(errPitch)), errPitch);
    this->pitch_speed += (std::clamp)((targetPitchRate - this->pitch_speed) * servoStep, -maxAccel, maxAccel);

    float errYaw = betaCommand - this->beta_deg;
    float targetYawRate = copysignf(SERVO_SQRT_GAIN * sqrtf(qServo * fabsf(errYaw)), errYaw);
    // même chiralité que SCJetpPlane::processInput (Z-up du jeu → Y-up)
    targetYawRate = -targetYawRate;
    this->yaw_speed += (std::clamp)((targetYawRate - this->yaw_speed) * servoStep, -maxAccel, maxAccel);

    // roulis
    float rollTarget = 0.0f;
    if (this->on_ground) {
        // au sol : l'inclinaison est ramenée à 0 ; le facteur AEAE4h d'EGLORY.EXE n'est pas lu, pris ici à 1 / dt
        rollTarget = -bankDeg / dt;
    } else {
        rollTarget = this->maxRollRate() * this->rollers * this->wog_gain_aileron;
    }
    float rollLimit = this->wog_jdyn->roll_rate_step_dps;
    if (player && !this->on_ground) {
        if (!this->stalled) {
            this->spin_timer = 0.0f;
        } else if (this->spin_timer < SPIN_DURATION_S) {
            this->spin_timer += dt;
            rollTarget = rollTarget - SPIN_YAW_FACTOR * this->yaw_speed + this->roll_speed * SPIN_ROLL_FACTOR;
        }
    } else {
        this->spin_timer = 0.0f;
    }
    if (!this->on_ground && this->option_coupling) {
        // dièdre : vitesse latérale (corps) × champ 26
        float dihedral = this->vx * this->wog_jdyn->dihedral;
        if (this->stalled) {
            dihedral *= STALL_DIHEDRAL_SCALE;
            float spin = this->roll_speed;
            float spinLimit = this->wog_jdyn->max_roll_rate_dps / 4.0f;
            if (spin > spinLimit) {
                spin = spinLimit;
            }
            dihedral += spin * this->wog_jdyn->roll_yaw_coupling * SPIN_COUPLING_SCALE;
        }
        rollTarget -= dihedral;
    }
    if (!this->on_ground && this->option_engine_torque) {
        float throttle = this->throttleFraction();
        float margin = throttle * this->wog_jdyn->torque_roll_margin;
        if (rollTarget < 0.0f) {
            rollLimit -= margin;
        } else {
            rollLimit += margin;
        }
        rollTarget += throttle * this->wog_jdyn->torque_roll;
    }
    // le champ 6 borne l'écart de vitesse de roulis à chaque tic du jeu ; ramené ici à dt avec la fréquence du tic
    // de SCJetpPlane
    float rollStep = (std::clamp)(rollTarget - this->roll_speed, -rollLimit * dt * ORIGINAL_FPS, rollLimit * dt * ORIGINAL_FPS);
    this->roll_speed += rollStep;

    // au sol : lacet au palonnier (ou au manche) × vitesse / 4 ; assiette ramenée vers le champ 27 sous le champ 28
    if (this->on_ground) {
        float steer = pedal;
        if (steer == 0.0f) {
            steer = this->rollers;
        }
        this->yaw_speed = steer * V / GROUND_YAW_DIVISOR;
        if (V < this->wog_jdyn->ground_attitude_speed_ms) {
            float diff = this->wog_jdyn->ground_attitude_deg - pitchDeg;
            diff = (std::clamp)(diff, -GROUND_ATTITUDE_STEP_DEG, GROUND_ATTITUDE_STEP_DEG);
            this->pitch_speed = diff * ORIGINAL_FPS;
        }
    }

    this->elevation_speedf = this->pitch_speed;
    this->azimuth_speedf = this->yaw_speed;
}

// PhysicsTicks_789EC : casse au-delà de la vitesse à ne pas dépasser ou du facteur de charge (joueur, option) ; sinon
// vitesse bornée au champ 30 (au double après la casse)
void WOGPlane::checkStructure() {
    float speed = this->velocity.Length();
    float maxG = (float)this->wog_jdyn->max_g;
    float load = (this->lift_force * this->inverse_mass) / G_SI;
    if (this->option_structural_damage && this->isPlayer() && !this->structure_broken) {
        if (speed > this->wog_jdyn->never_exceed_speed_ms || load > maxG || load < NEGATIVE_G_FACTOR * maxG) {
            this->breakStructure();
        }
        return;
    }
    float limit = this->wog_jdyn->never_exceed_speed_ms;
    if (this->structure_broken) {
        limit *= 2.0f;
    }
    if (speed > limit && speed > 0.0f) {
        this->velocity = this->velocity * (limit / speed);
    }
}

void WOGPlane::breakStructure() {
    for (size_t i = 0; i < STRUCTURE_COMPONENT_COUNT; i++) {
        for (auto &system : this->object->entity->sysm) {
            for (auto &sub_system : system.second) {
                if (sub_system.first != STRUCTURE_COMPONENTS[i]) {
                    continue;
                }
                float strength = (float)sub_system.second;
                float damage = floorf(strength * STRUCTURE_DAMAGE_FRACTION);
                if (damage < 1.0f) {
                    damage = 1.0f;
                }
                auto &health = this->system_health[system.first];
                if (health.find(sub_system.first) == health.end()) {
                    health[sub_system.first] = sub_system.second;
                }
                float current = (float)health[sub_system.first];
                if (current <= damage) {
                    health[sub_system.first] = 0;
                } else {
                    health[sub_system.first] = (uint16_t)(current - damage);
                }
            }
        }
    }
    this->structure_broken = true;
    printf("WOGPlane: Your Wings Tear\n");
}

// Aero_GroundContactTest_76CE4 : type du sol sous l'avion
bool WOGPlane::landableGround() {
    WOGArea *wogArea = dynamic_cast<WOGArea *>(this->area);
    if (wogArea == nullptr) {
        return true;
    }
    int column = (int)floorf(this->x / WOGArea::GRID_STEP + WOGArea::GRID_SIDE / 2);
    int row = (int)floorf(this->z / WOGArea::GRID_STEP + WOGArea::GRID_SIDE / 2);
    uint8_t ground = 0;
    uint8_t texture = 0;
    if (!wogArea->gridCell(row, column, ground, texture)) {
        return false;
    }
    uint8_t type = texture;
    if (texture == WOGArea::NO_TEXTURE) {
        type = ground & 0x0F;
    }
    if (type == LANDABLE_GROUND_1 || type == LANDABLE_GROUND_2 || type == LANDABLE_GROUND_3) {
        return true;
    }
    if (type >= LANDABLE_RANGE_1_MIN && type <= LANDABLE_RANGE_1_MAX) {
        return true;
    }
    if (type >= LANDABLE_RANGE_2_MIN && type <= LANDABLE_RANGE_2_MAX) {
        return true;
    }
    return false;
}

// Aero_GroundContactTest_76CE4 : vitesses et attitude ; limites doublées avec l'atterrissage facile (joueur)
bool WOGPlane::groundContactAllowed() {
    float scale = 1.0f;
    if (this->option_easy_landing && this->isPlayer()) {
        scale = 2.0f;
    }
    float sink = -this->velocity.y;
    float horizontal = sqrtf(this->velocity.x * this->velocity.x + this->velocity.z * this->velocity.z);
    float bankDeg = this->signedTenths(this->roll);
    float pitchDeg = this->signedTenths(this->pitch);
    if (sink >= this->wog_jdyn->ground_max_sink_ms * scale) {
        return false;
    }
    if (fabsf(bankDeg) >= this->wog_jdyn->ground_max_bank_deg * scale) {
        return false;
    }
    if (pitchDeg >= this->wog_jdyn->ground_max_nose_up_deg * scale) {
        return false;
    }
    if (pitchDeg <= -(float)this->wog_jdyn->ground_max_nose_down_deg * scale) {
        return false;
    }
    if (horizontal >= this->wog_jdyn->ground_max_speed_ms * scale) {
        return false;
    }
    if (this->structure_broken) {
        return false;
    }
    return this->landableGround();
}

// SCJetpPlane::checkStatus, avec le contact de Wings of Glory à la place de la piste
void WOGPlane::checkStatus() {
    if (!this->wog_loaded) {
        SCJetpPlane::checkStatus();
        return;
    }
    this->checkStructure();
    if (this->y > this->groundlevel + 1.0f) {
        if (!this->takeoff) {
            this->takeoff = true;
            this->landed = false;
        }
        this->on_ground = FALSE;
    } else if (this->y <= this->groundlevel + 0.5f) {
        if (this->object->alive == 0) {
            this->status = MEXPLODE;
        }
        if (this->on_ground || this->groundContactAllowed()) {
            if (!this->on_ground) {
                this->playTouchDown();
            }
            if (fabsf(this->vz) < 5.0f && this->thrust < 20) {
                this->thrust = 0;
                this->vx = 0.0f;
                this->vy = 0.0f;
                this->vz = 0.0f;
                if (this->takeoff) {
                    this->landed = true;
                }
            }
        } else {
            this->velocity = Vector3D(0.0f, 0.0f, 0.0f);
            this->vx = 0.0f;
            this->vy = 0.0f;
            this->vz = 0.0f;
            this->makeCrashCrater();
            this->crached = true;
            this->object->alive = 0;
        }
        this->on_ground = TRUE;
    }
    if (this->fuel_kg <= 0.0f || this->oil <= 0.0f) {
        this->thrust = 0;
    }
}

// PhysicsTicks_789EC : carburant = champ 2 × manette + fuite ; huile = fuite seule
void WOGPlane::burnFuelAndOil(float dt) {
    if (this->fuel_kg > 0.0f && this->oil > 0.0f) {
        float burn = 0.0f;
        if (!this->option_unlimited_fuel) {
            burn = this->wog_jdyn->fuel_burn_kg_s * this->throttleFraction();
        }
        this->fuel_kg -= (burn + this->fuel_leak_kg_s) * dt;
        if (this->fuel_kg <= 0.0f) {
            this->fuel_kg = 0.0f;
            if (this->isPlayer()) {
                printf("WOGPlane: Out of Fuel\n");
            }
        }
    }
    if (this->oil > 0.0f && this->oil_leak > 0.0f) {
        this->oil -= this->oil_leak * dt;
        if (this->oil < 0.0f) {
            this->oil = 0.0f;
        }
    }
    this->fuel = (int)this->fuel_kg;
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
    }
}
```

### `wings_of_glory/WOGMission.h` (déclarations changées)

```cpp
    // objets de Wings of Glory (WOGEntity)
    RSEntity *createEntity() override;
    // l'avion d'un objet : WOGPlane, le modèle de vol d'EGLORY.EXE
    SCPlane *createPlane(MISN_PART *part);
```

### `wings_of_glory/WOGMission.cpp` : `createEntity` et `createPlane`

```cpp
// Objets de Wings of Glory : JDYN de 98 octets et THRS en chevaux (WOGEntity).
RSEntity *WOGMission::createEntity() {
    return new WOGEntity();
}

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
    if (wogEntity != nullptr && wogEntity->wog_jdyn != nullptr) {
        maxG = (float)wogEntity->wog_jdyn->max_g;
        fuelKg = wogEntity->wog_jdyn->fuel_kg;
        rollRate = wogEntity->wog_jdyn->max_roll_rate_dps;
        pitchRate = (float)wogEntity->wog_jdyn->max_alpha_command_deg;
    }
    return new WOGPlane(maxG, -maxG / 2.0f, 40.0f, 60.0f, pitchRate, rollRate, entity->wing_area, (float)entity->weight_in_kg, fuelKg, 0.0f, halfSpan, 0.83f, 0, this->area, part->position.x, part->position.y, part->position.z);
}
```

### `realspace/RSEntity.h` (les deux déclarations rendues virtuelles)

```cpp
    virtual void parseREAL_OBJT_JETP_DYNM_THRS(uint8_t *data, size_t size);
    virtual void parseREAL_OBJT_JETP_DYNM_JDYN(uint8_t *data, size_t size);
```
