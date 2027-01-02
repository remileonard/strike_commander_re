# Wings of Glory : IA dans libRealSpace

À lire avec `WOG_IA.md`, qui décrit les réglages lus dans `EGLORY.EXE`. Ici : ce qui est porté, où, et le code entier.

Le code recopié ici est antérieur au passage du modèle de vol en unités par seconde et à
`WOGPilot::rollStickFromError` (2027-01-02, voir `IMPL_WOG_PHYSIQUE.md`) : les fichiers de libRealSpace font foi.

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

### Tir à la mitrailleuse (2027-01-02)

`WOGBrain::behaviorSelector` remplace la règle de tir de Strike Commander (`SCAIBrain::behaviorSelector`, rendue virtuelle).

1. L'attaque commence quand la cible est à 350 m au plus et le point à viser à 30° au plus du nez. L'avion doit être
   au-dessus du plancher de sa classe et avoir une mitrailleuse chargée.
2. Elle dure 2 secondes au plus. `WOGPilot::FlyTo` (virtuelle) tourne le nez à chaque image vers le point à viser
   (`WOGPilot::gunLead`), selon le temps écoulé.
3. Le tir part quand la cible est à portée et que l'écart est permis. La rafale finie, une nouvelle attaque peut commencer.
4. La conduite (`WOGPilot::steer`) vise le même point. Un pilote moyen ou un as dont la visée n'est pas bonne suit le manche de sa cible.

| Classe | Portée | Écart permis | Rotation du nez | Durée de la rafale |
|---|---|---|---|---|
| débutant | 350 m | 1500° / distance en mètres | 10°/s | 0,5 s |
| moyen | 300 m | 1000° / distance en mètres | 30°/s | 0,33 s |
| as | 275 m | 500° / distance en mètres | 60°/s | 0,25 s |

- Une fois la cible dans l'écart permis, la rotation est divisée par 8. Exception : un pilote dont `FL` dépasse 16 tourne
  à 75°/s, sans réduction.
- Durée des rafales : les sources la comptent en images (6, 4 et 3). Les secondes du tableau sont un choix, pour
  12 images par seconde.
- Avec l'ordre `OP_SET_OBJ_DESTROY_TARGET`, une manœuvre en cours n'empêche plus l'attaque (`WOGBrain::runGoalSelectors`).
- Dans un nuage, pas de tir au-delà du quart de la portée de mitrailleuse (voir « Nuages »).

### Décollage (2027-01-02)

`WOGBrain::takeoffOrder` remplace celui de Strike Commander (`SCAIBrain::takeoffOrder`, rendue virtuelle). Source : `TAKEOFF.CPP`.

| Étape | Ce que fait l'avion | Fin de l'étape |
|---|---|---|
| roulage | vitesse = accélération de `TOFF` × temps, dans l'axe de la piste | vitesse de rotation de `TOFF` dépassée |
| rotation | manche à fond (16 sur 16) vers l'assiette de `TOFF`, neutre à moins de 2° | plus de 5 m de hauteur |
| transition | manche neutre | tick suivant |
| fin de montée | manche poussé à fond tant que le nez dépasse 15° | nez à 15° ou moins |

- Gaz : cran 6 sur 10. `TakeOff` demande 10, puis `AIPilot::steer`, appelée après, remet 6.
- Le quatrième nombre de `TOFF` est lu par la source, sans usage vu dans `TAKEOFF.CPP`.
- Le débattement du manche par classe ne s'applique pas pendant le décollage.
- Pas d'évitement de collision pendant un ordre de décollage ou d'atterrissage (`WOGBrain::collisionCourse`).
- Décollage fini : le `GOAL` suivant prend la main (`WOGBrain::executeGoalAction`).
- Écart : la hauteur de 5 m est mesurée depuis le sol ; la source compare l'altitude.

Compilé, tests unitaires passés ; pas essayé en jeu.

### Conduite et manœuvres de combat (2027-01-02)

Sources : `AISTICK.CPP`, `MANEUVER.CPP`, `AIAVOID.CPP`, et `AIPilot::fly` et `AIPilot::combat` dans `AIBEHAV.CPP`.

**Conduite.** `WOGPilot::readState` lit l'état de l'avion au début du tick. La manœuvre en cours écrit ce qu'elle veut dans `WOGSteering` (point visé, assiette, inclinaison, vitesse). `WOGPilot::steer` en déduit les manches et les gaz, et `WOGPilot::FlyTo` les envoie à chaque image. Le débattement de la classe est appliqué là, et plus par `WOGPlane::limitAIStick`.

| Écart de vitesse (voulue moins réelle) | Cran des gaz |
|---|---|
| plus de 5 m/s | 10 |
| de −5 à 5 m/s | 6 |
| de −9 à −6 m/s | 1 |
| −10 m/s ou moins | 0 |

**Manœuvres** (`WOGManeuvers.h`, `.cpp`), notées par `WOGBrain::startBestManeuver`, sans hasard ; la première du tableau gagne à note égale.

| Manœuvre | Numéro | Note | Condition | Durée |
|---|---|---|---|---|
| `WOGManeuverPullUp` | 14 | 10 | 100 m/s ou plus, ou sous le plancher sans monter | 6 s |
| `WOGManeuverHandleStall` | 15 | 10 | décroché, ou vitesse minimale et nez en l'air | 8 s |
| `WOGManeuverBustBalloon` | 23 | 5 | la cible est un ballon | 2 s, puis 10 s au dégagement |
| `WOGManeuverPursuit` | 7 | 5 | la cible est un avion | 2 s |

`WOGManeuverQuickTurn` (20) n'est pas notée : elle part quand un avion est à moins de 40 m, maintenant, dans 1,5 s ou dans 3 s, et dure 2 s.

- Les numéros du `MVRS` des profils ne sont plus joués.
- `WOGBrain::think` remplace l'enchaînement de `SCAIBrain::topLevelThink` : plus d'alerte de menace, ni de réflexes de Strike Commander.
- Une manœuvre en descente sous 65 m est abandonnée, sauf `PullUp`.
- L'attaque à la mitrailleuse ne termine plus la poursuite en cours : elle reprend ensuite.
- Un ballon est choisi comme les autres cibles ; `BustBalloon` est alors la manœuvre retenue.
- L'évacuation d'un avion endommagé à plus de 80 % venait des manœuvres 14 et 15 de Strike Commander : elle n'est plus déclenchée. Aucune décision d'évacuer n'a été vue dans les fichiers d'IA lus.

Restes connus :
- `Ditchem` (24) : non portée. Elle n'est créée que pour un numéro 24 du `MVRS`, et aucun des 20 profils ne le contient.

Pendant une attaque à la mitrailleuse en navigation, le pilote automatique reste engagé comme dans la source : le nez tourne vers la cible, la route reprend ensuite.

Compilé, tests unitaires passés ; pas essayé en jeu.

### Choix de la cible et réactions (2027-01-02)

Sources : `AITARGET.CPP` (`selectTarget`), `AIAVOID.CPP` (`reactToThreat`), `AIBEHAV.CPP` (`fly`, `hit`), `AIMSG.CPP` (`notify`, `orderActive`, `groundOrders`).

**Candidats** (`WOGBrain::isCandidate`) : les objets présents d'un autre camp, sauf les neutres (camp 0). Une cible au sol compte seulement s'il reste des bombes. Un pilote dont le `FL` du fichier vaut 1 ou moins ne choisit ni avion ni ballon.

**Notes** (`WOGBrain::acquireBestThreat`) : la meilleure gagne, la première en cas d'égalité, sans hasard.

| Cible | Condition | Points |
|---|---|---|
| avion | à portée de mitrailleuse (200 m), son nez à moins de 45° de moi | 40 |
| avion | à portée de mitrailleuse, autre angle | 10 |
| avion | plus de 1 500 m | −10 |
| avion | moins de 250 m | 10 |
| avion | de 250 à 499 m | 5 |
| avion | le tireur de la dernière balle ou bombe reçue | 10 |
| avion | déjà la cible | 15 |
| avion | la cible donnée par le chef ou la réaction | 10 |
| avion | la cible de l'ordre de mission | 25 |
| avion | le joueur, à plus de 1 000 m | 50 |
| ballon | moins de 500 m | 15 |
| ballon | de 500 à 1 500 m | 10 |
| ballon | plus de 1 500 m | 5 |
| ballon | la cible de l'ordre de mission | 25 |
| sol | pièce armée | 8 |
| sol | autre objet | 3 |
| sol | à moins de 5 000 m (`INTEL.IFF`) | 3 |
| sol | déjà la cible | 5 |
| sol | la cible donnée par le chef ou la réaction | 10 |
| sol | la cible de l'ordre de mission | 60 |

