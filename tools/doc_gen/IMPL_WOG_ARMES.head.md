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
- **Tic :** le refroidissement de 12/256 par tic est ramené à `dt` avec 25 tics par seconde, la fréquence de
  `SCJetpPlane`. Celle de `GLORY.EXE` n'est pas lue.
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
