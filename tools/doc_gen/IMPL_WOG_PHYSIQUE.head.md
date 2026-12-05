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
| 6 | i32 | `roll_rate_step_dps` | écart maximal de vitesse de roulis par tic (°/s) | ÷ 256 | 49 | 70 | 48 | 48 | 63 |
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
  - sous le champ 28, l'assiette est ramenée vers le champ 27 d'au plus 1° par tic.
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
  - fuite d'huile = 1/65536 de la quantité pleine par seconde si `OILLINE` est détruit.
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

- **Fréquence du tic :** celle de `GLORY.EXE` n'est pas lue. Les quantités « par tic » (champ 6, pas d'assiette au sol)
  sont ramenées à `dt` avec la fréquence de 25 images par seconde de `SCJetpPlane`.
- **Roulis au sol :** le facteur de l'adresse AEAE4h n'est pas lu ; il est pris à 1 / dt.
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
