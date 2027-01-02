# Wings of Glory : le son du vol (EGLORY.EXE)

Source : `source/eglory.asm` (listing d'`EGLORY.EXE`, la version anglaise de `GLORY.EXE`), lu le 2026-12-05. Aucune
fonction n'avait de nom ; voici les noms proposés :

| Nom proposé | Rôle |
|---|---|
| `Music_LoadSet_66798` | ouvre `SOUND\<nom>.dat` (PAK), prend une entrée, charge `<nom>.rol`, `.adl` ou `.mid` selon la carte |
| `Music_RequestTune_6769C` | demande un morceau ; écrit « Invalid tune requested: %d » s'il est hors limites |
| `Sfx_PlayAt_675E0` | effet numérique placé dans le monde : numéro, position, objet émetteur |
| `Sfx_PlayAtDistance_675A4` | effet numérique sans position, volume selon une distance donnée |
| `Sfx_PlayAtPosition_680AC` | corps de `Sfx_PlayAt_675E0` : distance, balance, Doppler |
| `Sfx_Start_69F44` | lance un son du cache sur la carte |
| `Sfx_CacheLoad_69CF0` | met en cache le son n de `DIGITAL.PAK` |
| `DigitalSfx_LoadFromPak_699F8` | lit l'entrée n de `SOUND\DIGITAL.PAK` |
| `Sfx_Stop_69E24` | arrête un son (appelé avec 12 à l'écrasement) |

## 1. Fichiers

Les fichiers du son du vol sont dans `FLIGHTCD.TRE` :

| Fichier | Taille (octets) | Contenu |
|---|---|---|
| `SOUND\COMBAT.DAT` | 2010 | PAK, même en-tête que `COMBAT.DAT` de Strike Commander |
| `SOUND\COMBAT.ADL` | 114722 | morceaux pour carte AdLib |
| `SOUND\COMBAT.MID` | 145340 | morceaux pour carte MIDI |
| `SOUND\STRIKE.AD` | 4102 | banque d'instruments AdLib |
| `SOUND\ADLIB.DRV` | 16341 | pilote AdLib |
| `SOUND\MIDI.DRV` | 9443 | pilote MIDI |
| `SOUND\DIGITAL.PAK` | 467716 | les 25 effets numériques |

Strike Commander range ses morceaux dans `AMUSIC.PAK` ; Wings of Glory les met à plat dans `SOUND\`.

## 2. Musique

`Music_LoadSet_66798` est appelé une fois au lancement du vol avec le nom `combat` et l'entrée −1 (la 1re entrée
du PAK `combat.dat`, `cmp dword ptr [ebp + 0x10], -1`), puis l'extension suit la carte son (`.rol` si l'octet AFDD0h
vaut 1, `.adl` s'il vaut 3, `.mid` sinon).

Morceaux demandés (`Music_RequestTune_6769C`) :

| Morceau | Fonction appelante | Condition constatée |
|---|---|---|
| morceau de la mission | fonction 1199Ch | début de la mission ; le numéro est l'octet du chunk `TUNE` du fichier de mission (lu à 13022h, rangé à AEB68h) |
| morceau de la mission | fonction 67738h | la musique est remise (touche MUSIC ON) |
| 12 | fonction 11BE8h | une condition de la fonction 67788h est fausse (rôle non établi) |
| 6 | fonction 39BB8h | le joueur se pose, si le mot rangé à AEAECh dépasse 100 et si la fonction 29BE0h, appelée avec 256, rend 0 |
| 6 | fonction 824CCh | même condition (fonction 29BE0h appelée avec 256) ; rôle de la fonction non établi |
| 5 | fonction 789ECh, à 791A5h | moteur du joueur en feu (« Engine On Fire » : température (champ 208 de l'avion) au-dessus de 100, puis une chance sur 4) |
| 5 | fonction 789ECh, à 797BAh | ailes du joueur arrachées (« Your Wings Tear ») |
| 5 | fonction 52EACh, à 52FA3h | dans la fonction qui écrit « YOU HAVE BEEN SHOT DOWN » |
| 7 | fonction 52EACh, à 53A3Fh | même fonction ; condition non lue |

### Fichier des morceaux

`COMBAT.ADL` et `COMBAT.MID` contiennent une entrée, elle-même un PAK de 14 entrées :

| Entrée | Contenu |
|---|---|
| 0 | la pièce de transition : un FORM `XDIR` d'une séquence (Strike Commander a ici une archive de plusieurs séquences) |
| n de 1 à 13 | le morceau n − 1 |

`COMBAT.DAT` annonce 13 morceaux et donne, pour chaque couple de morceaux, la table de transition. Le chunk `TUNE` des
missions vaut 0, 1 ou 2.

### Rôle des morceaux en vol

Lu dans `SONGSEQ.CPP`, `MISSION.CPP`, `LANDING.CPP` et `JETPHIT.CPP` (reconstruction de `GLORY.EXE`). Une menace est un
ennemi actif à moins de 10 000 m : avion, véhicule, Zeppelin ou ballon.

| Morceau | Moment |
|---|---|
| 3 | une menace est proche |
| 4 | une menace est proche et le joueur a au moins 30 % de dégâts |
| 5 | joueur abattu, ailes arrachées ou moteur en feu |
| 6 | le joueur se pose et la variable 256 vaut 0 |
| 8 | plus de menace, la variable 256 est posée et l'étape de navigation est l'atterrissage |
| 9 | fin de combat, mission dont `TUNE` vaut 0 |
| 10 | fin de combat, mission dont `TUNE` vaut 1 |
| 11 | fin de combat, mission dont `TUNE` vaut 2 |
| 12 | le joueur abat un ennemi et il reste une menace ; le morceau précédent reprend ensuite |

La variable 256 est posée par les scripts de mission quand l'objectif est atteint.

### Dans libRealSpace (2027-01-02)

- `RSMusic::loadSetWithLinkForm` lit cette forme de `COMBAT.ADL`. Avant, l'entrée 0 était prise pour le morceau 0 : tous
  les numéros étaient décalés d'un cran et les transitions n'étaient pas lues.
- `SCMission::updatePlayerMusic` (virtuelle) regroupe les morceaux d'éjection, de chute et d'atterrissage ; numéros
  inchangés pour Strike Commander et Pacific Strike.
- `WOGMission` : `onMusicUpdate` (3 et 4), `musicFallback` (8 à 11), `playerVictoryMusic` (12), `updatePlayerMusic` (5 et 6).
- Le morceau 8 part dès que l'objectif est atteint et qu'il n'y a plus de menace, sans regarder l'étape de navigation :
  dans libRealSpace c'est le joueur qui choisit son point de navigation.
- Le morceau 5 n'est pas remplacé par la musique de combat.
- Morceau 5 pour un moteur en feu : `WOGPlane::igniteEngine` (IMPL_WOG_PHYSIQUE.md § 4).
- Pas porté : le morceau 7.

## 3. Effets numériques : `DIGITAL.PAK`

**Numéro d'effet = numéro de l'entrée du PAK.** `Sfx_PlayAtPosition_680AC` refuse un numéro de 25 ou plus
(`cmp bx, 0x19`) ; `Sfx_CacheLoad_69CF0` charge l'entrée qui porte ce numéro ; au lancement du vol, les 25 sons sont
mis en cache (`cmp ebx, 0x19` à 67F55h).

**Une entrée** (lue par `DigitalSfx_LoadFromPak_699F8` : 32 octets d'en-tête, `mov dword ptr [esp + 0xc], 0x20`, puis
taille − 32 octets de données) :

| Octet | Type | Contenu |
|---|---|---|
| 0 | u32 | nombre d'échantillons (égal à la taille de l'entrée − 32 sur les 25 sons) |
| 4 | u16 | fréquence : 11025 Hz (lue par `Sfx_Start_69F44`, `mov ax, word ptr [eax + 4]`) |
| 6 | u16 | 1 sur les 25 sons ; rôle non établi |
| 8 | u32 | rangé en mémoire par le chargeur ; rôle non établi (voir ci-dessous) |
| 12 | u32 | rangé en mémoire par le chargeur ; rôle non établi |
| 16 à 31 | — | 0 ou octets sans motif ; rôle non établi |
| 32 | i8 × n | échantillons **signés** sur 8 bits (moyenne proche de 0 sur les 25 sons) |

Les octets 8 et 12 valent « longueur, 0 » sur 17 sons. Sur les 8 autres, ils ressemblent à un début et une longueur
de boucle (constaté sur les fichiers ; aucune lecture de ces champs n'a été trouvée dans `Sfx_Start_69F44`) :

| Son | Échantillons | Octet 8 | Octet 12 |
|---|---|---|---|
| 3 | 4036 | 0 | 0 |
| 9 | 13024 | 192 | 12669 |
| 13 | 30498 | 10038 | 20219 |
| 16 | 9318 | 237 | 4138 |
| 19 | 30252 | 0 | 30252 |
| 20 | 3386 | 910 | 1186 |
| 21 | 33894 | 3400 | 16489 |
| 23 | 11991 | 1033 | 10548 |
| 24 | 17882 | 0 | 0 |

**Lecture dans le monde** (`Sfx_PlayAtPosition_680AC`) :

- vecteur de l'émetteur vers la caméra (objet dont l'adresse est rangée à BCE30h, champs 20, 24 et 28), longueur par la fonction 1FE3Ch ;
- volume selon la distance (fonction 68C70h), avec une portée propre à chaque son (mot 2 de son entrée du cache,
  rempli depuis la table pointée par C00A4h) ; balance gauche/droite (fonction 68B54h) ;
- effets 1 et 2 : volume × 3/4 (`lea eax, [eax + eax*2]` puis `sar eax, 2`) ;
- fréquence = 11025 Hz + décalage Doppler (fonction 68A44h, `lea eax, [edi + 0x2b11]`) ; son coupé si le décalage
  est inférieur ou égal à −11025 (`cmp edi, 0xffffd4ef`) ;
- `Sfx_Start_69F44` borne la fréquence à 22050 Hz (`cmp ax, 0x5622`).

## 4. Rôle de chaque effet

Une ligne par effet. « Joueur » = l'objet dont l'adresse est rangée à BD9C0h.

| Effet | Fonction qui le joue | Ce qui le déclenche (constaté) |
|---|---|---|
| 0 | méthode 6165Ch (`Sfx_PlayAtDistance_675A4`) | appelée par une table de méthodes ; rôle non établi |
| 1 | `WeaponSystem_Tick_43058` | tir d'une mitrailleuse synchronisée (masque 2048, arme numéro 12, `8MM`) quand le champ 48 du système d'armes vaut 1 |
| 2 | `WeaponSystem_Tick_43058` | tir d'une mitrailleuse synchronisée quand le champ 48 ne vaut pas 1 (le constructeur `WeaponSystem_Construct_41C58` y met 2, aucune autre écriture trouvée) |
| 3 | `WeaponSystem_Tick_43058` | tir de la `LEWIS` (masque 8192, arme numéro 14) |
| 3 | fonction 45C00h | rôle de la fonction non établi |
| 4 | `WeaponSystem_Tick_43058` | tir quand l'octet 100 du tireur vaut 255 et que le champ 48 vaut 1 |
| 5 | `WeaponSystem_Tick_43058` | tir quand l'octet 100 du tireur vaut 255 et que le champ 48 ne vaut pas 1 |
| 6 | fonction 40640h | destruction d'un objet dont l'explosion a une taille inférieure à 45 |
| 6 | fonction 61700h | explosion créée à la position d'un objet |
| 7 | fonction 40640h | destruction d'un objet dont l'explosion a une taille de 45 à 199 |
| 8 | fonction 40640h | destruction d'un objet dont l'explosion a une taille de 200 ou plus |
| 10 | fonction 45C00h | rôle de la fonction non établi |
| 11 | fonction 789ECh | les ailes du joueur cassent (« Your Wings Tear »), avec le morceau 5 |
| 12 | `Aero_SumForces_764C0` | joueur seulement : facteur de charge (champ 276 de l'avion) au moins égal à la moitié du facteur de charge maximal (champ 21 de `JDYN`, rangé à l'octet 166 de l'avion), facteur qui ne diminue pas, et 3 s depuis la dernière fois (`mov dword ptr [0xafff4], 0x300`) |
| 13 | fonction 39BB8h | l'avion se pose (contact avec le terrain) |
| 13 | fonction 39BB8h | l'avion roule au sol à plus de 2 m/s : rejoué toutes les 2,75 s (compteur AF68Ch augmenté du pas de temps, comparé à 2C0h) |
| 14 | fonction 39BB8h | choc contre un objet de type 6 quand le joueur est l'un des deux objets |
| 15 | fonction 39BB8h | écrasement au sol, ou choc contre un objet qui a l'attribut 4 ou qui est de type 20, 25 ou 26 ; l'effet 12 est arrêté (`Sfx_Stop_69E24`) |
| 17 | fonction 789ECh | joueur : le moteur se met à tourner (cran de gaz au-dessus de 0, carburant, huile, moteur intact) ; une fois, drapeau AFFFCh mis à 1 |
| 18 | fonction 789ECh | joueur : le moteur s'arrête (gaz à 0, plus de carburant ou d'huile, ou moteur détruit) ; une fois, drapeau AFFFCh remis à 0 |
| 22 | fonction 48168h | un projectile touche un objet autre que le terrain et lui fait des dégâts |
| 24 | fonction 39960h | un projectile touche un avion en vol : une chance de 33 sur 100, ou toujours si l'avion n'est pas le joueur et que l'habileté de son pilote (octet 279) dépasse 16 |

### Sons continus des moteurs (`POSSND.CPP`, lu le 2027-01-02)

`PositionalSound::updateEngines` tient deux sons en boucle, pour les deux sources les plus proches de la caméra
(`SourceList::update`).

| Son | Source |
|---|---|
| 9 | avion ; avion du joueur quand le compte-tours est à 50 ou plus |
| 19 | avion du joueur quand le compte-tours est sous 50 (moteur arrêté) ; muet au sol |
| 20 | objet de type 8 |
| 16 | objet de type 9 |
| 23 | objet de type 26 |
| 21 | autres objets à moteur |

- Octets 8 et 12 de l'en-tête d'un son : début et longueur de la partie répétée (`playLoop`).
- Hauteur du son 9 : 11025 Hz + 40 Hz par m/s au-dessus de 44 m/s (5 Hz par m/s en dessous) ; joueur : −400 à +400 Hz
  selon le compte-tours, de 50 à 200.
- Hauteur du son 19 : même règle autour de 25 m/s, 25 m/s d'écart au plus.
- Volume du son 9 du joueur : du quart au plein, de 50 à 200 au compte-tours. Son 19 : du quart au plein, de 0 à 25 m/s.
- Distance du son 9 : plein volume à 50 m, le quart à 750 m, rien à 5 000 m. Son 19 : 10, 250 et 1 000 m.
- L'option ENGINE NOISE (octet 7) ne coupe que le son 9.

Dans libRealSpace : `WOGPlane::updateEngineSound`, `WOGSound::digitalLoop`, `RSMixer::setEffectPitch`. Tous les avions
s'entendent, pas seulement les deux plus proches ; l'effet Doppler est celui du mixeur. Pas porté : les sons 16, 20, 21 et
23, le battement du volume sous 44 m/s (réglé par image dans les sources), la vitesse multipliée par 10 d'un avion abattu.

**Taille de l'explosion.** La fonction 40640h lit le mot 10 de la description d'explosion de l'objet détruit
(`mov ax, word ptr [eax + 0xa]`, puis `cmp ax, 0xc8` et `cmp ax, 0x2d`). Cette description est le chunk `EXPL` de
l'objet : nom sur 8 octets, puis deux valeurs de 16 bits aux octets 8 et 10 (`RSEntity::parseREAL_OBJT_JETP_EXPL`,
`explos->x` et `explos->y`). Exemple : `CAMEL.IFF`, `EXPL` = `FUELEXP1`, x = 80, y = 55, donc l'effet 7.
