# Wings of Glory : IA dans libRealSpace

À lire avec `WOG_IA.md`, qui décrit les réglages lus dans `EGLORY.EXE`. Ici : ce qui est porté, où, et le code entier.

## 1. Ce qui est porté

| Réglage d'`EGLORY.EXE` | Où dans libRealSpace |
|---|---|
| distances de `NUMS` (7 entiers, octets 0 à 27) | `WOGIntel`, recopiées dans le `RSIntel intel` de la mission (`range_gun` = 200 m, `range_medium`, `range_far`, `range_close`, `range_long`, `range_ground`, `unknown_range`) |
| dernier octet de `NUMS` | `RSIntel::status_flag`, même place que dans le `NUMS` de Strike Commander (correspondance supposée) |
| en-tête de Strike absent de Wings of Glory (formation…) | valeurs du `INTEL.IFF` de Strike Commander, provisoires (choix de Rémi : « comme dans Strike ») |
| classe d'habileté (`FL` : 0 à 6, 7 à 12, 13 et plus) | `WOGProf::skillClass`, calculée après `applyDifficulty` |
| dixième octet d'`ATRB` | `WOGProf::atrb_extra` (rangé ; rôle non établi) |
| vitesse de poursuite par classe (65, 85, 95 m/s) | `jdyn->ai_speed_max` de l'avion (`WOGMission::applyIntel`) |
| champ 31 de `JDYN` | `jdyn->ai_speed_min` |
| champ 31 + 5 m/s (QuickTurn, vol sur trajet) | `jdyn->ai_speed_cruise` (choix de Rémi : QuickTurn sur `ai_speed_cruise`, sans le × 3 des pilotes d'habileté > 16) |
| altitude plancher par classe (100 m) | `WOGBrain::floorAltitude` (sol + plancher) et `WOGBrain::tooLow` (sous le plancher : PullUp) |
| masque de réaction (7 si `FL` < 6, sinon 3) | `WOGBrain` : `retarget.mask` (Strike Commander : 15, 7 ou 3) |
| débattement des manches par classe (6, 11, 16 sur 16) | `WOGPlane::limitAIStick`, appelée par `WOGPlane::processInput` pour un avion de l'IA |
| inclinaison visée par classe (45, 60, 80°) | `WOGPilot::CmdRollTo` |

Les vitesses sont rangées dans la structure `JDYN` de Strike Commander de l'avion. `SCAIBrain` et `SCPilot` lisent cette
structure (`interceptSpeed`, `ReferenceSpeed`, `buildCombatContext`…). Chaque objet de mission a sa propre `WOGEntity`
(`LoadEntity` en crée une par objet) : les vitesses sont donc propres à l'avion et à son pilote.

## 2. Limites

- **Manches :** ceux de `SCPilot` sont des membres privés, et la conduite automatique (`guidanceSolution`, privée) les
  écrit sans passer par `CmdPitchStick` / `CmdRollStick`. Le débattement est donc borné à l'entrée de l'avion
  (`WOGPlane::processInput`), là où arrivent tous les manches de l'IA.
- **Inclinaison :** elle n'est bornée que pour les ordres `CmdRollTo`. L'inclinaison que choisit `guidanceSolution`
  n'est pas bornée.
- **Code de l'IA :** les manœuvres, `MVRS` et `GOAL` restent ceux de Strike Commander. Le code de manœuvre
  d'`EGLORY.EXE` n'est pas porté.

## 3. Fichiers

| Fichier | Nature |
|---|---|
| `realspace/RSProf.h` | `parsePROF__AI_ATRB` rendue virtuelle |
| `strike_commander/SCMission.h` | `LoadProfile` rendue virtuelle |
| `strike_commander/SCAIBrain.h` | `floorAltitude` et `tooLow` rendues virtuelles |
| `strike_commander/SCPilot.h` | `CmdRollTo` rendue virtuelle |
| `wings_of_glory/WOGIntel.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGProf.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGBrain.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGPilot.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGMission.h`, `.cpp` | `WOGIntel`, `LoadProfile`, `intelOf`, `applyIntel` ; `WOGBrain` et `WOGPilot` créés à la place de `SCAIBrain` et `SCPilot` |
| `wings_of_glory/WOGPlane.h`, `.cpp` | `limitAIStick` |

Tout est compilé avec la bibliothèque et `neowog_r4` (branche r4nkine). Pas d'essai, comme demandé.

## 4. Code