- Un avion à plus de 140° du nez et plus bas est écarté, sauf pour un as, si c'est déjà la cible, ou si un ailier vient d'interroger ce chef et qu'il n'est pas attaqué.
- Sans candidat, un avion ennemi choisit le joueur.

**Réaction** (`WOGBrain::engageAttackerReaction`) : une cible est choisie dès qu'un coup est reçu, sinon une fois toutes les 4 s (8 s si `FL` est inférieur à 6). Le pilote réagit s'il est touché, ou si cette cible est à plus de 150° de son nez, à moins de 200 m et orientée comme lui à 30° près. Il abandonne alors sa navigation et combat. Un ailier qui suit son chef attaque seulement si le chef n'est pas le joueur, ou si cet avion le prend pour cible.

**Ordres** : `DESTROY_TARGET` et la chasse dans une zone passent par le même choix, avec le bonus de la cible de mission. L'ordre de détruire une cible au sol se termine quand il n'y a plus de bombes.

**Experts** (`FL` du fichier au-dessus de 16 : `ERICH`, `ULRICH`, `ULRICH2`) : dès que l'un d'eux reçoit un ordre de point de passage, tous ceux de la mission cessent d'éviter les collisions et de réagir aux attaquants, jusqu'à la fin de la mission (`WOGMission::experts_ignore_threats`). Le tir des experts utilise lui aussi le `FL` du fichier, avant la réduction par la difficulté.

**Joueur visé** : un ennemi qui a le joueur dans sa ligne de mire est signalé (`player_tail_seen`), dans la poursuite et dans le tir.

Restes connus :
- dans la source, le même drapeau des experts fait voler le pilote automatique plus vite : à voir avec `AUTOPILT.CPP` ;
- les trois drapeaux posés quand le joueur touche un avion (`evtPlayerHitMarked`, `evtPlayerHitFriend`, `evtPlayerRammed`) ne sont pas portés : ils sont écrits et recopiés à chaque image, aucune lecture de leur copie n'a été trouvée dans `source/eglory.asm` ;
- le GOAL 5 (`goalRejoin`) n'est pas porté : aucun profil ne le contient.

Compilé, tests unitaires passés ; pas essayé en jeu.

### Formation (2027-01-02)

Sources : `AIORDERS.CPP` (`wingman`, `wingmanOrders`, `keepFormation`), `AIMSG.CPP` (`gotoFormation`, `formationSlot`), `M027A48.CPP` (`latchEvents`).

**Poste** (`WOGBrain::formationOffset`) : le côté, l'avant et le haut viennent du chunk `PART` ; sans ordre de script, 100 m sur le côté. Quand le poste est à moins de 500 m de hauteur, l'ailier vole au-dessus du chef, de la hauteur plancher de sa classe (100 m dans `INTEL.IFF`).

**Tenue** (`WOGBrain::keepFormation`) : l'avion est tenu à son poste sans passer par le modèle de vol.

| Règle | Valeur |
|---|---|
| prise de la formation | moins de 4 longueurs de poste, et moins de 15° d'écart avec le cap du chef |
| perte de la formation | plus de 4 longueurs de poste |
| retard sur la route du chef | 16 relevés, un tous les 1/8 s, soit 2 s |
| rattrapage | 20 m/s de plus que le chef |
| rattrapage, poste derrière et à plus de 750 m | 50 m/s de plus que le chef |
| inclinaison | suit le chef quand il tire sur le manche et que l'ailier est à 100 m ou plus, sinon ailes à plat |

**Ralliement** (`WOGBrain::joinFormation`) : poursuite du chef s'il vole à plus de 200 m, sinon route vers lui à 75 m de hauteur.

**Rupture** (`WOGBrain::followAllyExec`) :

| Chef | Événement | Effet |
|---|---|---|
| avion de l'IA | il réagit à un attaquant | l'ailier attaque cet avion |
| joueur | une balle tirée par un autre que lui est en vol | l'ailier rompt et attaque, comme avec l'ordre « break formation », jusqu'à l'ordre « build formation » |
| joueur | il a attaqué un allié | l'ailier le quitte et le prend pour cible |

- Un ailier en formation ne réagit ni aux attaques ni aux collisions. Un ailier en cours de ralliement attaque l'ennemi qui vise le joueur.
- Après une attaque contre un allié, tous les avions et toutes les armes au sol présents passent à l'ennemi (`WOGMission::turnAllies`).
- Sans réglage du script, la recherche d'ennemis et l'errance se font dans un rayon de 1 500 m, à 1 500 m d'altitude et à 50 m/s (valeurs de `AISETUP.CPP`).

**Écart avec la source** : dans `EGLORY.EXE` (fonction à l'adresse 7F62Ch), un ailier chargé d'attaquer un avion (état 3) n'appelle aucune manœuvre et reste ainsi jusqu'à un ordre du joueur. Dans libRealSpace il combat, puis revient vers le chef quand la cible est détruite : écart voulu (décision de Rémi du 2027-01-02).

Compilé, tests unitaires passés ; pas essayé en jeu.

### Comparaison avec la source, comportement par comportement (2027-01-02)

« Strike » : le comportement vient encore de `SCAIBrain` ou `SCPilot`, et diffère de la source.

| Comportement | Source de Wings of Glory | libRealSpace |
|---|---|---|
| décollage | `TakeOff` | porté |
| tir à la mitrailleuse | `UseWeapons`, `aimAssist` | porté |
| manœuvres de combat | cinq fixes : `GroundAttack`, `PullUp`, `HandleStall`, `BustBalloon`, `Pursuit` | porté |
| `MVRS` | seul le numéro 24 (`Ditchem`) est reconnu ; les fichiers contiennent 3, 4, 5, 6, 13 et 23 | porté : numéros ignorés |
| notes des manœuvres | note fixe par manœuvre, sans hasard | porté |
| poursuite | `Pursuit` : point à viser et vitesse selon la distance, l'angle et la classe | porté |
| conduite (manches, gaz) | `steer` : paliers de manche, d'inclinaison et de gaz | porté ; `SCPilot` seulement pour rejoindre l'axe de la piste |
| remontée près du sol | `PullUp`, 6 s, choisie dans le combat | porté |
| décrochage | `HandleStall`, 8 s, choisie dans le combat | porté |
| ballons | `BustBalloon` : passe, tir, dégagement, retour | porté |
| choix de la cible | points selon distance, angle, tireur, mission | porté |
| collision | à moins de 40 m maintenant, dans 1,5 s ou 3 s ; `QuickTurn` | porté |
| avion dans la queue | à plus de 150° du nez, à portée de tir | porté |
| errance | étapes de 1000 m | porté |
| ordres de point | accomplis à 500 m dans le plan | porté |
| pilote automatique | `JetDynamics::autopilot` | porté, sauf pour rejoindre l'axe de la piste |
| formation | `keepFormation` : suit le chef avec 2 s de retard, sans passer par le modèle de vol | porté, sauf l'état 3 (l'ailier combat) |
| ralliement | `gotoFormation` | porté |
| attaque au sol | `GroundAttack` : bombes | porté |
| atterrissage | `Landing` : 30 m/s, sur rails | porté, sauf la mise en place à l'approche |

Les 19 profils qui ont un `GOAL` ont le même : ordre de mission, réaction, combat, errance (2, 1, 4, 3).
`AUTOPILT.CPP` est le saut en pilote automatique du joueur, laissé tel quel. `PILOTIN.CPP` ne contient que des fonctions de base, sans comportement de pilotage.

### Attaque au sol

