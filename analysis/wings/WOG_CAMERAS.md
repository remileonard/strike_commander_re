# Wings of Glory : caméras du vol

Source : `GLORY/CAMCTRL.CPP`, `CAMKINDS.CPP`, `CAMKVIEW.CPP`, `CAMKIND2.CPP`, `WEAPCAM.CPP` ; chunk `WRLD/CAMR` de `BRIT0.IFF`, `BRIT1.IFF` et `AMER1.IFF`.
Dans ce document, r est le rayon de l'objet suivi, en mètres.

## 1. Rayon des objets

Les objets de Wings of Glory n'ont pas de chunk `AINF` : leur rayon est le premier champ du chunk `EXTE` (24.8, donc ÷ 256 à la lecture). Exemples : Camel 9,5 m, Gotha 24,3 m, ballon Caquot 40,2 m, hangar 52,1 m. Dans libRealSpace, `WOGEntity::parseREAL_OBJT` le range dans `model_radius`, qui gardait sa valeur par défaut de 12 m.

## 2. Touches dans libRealSpace

| Touche | Vue |
|---|---|
| F2 | poursuite |
| F6 | vue extérieure, puis avion suivant à moins de 10 km |
| Ctrl + F6 | objet au sol suivant à moins de 10 km |
| Maj + F6 | cockpit 3D |
| F7 | cible ; un second appui échange l'avion et la cible |
| Ctrl + F7 | vue de dessus |
| Alt + F7 | vue de dessus |
| F8 | caméra de l'arme tirée (ancienne vue de libRealSpace) |
| F9 | vue de la victime, marche ou arrêt |
| F10 | caméra d'arme, marche ou arrêt |
| F dans la vue de dessus | nord ou nez de l'avion en haut |

Dans le jeu d'origine, la vue de la victime est sur la touche C et la caméra d'arme sur la touche D.

## 3. Placement dans le jeu d'origine

Dans libRealSpace, la poursuite, la vue extérieure, la cible et la victime sont les caméras de Strike Commander, avec leurs propres réglages (vue extérieure : départ à 6 r, choix de Rémi). Seules la vue de dessus et la caméra d'arme suivent les valeurs ci-dessous.

| Vue | Distance de départ | Minimum | Maximum |
|---|---|---|---|
| Poursuite | 2 r | r | 4 r |
| Extérieure, r < 250 m | 3 r | 1,5 r | 6 r |
| Extérieure, r ≥ 250 m | r | r | 2 r |
| Dessus | 500 m | 500 m | 4 000 m |

- Poursuite : part de 4 r derrière l'avion, rattrape un quart de l'écart toutes les 0,04 s, regarde l'avion.
- Cible : 2,7 r en arrière sur la ligne avion → cible, 0,75 r à droite, 0,2 r au-dessus ; regarde la cible.
- Victime : mêmes règles que `SCVictimCamera`.
- Arme, bombe : 8 r de la bombe dans la direction du chunk `WEAP` ; s'arrête et regarde tomber la bombe quand l'impact est à moins de 0,5 s.
- Arme, fusée : suit la fusée ; un ballon ou un Zeppelin à moins de 1 500 m devant elle, ou à moins de 350 m autour d'elle, sert de cible à la caméra.

## 4. Classes de libRealSpace

| Classe | Rôle |
|---|---|
| `WOGCameraDirector` | crée les caméras du monde |
| `SCPursuitCamera` | poursuite, classe existante |
| `SCExternalCamera` | vue extérieure, classe existante |
| `SCPadlockCamera` | cible, classe existante |
| `SCVictimCamera` | victime, classe existante |
| `WOGOverheadCamera` | vue de dessus (chunk `OVER`, lu par `RSWorld::parseWRLD_CAMR_OVER`) |
| `WOGWeaponCamera` | caméra d'arme |

## 5. Non établi

- Orientation de départ de la vue de dessus (nord ou nez de l'avion en haut) : libRealSpace part avec le nez en haut.
- Ce qui lève l'indicateur « sous le feu » du retour automatique au cockpit : libRealSpace garde les règles de `SCStrike::checkAutoSwitching`.
