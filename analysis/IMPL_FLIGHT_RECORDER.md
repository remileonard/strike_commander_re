# Enregistreur de vol et commandes du joueur par le bus d'événements — conception

**État au 2027-01-01 : rien n'est codé.** Travail remis à plus tard par Rémi. Ce document garde les décisions, ce que fait
le code C de Wings of Glory et le découpage proposé.

## 1. Décision

- Les commandes du joueur passent par le `MessageBus` de libRealSpace au lieu d'être écrites directement dans l'avion par
  `SCStrike`.
- L'enregistreur s'abonne au bus, écrit ces commandes dans un fichier et sait les republier.
- C'est un écart voulu avec le C : le mécanisme est commun à Strike Commander, Pacific Strike et Wings of Glory, et sert de
  première partie à un multijoueur.

## 2. Ce que fait le C (Wings of Glory)

Sources : `SOURCE_Glory/GLORY/RECORDER.CPP`, `VCRPANEL.CPP`, `RESTART.CPP`, `MISSION.CPP`, et
`SOURCE_Glory/WINGS_OF/GLORY/SAVEGAME.CPP`, `MAINMENU.CPP`.

La cassette ne contient ni images ni positions : la mission est rejouée avec les commandes enregistrées.

### 2.1 Fichier `TAPES\<nom>.TAP`

`Recorder::saveTape` recopie le fichier de mission (FORM `MISN`) et y ajoute :

| Élément | Contenu |
|---|---|
| Chunk `TVER` | texte `WWI1.00`, vérifié par la liste de fichiers |
| FORM `TAPE`, chunk `INFO` | graine du hasard, nombre d'images, durée totale, taille des données, puis les données |
| FORM `TAPE`, chunk `FLGS` | drapeaux du jeu |

### 2.2 Données d'une image

| Donnée | Quand elle est écrite |
|---|---|
| Durée de l'image (12 bits) et 4 indicateurs de changement | à chaque image |
| Gaz et indicateurs des axes changés | si une commande a changé |
| Boutons, un bit chacun | si un bouton a changé |
| Tangage, un octet signé | s'il a changé |
| Roulis, un octet signé | s'il a changé |
| Lacet, un octet signé | s'il a changé |
| Options du vol (46 octets) | si elles ont changé |

Les 4 indicateurs sont : commandes changées, touche d'accélération du temps, cette touche avec Maj, options changées.
La première image contient toutes les commandes. Le temps est compté en 1/6000 de seconde.

### 2.3 Écrans

- **Flight Recorder** (menu principal) : fenêtre de fichiers sur les cassettes (`GameFlow::tapeMenu`).
- **VIEW TAPE** et **SAVE TAPE** : écran de fin de mission (`Options::restartMenu`), seulement si une cassette est en cours.
  VIEW TAPE relance la mission en lecture.
- **Panneau de magnétoscope** : images de `DATA\FONTS\RCDRMENU.PAK` (entrée 0 : chiffres de l'horloge, entrée 1 : panneau et
  boutons), posé en (12, 176) sur l'écran de 320 × 200, avec une horloge en minutes et secondes.

| Commande du panneau | Touche | Effet |
|---|---|---|
| Stop | Alt+R | reprend la cassette au début |
| Lecture | Alt+P pendant la pause | reprend la lecture |
| Pause | Alt+P pendant la lecture | arrête la lecture |
| Image par image | Alt+A | avance d'une image, puis pause |
| Avance rapide | Alt+F | accélère la lecture (8 images simulées pour une dessinée) |
| Enregistrer | Alt+E | rend les commandes au joueur à partir de ce point |
| Montrer ou cacher le panneau | Alt+H | |

Non établi : à quel moment le programme hors vol demande l'enregistrement d'une mission.

## 3. Ce qui existe dans libRealSpace

| Élément | État |
|---|---|
| `MessageBus` : file des événements (`EventMessage`) | utilisée ; vidée dans `SCMission::update` |
| `MessageBus` : file des entrées (`InputMessage`, `subscribeInput`, `processInput`) | écrite ; aucun message, abonné ou appel trouvé |
| `PlaneControlEvent` (manche, palonnier, gaz, volets, freins, train) | publié par `SCPilot` pour l'IA, exécuté par `SCPlane::onPlaneControl` |
| `PlaneFireEvent` | publié par `SCPilot::Fire`, exécuté par `SCPlane::onPlaneFire` |
| Commandes du joueur | écrites directement dans `player_plane` par `SCStrike::checkKeyboard` et les méthodes `key…` |
| Boutons VIEW TAPE et SAVE TAPE de `WOGFlightOptions` | affichés ; ne font qu'un `printf` |
| `WOGMainMenu::OnFlightRecorder` | ne fait qu'un `printf` |
| `WOGFileRequester` | liste les sauvegardes ; mode cassettes à ajouter |

## 4. Règles de conception

1. **Enregistrer les commandes, pas les conséquences.** Un impact ou une destruction rejoué pendant que la simulation tourne
   se produirait deux fois.