`WOGManeuverGroundAttack` (`GRNDATK.CPP`) est une des cinq manœuvres du choix. Note 5 contre une cible au sol tant qu'il reste des bombes, sinon 0.

| Étape | Ce que fait l'avion |
|---|---|
| prendre du champ | trop près et cible à 30° ou plus du nez : il s'éloigne à 40 m/s |
| se tourner vers la cible | trop loin : il vole vers elle à 50 m/s |
| commencer la passe | cible à moins de 30° du nez, à portée, inclinaison sous 5° : pilote automatique vers le point à viser |
| larguer | quand la cible est à la distance que parcourra la bombe |
| suivre la bombe | assiette 5°, 40 m/s, jusqu'à ce qu'elle ait disparu |

Les deux premières étapes durent 2 s au plus, puis la cible et la manœuvre sont choisies à nouveau.

| Réglage | Habileté du fichier (`FL`) de 0 ou 1 | Habileté de 2 ou plus |
|---|---|---|
| portée de la passe | 2500 m | 1000 m |
| hauteur de la passe | celle de l'avion | 300 m au-dessus de la cible |
| largage | cinq ordres, un tous les 25 m, de 50 m avant le point calculé à 50 m après | un seul |

Erreur de largage : si un tirage de 0 à 14 dépasse l'adresse au sol (`AG`), la portée calculée est faussée de 50 − 3 × `AG` mètres, en plus ou en moins.

### Nuages

`WOGArea::inCloud` teste les nuages de la carte, ceux que R4 dessine : une position est dans un nuage si elle est dans l'un de ses ellipsoïdes. Avec NUMBER OF CLOUDS à 0, aucun nuage n'est affiché et l'IA n'en tient pas compte.

Quand le pilote ou sa cible est dans un nuage (`WOGBrain::updateCloudCover`) :

- la position de la cible vue par les manœuvres est faussée, au plus de 500 m sur X et Z et de 100 m sur Y, tirage refait à chaque calcul ;
- pas de tir au-delà du quart de la portée de mitrailleuse ;
- la poursuite est notée 9 au lieu de 5, l'attaque d'un ballon 0.

Dans la source, l'état « dans un nuage » est commun à tous les pilotes et recalculé une image sur quatre ; ici chaque pilote a le sien. Non porté : le voile gris quand la caméra est dans un nuage (`CloudLayer::fog`), qui ne touche pas l'IA.

### Navigation

Le pilote automatique de toute l'IA (ordres de point, errance, ralliement, bombardement) prend les réglages de `JetDynamics::autopilot` (`WOGPilot::autopilotRates`) :

| Réglage | Normal | Après un ordre de point à un expert | Strike Commander |
|---|---|---|---|
| virage | 5°/s | 30°/s | 20°/s |
| montée ou descente | 3 m/s | 20 m/s | 50 m/s |
| accélération | 5 m/s² | 30 m/s² | 25 m/s² |
| hauteur minimale | 150 m | 150 m | 250 m |
| vitesse | croisière de l'avion + 5 m/s | 90 m/s | celle de l'ordre |

- **Vitesse :** celle de l'ordre ne donne que le cap d'arrivée, comme dans la source.
- **Ordre de point** (`WOGBrain::pointOrder`) : accompli à 500 m dans le plan X/Z, quels que soient le cap et l'altitude.
- **Errance** (`WOGBrain::wanderLeg`) : étapes de 1000 m dans une direction au hasard, 30 s au plus.
- **Approche de la piste** : réglages de Strike, parce que ce vol n'existe pas dans la source, qui place l'avion au point d'approche.

### Atterrissage

`WOGBrain::landingOrder` (`LANDING.CPP`) : descente avec une vitesse finale de 30 m/s, nez relevé jusqu'à 20° (15° selon l'avion), arrondi, freinage de 2 m/s², arrêt. L'ordre ne se termine jamais : l'avion reste arrêté. La vitesse du chunk `LAND` n'est pas utilisée, comme dans la source.

| Mission | Objet | Avion |
|---|---|---|
| MISN-4 | 13 | `DEHAVDH4` |
| MISN-13 | 14 | `HP400` |
| MISN-22 | 13 | `BRISF2B` |
| MISN-30 | 15 | `HP400` |
| MISN-39 | 18 | `FOKKD8` |

Écarts avec la source :

- la source déplace l'avion d'un coup au point d'approche ; ici, un avion en vol rejoint l'axe de la piste par lui-même (`flyLandingApproach`). Un avion au sol est placé comme dans la source (MISN-39) ;
- la source fait rouler l'avion 3 m au-dessus du sol (centre du modèle) ; ici, l'origine de l'avion est au niveau du sol.

Compilé, tests unitaires passés ; pas essayé en jeu.

## 2. Limites

- **Manches :** ceux de `SCPilot` sont des membres privés, et la conduite automatique (`guidanceSolution`, privée) les
  écrit sans passer par `CmdPitchStick` / `CmdRollStick`. Le débattement est donc borné à l'entrée de l'avion
  (`WOGPlane::processInput`), là où arrivent les manches de `SCPilot` ; la conduite de Wings of Glory borne les siens.
- **Inclinaison :** elle n'est bornée que pour les ordres `CmdRollTo`. L'inclinaison que choisit `guidanceSolution`
  n'est pas bornée.
- **Code de l'IA :** les écarts restants sont ceux notés dans la comparaison ci-dessus (ailier qui combat, approche de la piste en vol).

## 3. Fichiers

| Fichier | Nature |
|---|---|
| `realspace/RSProf.h` | `parsePROF__AI_ATRB` rendue virtuelle |
| `strike_commander/SCMission.h` | `LoadProfile` rendue virtuelle |
| `strike_commander/SCAIBrain.h` | `floorAltitude`, `tooLow`, `takeoffOrder`, `landingOrder`, `executeGoalAction` et `followAllyExec` rendues virtuelles ; longueur d'étape d'errance dans `wanderLeg`, virtuelle, valeur inchangée |
| `strike_commander/SCPilot.h`, `.cpp` | `CmdRollTo` rendue virtuelle ; réglages du pilote automatique dans `autopilotRates`, virtuelle, valeurs inchangées |
| `wings_of_glory/WOGIntel.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGProf.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGBrain.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGPilot.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGManeuvers.h`, `.cpp` | nouveau |
| `wings_of_glory/WOGMission.h`, `.cpp` | `WOGIntel`, `LoadProfile`, `intelOf`, `applyIntel` ; `WOGBrain` et `WOGPilot` créés à la place de `SCAIBrain` et `SCPilot` |
| `wings_of_glory/WOGPlane.h`, `.cpp` | `limitAIStick` |

Tout est compilé avec la bibliothèque et `neowog_r4` (branche r4nkine). Pas d'essai, comme demandé.

## 4. Code

### Déclarations rendues virtuelles

```cpp
// realspace/RSProf.h
    virtual void parsePROF__AI_ATRB(uint8_t *data, size_t size);
// strike_commander/SCMission.h
    virtual RSProf * LoadProfile(std::string name);
// strike_commander/SCAIBrain.h
    virtual float floorAltitude();
    virtual bool tooLow();
// strike_commander/SCPilot.h
    virtual bool CmdRollTo(float bank_deg, float deadzone_deg);
```

### `wings_of_glory/WOGIntel.h`

```cpp
//
//  WOGIntel.h
//  libRealSpace
//
//  INTEL\INTEL.IFF de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md § 3, IMPL_WOG_IA.md).
//
#pragma once
#include "../strike_commander/precomp.h"

// FORM INTL : VERS (6) puis NUMS de 50 octets, lus par AI_LoadIntelTables_7CC68 d'EGLORY.EXE. Les 7 premiers entiers
// sont le bloc de distances de NUMS de Strike Commander (mêmes champs que RSIntel, en mètres entiers) ; suivent 5
// tables à une colonne par classe d'habileté (WOGProf::skillClass).
class WOGIntel {
public:
    static const int SKILL_CLASSES = 3;
    // valeur attendue du chunk VERS ; sinon le fichier est ignoré et les valeurs par défaut restent
    static const uint8_t VERSION = 6;
    // taille du chunk NUMS
    static const size_t NUMS_SIZE = 50;

    // octets 0 à 27 : distances (m), dans l'ordre des champs de RSIntel
    int32_t range_gun{ 150 };
    int32_t range_medium{ 50 };
    int32_t range_far{ 100 };
    int32_t range_close{ 10 };
    int32_t range_long{ 20 };
    int32_t range_ground{ 1500 };
    int32_t unknown_range{ 3100 };
    // octets 28 à 33 : altitude plancher (m) ; PullUp sous cette altitude
    uint16_t floor_altitude[SKILL_CLASSES];
    // octets 34 à 36 : débattement du manche en profondeur (sur 16)
    uint8_t pitch_stick[SKILL_CLASSES];
    // octets 37 à 39 : débattement du manche latéral (sur 16)
    uint8_t roll_stick[SKILL_CLASSES];
    // octets 40 à 42 : inclinaison visée en virage (°)
    uint8_t bank_deg[SKILL_CLASSES];
    // octets 43 à 48 : vitesse visée en poursuite (m/s)
    uint16_t pursuit_speed[SKILL_CLASSES];
    // octet 49 : rangé dans l'objet IA ([ia+632]) ; même place que status_flag dans le NUMS de Strike Commander
    uint8_t last_byte{ 1 };
    bool loaded{ false };

    WOGIntel();
    void InitFromRAM(uint8_t *data, size_t size);
    // remplit le RSIntel lu par SCAIBrain : distances de ce fichier ; en-tête (formation…) de Strike Commander
    void fillStrikeIntel(RSIntel &intel);

private:
    uint8_t version{ 0 };
    void parseINTL(uint8_t *data, size_t size);
    void parseINTL_VERS(uint8_t *data, size_t size);
    void parseINTL_NUMS(uint8_t *data, size_t size);
};
```

### `wings_of_glory/WOGIntel.cpp`

```cpp
//
//  WOGIntel.cpp
//  libRealSpace
//
//  INTEL\INTEL.IFF de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md § 3, IMPL_WOG_IA.md).
//
#include "WOGIntel.h"

namespace {
// valeurs par défaut d'EGLORY.EXE sans fichier (AI_LoadIntelTables_7CC68), une ligne par classe d'habileté
const uint16_t DEFAULT_FLOOR_ALTITUDE[WOGIntel::SKILL_CLASSES] = {
    300,
    200,
    100
};
const uint8_t DEFAULT_PITCH_STICK[WOGIntel::SKILL_CLASSES] = {
    8,
    12,
    16
};
const uint8_t DEFAULT_ROLL_STICK[WOGIntel::SKILL_CLASSES] = {
    8,
    10,
    16
};
const uint8_t DEFAULT_BANK_DEG[WOGIntel::SKILL_CLASSES] = {
    30,
    60,
    80
};
const uint16_t DEFAULT_PURSUIT_SPEED[WOGIntel::SKILL_CLASSES] = {
    45,
    50,
    55
};
// en-tête du NUMS de Strike Commander (INTEL.IFF de Strike), absent de celui de Wings of Glory : repris tel quel
// pour la formation, en attendant la lecture du code de formation d'EGLORY.EXE
const float STRIKE_UNKNOWN_OFFSET = -40.0f;
const int16_t STRIKE_UNKNOWN_A = 15;
const int16_t STRIKE_UNKNOWN_B = 25;
const float STRIKE_FORMATION_X = 300.0f;
const float STRIKE_FORMATION_Y = 0.0f;
const float STRIKE_FORMATION_Z = 0.0f;
const float STRIKE_UNKNOWN_VECTOR_X = 0.0f;
const float STRIKE_UNKNOWN_VECTOR_Y = 0.0f;
const float STRIKE_UNKNOWN_VECTOR_Z = -800.0f;
const float STRIKE_UNKNOWN_VALUE = 2000.0f;
} // namespace

WOGIntel::WOGIntel() {
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->floor_altitude[i] = DEFAULT_FLOOR_ALTITUDE[i];
        this->pitch_stick[i] = DEFAULT_PITCH_STICK[i];
        this->roll_stick[i] = DEFAULT_ROLL_STICK[i];
        this->bank_deg[i] = DEFAULT_BANK_DEG[i];
        this->pursuit_speed[i] = DEFAULT_PURSUIT_SPEED[i];
    }
}

void WOGIntel::InitFromRAM(uint8_t *data, size_t size) {
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["INTL"] = std::bind(&WOGIntel::parseINTL, this, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
}

void WOGIntel::parseINTL(uint8_t *data, size_t size) {
    IFFSaxLexer lexer;
    std::unordered_map<std::string, std::function<void(uint8_t * data, size_t size)>> handlers;
    handlers["VERS"] = std::bind(&WOGIntel::parseINTL_VERS, this, std::placeholders::_1, std::placeholders::_2);
    handlers["NUMS"] = std::bind(&WOGIntel::parseINTL_NUMS, this, std::placeholders::_1, std::placeholders::_2);
    lexer.InitFromRAM(data, size, handlers);
}

// VERS : un octet (Resource_ReadByte_8EF60) comparé à 6
void WOGIntel::parseINTL_VERS(uint8_t *data, size_t size) {
    if (data == nullptr || size < 1) {
        return;
    }
    this->version = data[0];
}

// NUMS : 7 × i32, 3 × u16, 3 × 3 × u8, 3 × u16, u8 (little-endian)
void WOGIntel::parseINTL_NUMS(uint8_t *data, size_t size) {
    if (data == nullptr || size < NUMS_SIZE || this->version != VERSION) {
        printf("WOGIntel: NUMS ignoré (version %d, %d octets), valeurs par défaut\n", this->version, (int)size);
        return;
    }
    ByteStream bs(data, size);
    this->range_gun = bs.ReadInt32LE();
    this->range_medium = bs.ReadInt32LE();
    this->range_far = bs.ReadInt32LE();
    this->range_close = bs.ReadInt32LE();
    this->range_long = bs.ReadInt32LE();
    this->range_ground = bs.ReadInt32LE();
    this->unknown_range = bs.ReadInt32LE();
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->floor_altitude[i] = bs.ReadUShort();
    }
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->pitch_stick[i] = bs.ReadByte();
    }
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->roll_stick[i] = bs.ReadByte();
    }
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->bank_deg[i] = bs.ReadByte();
    }
    for (int i = 0; i < SKILL_CLASSES; i++) {
        this->pursuit_speed[i] = bs.ReadUShort();
    }
    this->last_byte = bs.ReadByte();
    this->loaded = true;
}

void WOGIntel::fillStrikeIntel(RSIntel &intel) {
    intel.version = this->version;
    intel.unknown_offset = STRIKE_UNKNOWN_OFFSET;
    intel.unknown_a = STRIKE_UNKNOWN_A;
    intel.unknown_b = STRIKE_UNKNOWN_B;
    intel.formation_offset.x = STRIKE_FORMATION_X;
    intel.formation_offset.y = STRIKE_FORMATION_Y;
    intel.formation_offset.z = STRIKE_FORMATION_Z;
    intel.unknown_vector.x = STRIKE_UNKNOWN_VECTOR_X;
    intel.unknown_vector.y = STRIKE_UNKNOWN_VECTOR_Y;
    intel.unknown_vector.z = STRIKE_UNKNOWN_VECTOR_Z;
    // EGLORY.EXE lit la distance de tir comme un entier en mètres (Strike Commander : 24.8)
    intel.range_gun = (float)this->range_gun;
    intel.range_medium = this->range_medium;
    intel.range_far = this->range_far;
    intel.range_close = this->range_close;
    intel.range_long = this->range_long;
    intel.range_ground = this->range_ground;
    intel.unknown_range = this->unknown_range;
    intel.unknown_value = STRIKE_UNKNOWN_VALUE;
    intel.status_flag = (this->last_byte & 1) != 0;
}
```

### `wings_of_glory/WOGProf.h`