2. **Des ordres, pas des touches** : « gaz à 80 % », « tir », jamais le code d'une touche.
3. **Le numéro de l'acteur, pas un pointeur.** Les événements actuels portent des `SCPlane *` et `SCMissionActors *`, qui ne
   peuvent aller ni dans un fichier ni sur un réseau.
4. **Manche entre −1 et 1.** À la souris, il est en pixels et dépend de la taille de l'écran ; `SCPlane::SetNormalizedStick`
   existe déjà. La conversion doit garder la sensibilité actuelle.
5. **Pas d'image de retard.** `SCStrike::runFrame` simule l'avion du joueur avant `SCMission::update` : `processInput` doit
   être appelé après la lecture du clavier et avant `player_plane->Simulate()`.
6. **Le temps est enregistré** : la lecture redonne à chaque image sa durée, par un `Timer` propre à la lecture passé à
   `GameTimer::setTimer`.
7. **Le hasard est refixé à chaque image**, juste avant la simulation (graine de la cassette + numéro d'image). Le dessin et la
   simulation partagent `rand()` : sans cela, changer de vue pendant la lecture décalerait les tirages.
8. **Les vues et les menus ne sont pas enregistrés** : la lecture se regarde sous l'angle voulu.
9. **Un relevé d'état régulier** (position, vitesse, orientation, dégâts des avions) accompagne les commandes. Il sert d'abord
   à mesurer l'écart entre le vol et sa lecture, puis à le corriger si besoin.

## 5. Commandes à faire passer par le bus

Relevées dans `SCStrike::buildKeyCommandTable` et `SCStrike::checkKeyboard`.

| Commande | Méthode actuelle | Lot |
|---|---|---|
| Manche, tangage vers le haut | `keyPitchUp` | 1a |
| Manche, tangage vers le bas | `keyPitchDown` | 1a |
| Manche, roulis à gauche | `keyRollLeft` | 1a |
| Manche, roulis à droite | `keyRollRight` | 1a |
| Manche à la souris | `checkKeyboard` | 1a |
| Manche de la manette | `checkKeyboard` | 1a |
| Palonnier à gauche | `keyRudderLeft` | 1a |
| Palonnier à droite | `keyRudderRight` | 1a |
| Palonnier de la manette | `checkKeyboard` | 1a |
| Gaz, un cran de plus | `keyThrottleUp` | 1a |
| Gaz, un cran de moins | `keyThrottleDown` | 1a |
| Gaz, valeur directe | `setThrottlePreset` | 1a |
| Gaz de la manette | `checkKeyboard` | 1a |
| Tir | `firePrimary` | 1b |
| Arme suivante | `selectNextWeapon` | 1b |
| Mode des armes | `keyWeaponModeToggle` | 1b |
| Cible la plus proche | `keyTargetNearest` | 1b |
| Train | `keyLandingGear` | 1b |
| Volets | `keyToggleFlaps` | 1b |
| Freins | `keyToggleBrakes` | 1b |
| Paillettes | `keyChaff` | 1b |
| Leurres thermiques | `keyFlare` | 1b |
| Éjection | `keyEject` | 1b |
| Message radio choisi | `keyCommRadioM1` et suivantes | 1b |
| Pilote automatique | `keyAutopilot` | 1b |
| Point de navigation choisi sur la carte | `SCNavMap` (`nav_point_id`) | 1b |
| Munitions illimitées | `keyInfiniteAmmoToggle` | 1b |

À relire avant le lot 1b : les modes et la portée du radar, rangés dans le cockpit, pour savoir s'ils agissent sur la
simulation ; les commandes redéfinies par `PSStrike` (gaz, tir, tourelle tenue par le joueur, munitions).

## 6. Découpage

| Étape | Contenu | Vérification |
|---|---|---|
| 1a | Manche, palonnier et gaz du joueur par le bus | pilotage inchangé dans les trois jeux, au clavier, à la souris et à la manette |
| 1b | Autres commandes du § 5 | chaque commande dans les trois jeux |
| 2 | Enregistreur commun : écriture, lecture, mesure d'écart | essai sans fenêtre : un vol et sa lecture comparés image par image |
| 3 | Flight Recorder, VIEW TAPE, SAVE TAPE dans Wings of Glory | en jeu |
| 4 | Panneau de magnétoscope, avance rapide, reprise des commandes | en jeu |

- Si l'étape 2 montre un écart, en chercher la cause avant l'étape 3.
- L'étape 4 demande de sortir le bloc de simulation de `SCStrike::runFrame` dans une fonction, pour simuler plusieurs images
  sans les dessiner.

Proposé, pas encore décidé : enregistrer chaque mission en mémoire et n'écrire un fichier que sur SAVE TAPE.

## 7. Limites

- Les cassettes du jeu d'origine ne donneraient pas le même vol avec la physique de libRealSpace.
- Une cassette peut se décaler si la physique ou l'IA change après l'enregistrement ; y ranger une version.
- Multijoueur : il resterait le réseau, le retard et plusieurs avions de joueurs, `SCStrike` n'ayant qu'un `player_plane`.