```cpp
//
//  WOGProf.h
//  libRealSpace
//
//  Profil d'un pilote de Wings of Glory, INTEL\<nom>.IFF (strike_commander_re/analysis/wings/WOG_IA.md § 4).
//
#pragma once
#include "../strike_commander/precomp.h"

// RSProf avec le dixième octet d'ATRB (PilotProfile_ReadATRB_85814 d'EGLORY.EXE : chunk de 10 octets, octet 10 ≤ 3)
// et la classe d'habileté qui choisit la colonne des tables d'INTEL.IFF (WOGIntel).
class WOGProf : public RSProf {
public:
    // dixième octet d'ATRB ([ia+278]) : comparé à 3 par la fonction 39BB8 ; rôle non établi
    uint8_t atrb_extra{ 0 };

    // méthode 859C8 : FL ≤ 6 → 0, FL ≤ 12 → 1, au-delà → 2 ; FL après la remise à l'échelle par la difficulté
    int skillClass();
    // classe d'un profil quelconque : 0 s'il n'est pas de Wings of Glory
    static int skillClassOf(RSProf *profile);

protected:
    void parsePROF__AI_ATRB(uint8_t *data, size_t size) override;
};
```

### `wings_of_glory/WOGProf.cpp`

```cpp
//
//  WOGProf.cpp
//  libRealSpace
//
//  Profil d'un pilote de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md § 4).
//
#include "WOGProf.h"

namespace {
// méthode 859C8 : cmp al, 0Ch / cmp al, 6
const uint8_t SKILL_CLASS_1_ABOVE = 6;
const uint8_t SKILL_CLASS_2_ABOVE = 12;
// taille du chunk ATRB de Wings of Glory (cmp [esi+7Ch], 0Ah)
const size_t WOG_ATRB_SIZE = 10;
} // namespace

// copie de RSProf::parsePROF__AI_ATRB (privée dans RSProf), plus le dixième octet
void WOGProf::parsePROF__AI_ATRB(uint8_t *data, size_t size) {
    if (data == nullptr) {
        return;
    }
    if (size == 1) {
        this->ai.atrb.TH = 8;
        this->ai.atrb.CN = 8;
        this->ai.atrb.VB = 8;
        this->ai.atrb.LY = 8;
        this->ai.atrb.FL = 10;
        this->ai.atrb.AG = 10;
        this->ai.atrb.AA = 10;
        this->ai.atrb.SM = 8;
        this->ai.atrb.AR = 8;
        this->ai.atrb_file = this->ai.atrb;
        return;
    }
    ByteStream stream;
    stream.Set(data, size);
    this->ai.atrb.TH = stream.ReadByte();
    this->ai.atrb.CN = stream.ReadByte();
    this->ai.atrb.VB = stream.ReadByte();
    this->ai.atrb.LY = stream.ReadByte();
    this->ai.atrb.FL = stream.ReadByte();
    this->ai.atrb.AG = stream.ReadByte();
    this->ai.atrb.AA = stream.ReadByte();
    this->ai.atrb.SM = stream.ReadByte();
    this->ai.atrb.AR = stream.ReadByte();
    this->ai.atrb_file = this->ai.atrb;
    if (size >= WOG_ATRB_SIZE) {
        this->atrb_extra = stream.ReadByte();
    }
}

int WOGProf::skillClass() {
    uint8_t flying = this->ai.atrb.FL;
    if (flying > SKILL_CLASS_2_ABOVE) {
        return 2;
    }
    if (flying > SKILL_CLASS_1_ABOVE) {
        return 1;
    }
    return 0;
}

int WOGProf::skillClassOf(RSProf *profile) {
    WOGProf *wogProfile = dynamic_cast<WOGProf *>(profile);
    if (wogProfile == nullptr) {
        return 0;
    }
    return wogProfile->skillClass();
}
```

### `wings_of_glory/WOGBrain.h`

```cpp
//
//  WOGBrain.h
//  libRealSpace
//
//  IA de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md, IMPL_WOG_IA.md).
//
#pragma once
#include "../strike_commander/SCAIBrain.h"

class WOGIntel;

// SCAIBrain avec l'altitude plancher d'INTEL.IFF et le masque de réaction d'EGLORY.EXE. Les vitesses (champ 31 de
// JDYN, vitesse de poursuite d'INTEL.IFF) sont rangées dans la structure JDYN de l'avion par WOGMission::applyIntel.
class WOGBrain : public SCAIBrain {
public:
    WOGBrain(SCMissionActors *owner);

protected:
    WOGIntel *intel();
    int skillClass();
    float floorAltitude() override;
    bool tooLow() override;
};
```

### `wings_of_glory/WOGBrain.cpp`

```cpp
//
//  WOGBrain.cpp
//  libRealSpace
//
//  IA de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md, IMPL_WOG_IA.md).
//
#include "../strike_commander/precomp.h"
#include "WOGBrain.h"
#include "WOGIntel.h"
#include "WOGMission.h"
#include "WOGProf.h"

namespace {
// AI_LoadIntelTables_7CC68 : [ia+144h] = 7 si FL < 6, sinon 3 ; masque testé contre un compteur par le code de décision
// (7B854), comme retarget.mask de SCAIBrain (Strike Commander : 15, 7 ou 3)
const uint8_t MASK_FLYING_LIMIT = 6;
const uint8_t MASK_LOW_SKILL = 7;
const uint8_t MASK_HIGH_SKILL = 3;
} // namespace

WOGBrain::WOGBrain(SCMissionActors *owner)
    : SCAIBrain(owner) {
    if (owner->profile == nullptr) {
        return;
    }
    if (owner->profile->ai.atrb.FL < MASK_FLYING_LIMIT) {
        this->retarget.mask = MASK_LOW_SKILL;
    } else {
        this->retarget.mask = MASK_HIGH_SKILL;
    }
}

WOGIntel *WOGBrain::intel() {
    return WOGMission::intelOf(this->owner->mission);
}

int WOGBrain::skillClass() {
    return WOGProf::skillClassOf(this->owner->profile);
}

// altitude plancher de la classe (INTEL.IFF, octets 28 à 33) au-dessus du sol
float WOGBrain::floorAltitude() {
    WOGIntel *wogIntel = this->intel();
    if (wogIntel == nullptr) {
        return SCAIBrain::floorAltitude();
    }
    return this->owner->plane->groundlevel + (float)wogIntel->floor_altitude[this->skillClass()];
}

// manœuvre PullUp d'EGLORY.EXE (8471C) : l'avion est trop bas sous l'altitude plancher
bool WOGBrain::tooLow() {
    WOGIntel *wogIntel = this->intel();
    if (wogIntel == nullptr) {
        return SCAIBrain::tooLow();
    }
    return this->owner->plane->y < this->floorAltitude();
}
```

### `wings_of_glory/WOGPilot.h`

```cpp
//
//  WOGPilot.h
//  libRealSpace
//
//  Pilote de l'IA de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md § 3, IMPL_WOG_IA.md).
//
#pragma once
#include "../strike_commander/precomp.h"

// SCPilot avec l'inclinaison visée bornée par la classe d'habileté (INTEL.IFF, octets 40 à 42).
class WOGPilot : public SCPilot {
public:
    bool CmdRollTo(float bank_deg, float deadzone_deg) override;
};
```

### `wings_of_glory/WOGPilot.cpp`

```cpp
//
//  WOGPilot.cpp
//  libRealSpace
//
//  Pilote de l'IA de Wings of Glory (strike_commander_re/analysis/wings/WOG_IA.md § 3, IMPL_WOG_IA.md).
//
#include "WOGPilot.h"
#include "WOGIntel.h"
#include "WOGMission.h"
#include "WOGProf.h"
#include <algorithm>

// commandes de l'IA (7D888 d'EGLORY.EXE) : inclinaison visée de 45, 60 ou 80° selon la classe
bool WOGPilot::CmdRollTo(float bank_deg, float deadzone_deg) {
    if (this->actor != nullptr) {
        WOGIntel *intel = WOGMission::intelOf(this->actor->mission);
        if (intel != nullptr) {
            float limit = (float)intel->bank_deg[WOGProf::skillClassOf(this->actor->profile)];
            bank_deg = (std::clamp)(bank_deg, -limit, limit);
        }
    }
    return SCPilot::CmdRollTo(bank_deg, deadzone_deg);
}
```

### `wings_of_glory/WOGMission.h`

```cpp
//
//  WOGMission.h
//  libRealSpace
//
//  Mission de Wings of Glory (strike_commander_re/analysis/wings/README.md § 8, IMPL_WOG_VOL.md).
//
#pragma once
#include "../strike_commander/precomp.h"
#include "WOGIntel.h"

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
    // profils de pilotes de Wings of Glory (WOGProf : ATRB de 10 octets, classe d'habileté)
    RSProf *LoadProfile(std::string name) override;
    // INTEL\INTEL.IFF de Wings of Glory
    WOGIntel wog_intel;
    // tables d'INTEL.IFF d'une mission de Wings of Glory ; nul pour une autre mission
    static WOGIntel *intelOf(SCMission *mission);

protected:
    // vitesses de l'IA de chaque avion, dans la structure JDYN lue par SCAIBrain et SCPilot : poursuite (INTEL.IFF,
    // selon la classe d'habileté), minimale = champ 31 de JDYN, croisière = champ 31 + 5 (QuickTurn, vol sur trajet)
    void applyIntel();

    void onMusicUpdate() override;

public:
    // PLCH → l'avion du joueur (bits 760 à 766 du déroulement, ou CAMEL) ; tout autre nom est rendu tel quel
    static std::string playerPlaneName(const std::string &name);
    // le fichier du cockpit d'un avion du joueur (PUP → PUPCKPT…) ; vide pour un autre avion
    static std::string cockpitName(const std::string &plane);
};
```

### `wings_of_glory/WOGMission.cpp`

```cpp
//
//  WOGMission.cpp
//  libRealSpace
//
//  Mission de Wings of Glory (strike_commander_re/analysis/wings/README.md § 8, IMPL_WOG_VOL.md).
//
#include "WOGMission.h"
#include "WOGArea.h"
#include "WOGMissionParser.h"
#include "WOGState.h"
#include "WOGEntity.h"
#include "WOGPlane.h"
#include "../strike_commander/SCAIBrain.h"
#include "WOGBrain.h"
#include "WOGPilot.h"
#include "WOGProf.h"

const char *WOGMission::PLAYER_PLANE_MARK = "PLCH";
const char *WOGMission::DEFAULT_PLAYER_PLANE = "CAMEL";

WOGMission::WOGMission() {
}

// Comme PSMission : SCMission() (base virtuelle) a déjà été construite par la classe la plus dérivée.
WOGMission::WOGMission(std::string missionName, std::unordered_map<std::string, RSEntity *> *objCache) {
    this->mission_name = missionName;
    this->obj_cache = objCache;
    this->loadMission();
    subscription_id = this->messageBus.subscribeEvent(std::bind(&WOGMission::onEvent, this, std::placeholders::_1));
}

// Mission_ReadPartRecord (14888h) de GLORY.EXE : le nom « plch » désigne l'avion du joueur. Mission lancée par
// OP2MISN.IFF (le déroulement) : le premier des bits 760, 761, 762, 763, 764, 766 qui vaut 1 donne pup, camel,
// spadxiii, se5a, fokkdr1 ou planex (push 2F8h … push 2FEh / call 29BE0h) ; aucun : le nom reste plch. Mission lancée
// sans OP2MISN.IFF : toujours camel (149E4h).
std::string WOGMission::playerPlaneName(const std::string &name) {
    if (name != PLAYER_PLANE_MARK) {
        return name;
    }
    WOGState &state = WOGState::getInstance();
    if (!state.flight_from_gameflow) {
        return DEFAULT_PLAYER_PLANE;
    }
    static const uint16_t PLANE_BITS[6] = {
        760,
        761,
        762,
        763,
        764,
        766
    };
    static const char *PLANE_NAMES[6] = {
        "PUP",
        "CAMEL",
        "SPADXIII",
        "SE5A",
        "FOKKDR1",
        "PLANEX"
    };
    for (int i = 0; i < 6; i++) {
        if (state.getVariable(PLANE_BITS[i]) != 0) {
            return PLANE_NAMES[i];
        }
    }
    printf("WOGMission: aucun des bits 760 a 766 pose, l'avion du joueur reste %s\n", name.c_str());
    return name;
}

// Le cockpit se déduit du nom de l'avion (les avions de Wings of Glory n'ont pas de chunk CKPT) : un fichier
// OBJECTS\<nom>CKPT.IFF par avion que le joueur peut piloter.
std::string WOGMission::cockpitName(const std::string &plane) {
    static const char *PLANES[5] = {
        "PUP",
        "CAMEL",
        "SE5A",
        "SPADXIII",
        "FOKKDR1"
    };
    static const char *COCKPITS[5] = {
        "PUPCKPT",
        "CAMLCKPT",
        "SE5ACKPT",
        "SPADCKPT",
        "DR1CKPT"
    };
    for (int i = 0; i < 5; i++) {
        if (plane == PLANES[i]) {
            return COCKPITS[i];
        }
    }
    printf("WOGMission: pas de cockpit pour l'avion %s\n", plane.c_str());
    return "";
}

void WOGMission::startMusic() {
    printf("WOGMission: musique du vol pas encore portee\n");
}

void WOGMission::onMusicUpdate() {
}

// QuickTurn (83A80) et vol sur trajet (77F94) d'EGLORY.EXE : champ 31 de JDYN + 5 m/s (add eax, 5 / add ecx, 500h)
static const int AI_CRUISE_MARGIN_MS = 5;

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

// Copie de SCMission::LoadProfile, avec un WOGProf.
RSProf *WOGMission::LoadProfile(std::string name) {
    WOGProf *profile = new WOGProf();
    std::string filename = Assets.intel_root_path + name + ".IFF";
    TreEntry *profile_tre = Assets.GetEntryByName(filename);
    if (profile_tre == nullptr) {
        printf("Unable to load profile %s\n", name.c_str());
        delete profile;
        return nullptr;
    }
    profile->InitFromRAM(profile_tre->data, profile_tre->size);
    return profile;
}

WOGIntel *WOGMission::intelOf(SCMission *mission) {
    WOGMission *wogMission = dynamic_cast<WOGMission *>(mission);
    if (wogMission == nullptr) {
        return nullptr;
    }
    return &wogMission->wog_intel;
}

// Après applyDifficulty, qui change FL et donc la classe d'habileté. Chaque objet de mission a sa propre WOGEntity
// (LoadEntity), les valeurs sont donc propres à l'avion et à son pilote.
void WOGMission::applyIntel() {
    for (auto actor : this->actors) {
        if (actor->plane == nullptr || actor->profile == nullptr || actor->object == nullptr) {
            continue;
        }
        WOGEntity *entity = dynamic_cast<WOGEntity *>(actor->object->entity);
        if (entity == nullptr || entity->wog_jdyn == nullptr || entity->jdyn == nullptr) {
            continue;
        }
        int skill = WOGProf::skillClassOf(actor->profile);
        entity->jdyn->ai_speed_max = (int16_t)this->wog_intel.pursuit_speed[skill];
        entity->jdyn->ai_speed_min = (int16_t)entity->wog_jdyn->ai_speed_ms;
        entity->jdyn->ai_speed_cruise = (int16_t)(entity->wog_jdyn->ai_speed_ms + AI_CRUISE_MARGIN_MS);
        printf("WOGMission: IA %s, classe %d, vitesses %d / %d / %d m/s\n", actor->actor_name.c_str(), skill, entity->jdyn->ai_speed_min, entity->jdyn->ai_speed_cruise, entity->jdyn->ai_speed_max);
    }
}

// Copie de SCMission::createAiPlane, avec l'avion de Wings of Glory (createPlane).
void WOGMission::createAiPlane(SCMissionActors *actor) {
    MISN_PART *part = actor->object;
    actor->pilot = new WOGPilot();
    actor->pilot->actor = actor;
    actor->plane = this->createPlane(part);
    actor->plane->yaw = (360 - part->azymuth) * 10.0f;
    for (auto &sys : actor->object->entity->sysm) {
        for (auto &subsys : sys.second) {
            actor->plane->system_health[sys.first][subsys.first] = subsys.second;
        }
    }
    part->weapon_load.shrink_to_fit();
    if (part->weapon_load.size() > 0) {
        std::string weapon_path_name = Assets.object_root_path + part->weapon_load + ".IFF";
        std::transform(weapon_path_name.begin(), weapon_path_name.end(), weapon_path_name.begin(), ::toupper);
        TreEntry *weapon_entry = Assets.GetEntryByName(weapon_path_name.c_str());
        part->entity->weaps.clear();
        part->entity->weaps.shrink_to_fit();
        part->entity->parseREAL_OBJT_JETP(weapon_entry->data, weapon_entry->size);
    }
    actor->plane->object = part;
    actor->plane->InitLoadout();
    actor->plane->pilot = actor;

    if (abs(this->area->getY(part->position.x, part->position.z) - part->position.y) <= 10) {
        part->position.y = this->area->getY(part->position.x, part->position.z);
    }
    actor->plane->on_ground = part->speed == 0;
    if (part->position.y < this->area->getY(part->position.x, part->position.z)) {
        actor->plane->on_ground = true;
    }
    if (actor->plane->on_ground) {
        if (actor->plane->GetWheel() == 0) {
            actor->plane->SetWheel();
        }
    }
    if (!actor->plane->on_ground) {
        actor->plane->SetThrottle(100);
        actor->pilot->target_climb = (int)(part->position.y);
        actor->plane->vz = -20;
        float spawn_yaw = tenthOfDegreeToRad(actor->plane->yaw);
        float spawn_speed = (float)part->speed;
        actor->plane->velocity = Vector3D(-sinf(spawn_yaw) * spawn_speed, 0.0f, -cosf(spawn_yaw) * spawn_speed);
        actor->pilot->target_azimut = actor->plane->azimuthf / 10.0f;
        actor->pilot->target_speed = -20;
    } else {
        actor->plane->SetThrottle(0);
        actor->pilot->target_climb = 0;
        actor->plane->vz = 0;
        actor->pilot->target_azimut = actor->plane->azimuthf / 10.0f;
        actor->pilot->target_speed = 0;
    }
    actor->pilot->plane = actor->plane;
}

// Copie de SCMission::loadMission, avec ce qui change pour Wings of Glory : lecture du fichier de mission
// (WOGMissionParser), terrain (WOGArea, TERRAIN\<nom>.PAK), avion du joueur (playerPlaneName), objet sans fichier
// (entité vide, comme PSMission) ; la mission d'entraînement de Strike Commander (SCTrainingMenu) n'y est pas.
void WOGMission::loadMission() {
    this->difficulty = Config::getInstance().getInt("Gameplay", "difficulty", 0);
    std::string miss_file_name = Assets.mission_root_path + this->mission_name;
    std::transform(miss_file_name.begin(), miss_file_name.end(), miss_file_name.begin(), ::toupper);
    TreEntry *mission_tre = Assets.GetEntryByName(miss_file_name.c_str());
    if (mission_tre == nullptr) {
        printf("WOGMission: mission %s absente\n", miss_file_name.c_str());
        return;
    }
    // zones de forme P en plus (WOGMissionParser)
    this->mission = new WOGMissionParser();
    this->mission->InitFromRAM(mission_tre->data, mission_tre->size);

    // INTEL.IFF de Wings of Glory (WOGIntel) : les distances et la formation vont dans le RSIntel de SCAIBrain
    TreEntry *intel_tre = Assets.GetEntryByName(Assets.intel_root_path + "INTEL.IFF");
    if (intel_tre != nullptr) {
        this->wog_intel.InitFromRAM(intel_tre->data, intel_tre->size);
    }
    this->wog_intel.fillStrikeIntel(this->intel);

    std::string area_filename = Assets.mission_root_path + this->mission->mission_data.world_filename + ".IFF";
    std::transform(area_filename.begin(), area_filename.end(), area_filename.begin(), ::toupper);
    this->world = new RSWorld();
    TreEntry *treEntry = NULL;
    treEntry = Assets.GetEntryByName(area_filename.c_str());
    if (treEntry != NULL) {
        this->world->InitFromRAM(treEntry->data, treEntry->size);
    }
    if (this->world->has_light) {
        Renderer.setObjectLight(this->world->light_ambient_weight, this->world->light_weight,
                                this->world->light_direction[0], this->world->light_direction[1],
                                this->world->light_direction[2]);
    }
    // chunk TERA du monde (World_ReadTera, D420h) : « map » = ..\..\DATA\TERRAIN\MAP.PAK, lu dans les archives
    std::string area_fn = "..\\..\\DATA\\TERRAIN\\" + this->world->tera + ".PAK";
    std::transform(area_fn.begin(), area_fn.end(), area_fn.begin(), ::toupper);
    WOGArea *wogArea = new WOGArea();
    wogArea->InitFromWOGFileName(area_fn);
    this->area = wogArea;
    this->area->craters_enabled = Config::getInstance().getBool("Game", "craters", true);

    Renderer.InvalidateAABBCache();             // ou InvalidateAABBCache(oldArea);
    Renderer.PrecomputeAABBs(this->area, 0, 1); // optionnel: pré-calc LOD 0-1

    for (auto &area_entity : this->area->objects) {
        area_entity.entity = LoadEntity(area_entity.name);
    }
    for (auto scene : this->mission->mission_data.scenes) {
        this->scenes.push_back(new SCMissionScene(this, scene));
    }
    int cpt_actor = 0;
    for (auto part : mission->mission_data.parts) {
        int search_id = 0;
        // plch : l'avion du joueur (Mission_ReadPartRecord, 149E4h)
        part->member_name = playerPlaneName(part->member_name);
        if (part->entity == nullptr) {
            part->entity = LoadEntity(part->member_name);
        }
        if (part->entity == nullptr) {
            // comme PSMission : l'objet existe pour les scripts et les scènes, sans modèle ni avion
            part->entity = this->createEntity();
            part->entity->name = part->member_name;
            part->entity->entity_type = EntityType::ornt;
            part->entity->health = 50;
            printf("WOGMission: objet %d %s sans fichier objet, entite vide\n", part->id, part->member_name.c_str());
        }
        for (auto cast : mission->mission_data.casting) {
            if (part->id == search_id) {
                SCMissionActors *actor = new SCMissionActors();
                if (cast->actor == "PLAYER") {
                    actor = new SCMissionActorsPlayer();
                    if (part->area_id != 255 && part->placement == 0) {
                        Vector3D correction = this->mission->mission_data.areas[part->area_id]->position;
                        part->position.x += correction.x;
                        part->position.y += correction.y;
                        part->position.z += correction.z;
                    }
                } else if (cast->actor == "STRIBASE") {
                    actor = new SCMissionActorsStrikeBase();
                } else if (part->entity != nullptr && part->entity->entity_type == EntityType::swpn) {
                    actor = new SCMissionActorsSwpn();
                }
                if (cast->actor == "TEAM0") {
                    cast->actor = GameState.wingman;
                }
                actor->team_id = part->team;
                actor->actor_name = cast->actor;
                actor->actor_id = part->id;
                actor->object = part;
                actor->creation_part = *part;
                actor->health = part->entity->health;
                actor->profile = this->LoadProfile(cast->actor);
                actor->mission = this;
                if (actor->object->on_is_activated != 255) {
                    for (auto op : *this->mission->mission_data.prog[actor->object->on_is_activated]) {
                        actor->on_is_activated.push_back(op);
                    }
                }
                if (actor->object->on_is_destroyed != 255) {
                    for (auto op : *this->mission->mission_data.prog[actor->object->on_is_destroyed]) {
                        actor->on_is_destroyed.push_back(op);
                    }
                }
                if (actor->object->on_missions_init != 255) {
                    for (auto op : *this->mission->mission_data.prog[actor->object->on_missions_init]) {
                        actor->on_mission_start.push_back(op);
                    }
                }
                if (actor->object->on_mission_update != 255) {
                    for (auto op : *this->mission->mission_data.prog[actor->object->on_mission_update]) {
                        actor->on_update.push_back(op);
                    }
                }

                if (actor->profile != nullptr && actor->profile->ai.isAI) {
                    actor->brain = new WOGBrain(actor);
                    if (actor->profile->ai.goal.size() > 0) {
                        this->createAiPlane(actor);
                    }
                    this->actors.push_back(actor);
                } else if (actor->profile != nullptr && cast->actor == "PLAYER") {
                    // avion de Wings of Glory (createPlane)
                    actor->plane = this->createPlane(part);
                    for (auto &sys : actor->object->entity->sysm) {
                        for (auto &subsys : sys.second) {
                            actor->plane->system_health[sys.first][subsys.first] = subsys.second;
                        }
                    }
                    actor->plane->yaw = (360 - part->azymuth) * 10.0f;
                    actor->plane->simple_simulation = false;
                    part->weapon_load.shrink_to_fit();
                    if (part->weapon_load.size() > 0) {
                        std::string weapon_path_name = Assets.object_root_path + part->weapon_load + ".IFF";
                        std::transform(weapon_path_name.begin(), weapon_path_name.end(), weapon_path_name.begin(), ::toupper);
                        TreEntry *weapon_entry = Assets.GetEntryByName(weapon_path_name.c_str());
                        part->entity->weaps.clear();
                        part->entity->weaps.shrink_to_fit();
                        part->entity->parseREAL_OBJT_JETP(weapon_entry->data, weapon_entry->size);
                        printf("MISSION: emport impose du joueur %s\n", part->weapon_load.c_str());
                    }
                    actor->plane->object = part;
                    actor->plane->InitLoadout();
                    actor->plane->pilot = actor;
                    this->actors.push_back(actor);
                    this->player = actor;
                    // cockpit de l'avion du joueur, que SCCockpit::init charge (OBJECTS\<cockpit_name>.IFF)
                    part->entity->cockpit_name = cockpitName(part->member_name);
                    actor->on_nav_map = true;
                } else {
                    this->actors.push_back(actor);
                }
                cpt_actor++;
                break;
            }
            search_id++;
        }
    }
    for (auto area_actor : this->area->objects) {
        SCMissionActors *actor = new SCMissionActors();
        if (area_actor.entity != nullptr && area_actor.entity->entity_type == EntityType::swpn) {
            actor = new SCMissionActorsSwpn();
        }
        MISN_PART *part = new MISN_PART();
        part->id = cpt_actor++;
        part->member_name = area_actor.name;
        part->member_name_destroyed = area_actor.destroyedName;
        part->entity = area_actor.entity;
        part->position = area_actor.position;
        actor->actor_name = area_actor.name;
        actor->health = area_actor.entity->health;
        actor->plane = nullptr;
        actor->pilot = nullptr;
        actor->actor_id = part->id;
        actor->object = part;
        actor->profile = nullptr;
        actor->is_active = true;
        actor->is_hidden = false;
        actor->team_id = 255; // by default set it to enemy
        if (area_actor.entity == nullptr) {
            continue;
        }
        actor->mission = this;
        if (actor->object->entity->entity_type == EntityType::rnwy) {
            for (auto runway : this->area->objectOverlay) {
                Vector3D pos = actor->object->position;

                // Vérifier si la position de l'objet est à l'intérieur de la piste
                if (pos.x >= runway.lx && pos.x <= runway.hx &&
                    pos.z >= runway.ly && pos.z <= runway.hy) {

                    // Calculer les dimensions de la piste
                    float width = std::abs(runway.lx - runway.hx);
                    float length = std::abs(runway.ly - runway.hy);

                    // Calculer l'orientation (angle) de la piste
                    float angle = std::atan2(runway.ly - runway.hy,
                                             runway.lx - runway.hx);

                    // Recalculer la bounding box
                    actor->object->entity->bb.min.x = -width / 2.0f;
                    actor->object->entity->bb.max.x = width / 2.0f;
                    actor->object->entity->bb.min.y = -5;
                    actor->object->entity->bb.max.y = 5;
                    actor->object->entity->bb.min.z = -length / 2.0f;
                    actor->object->entity->bb.max.z = length / 2.0f;

                    // Appliquer l'orientation à l'objet
                    actor->object->azymuth = angle * 180.0f / M_PI;

                    break;
                }
            }
        }
        this->actors.push_back(actor);
    }
    for (auto member : this->mission->mission_data.team) {
        MISN_PART *part = this->mission->mission_data.parts[member];
        int id = part->id;
        for (auto actor : this->actors) {
            if (actor->actor_id == id) {
                this->friendlies.push_back(actor);
            }
            if (actor->object == part) {
                this->team.push_back(actor);
            }
        }
    }
    for (auto enemis : this->actors) {
        if (std::find(this->friendlies.begin(), this->friendlies.end(), enemis) == this->friendlies.end()) {
            this->enemies.push_back(enemis);
        }
    }
    this->applyDifficulty();
    this->applyIntel();
    if (this->player->on_is_activated.size() > 0) {
        SCProg *p = this->createProg(this->player, this->player->on_is_activated, this->player->object->on_is_activated);
        p->execute();
    }
    if (this->player->on_mission_start.size() > 0 && this->player->prog_executed == false) {
        SCProg *p = this->createProg(this->player, this->player->on_mission_start, this->player->object->on_missions_init);
        p->execute();
        this->player->prog_executed = true;
    }
    for (auto spot : this->mission->mission_data.spots) {
        spot->origin = {
            spot->position.x,
            spot->position.y,
            spot->position.z
        };
        if (spot->area_id >= 0 && (size_t)spot->area_id < this->mission->mission_data.areas.size()) {
            AREA *ar = this->mission->mission_data.areas[spot->area_id];
            spot->position += ar->position;
        }
    }

    if (this->player != nullptr && this->player->plane != nullptr) {
        this->camera_director->init(this->world, this->player);
    }
    this->startScenes();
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
    void limitAIStick();
    float signedTenths(float tenths);

    void computeLift() override;
    void computeDrag() override;
    void computeThrust() override;
    void processInput() override;
    void checkStatus() override;
};
```

### `wings_of_glory/WOGPlane.cpp` : `processInput` et `limitAIStick`

```cpp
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
    this->limitAIStick();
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

// commandes de l'IA (7DA54, 7DB44 d'EGLORY.EXE) : manche en profondeur et manche latéral bornés au débattement de la
// classe d'habileté du pilote (INTEL.IFF, octets 34 à 39, sur 16)
void WOGPlane::limitAIStick() {
    if (this->pilot == nullptr || this->isPlayer()) {
        return;
    }
    WOGIntel *intel = WOGMission::intelOf(this->pilot->mission);
    if (intel == nullptr) {
        return;
    }
    int skill = WOGProf::skillClassOf(this->pilot->profile);
    float pitchLimit = intel->pitch_stick[skill] / AI_STICK_FULL_SCALE;
    float rollLimit = intel->roll_stick[skill] / AI_STICK_FULL_SCALE;
    this->elevator = (std::clamp)(this->elevator, -pitchLimit, pitchLimit);
    this->rollers = (std::clamp)(this->rollers, -rollLimit, rollLimit);
}
```

## Ordres du joueur à ses ailiers (2027-01-02)

Sources : `PLAYPIL.CPP` (ALT+F et ALT+B), `AIORDERS.CPP` (`AIPilot::readRadio`, `takeLeaderOrders`, `wingmanOrders`).

Dans libRealSpace, la touche radio ouvre une fenêtre dans le cockpit (2D et 3D) ; les textes sont les demandes « h » et « g »
du chunk `ASKS` de `PLAYER.IFF`.

| Touche | Ordre | État d'ailier (`formation.leader_state`) |
|---|---|---|
| 1 | build formation (ALT+F) | 0 |
| 2 | break formation (ALT+B) | 1 |

- `WOGCockpit::SetCommActorTarget` reçoit la touche et appelle `WOGMission::orderWingmen`, qui s'adresse à tous les ailiers.
- `WOGBrain::receiveWingOrder` : l'ailier doit suivre le joueur (`OP_SET_OBJ_FOLLOW_ALLY`). Pas de limite de distance : écart
  choisi, les sources s'arrêtent à 300 m.
- `WOGBrain::searchAndDestroy` (ordre 2) : combat ; sans cible, retour vers le joueur au-delà de 1 500 m, sinon recherche au
  hasard à 50 m/s et 1 500 m au-dessus du sol (valeurs de départ d'`AISETUP.CPP`).
- Aucun message de réponse de l'ailier.
