# Gabarits des documents IMPL_*.md

Les documents « à porter » (`analysis/wings/IMPL_WOG_*.md`, `analysis/pacific/IMPL_PS_MENUS.md`) donnent le code entier
des fichiers de libRealSpace. Ils sont produits à partir d'un gabarit : le texte est écrit à la main, le code est
recopié depuis les fichiers par des marques :

- `@@FILE chemin@@` : tout le fichier ;
- `@@FUNC chemin|signature@@` : une fonction (avec les commentaires qui la précèdent) ;
- `@@BLOCK chemin|début|fin@@` : du texte `début` jusqu'au texte `fin` compris.

Les chemins sont relatifs au dossier `src` passé en 3e argument (défaut : `tools/wog_ref/librealspace/src/`).

```bash
python3 tools/doc_gen/gen.py tools/doc_gen/IMPL_WOG.tmpl.md analysis/wings/IMPL_WOG_CHARGEMENT.md
python3 tools/doc_gen/gen.py tools/doc_gen/IMPL_PS_MENUS.tmpl.md analysis/pacific/IMPL_PS_MENUS.md \
    tools/ps_midgame_ref/librealspace/src/
```

Les fichiers `*.head.md` (physique, IA, armes) sont l'en-tête écrit à la main de ces documents ; le code a été ajouté
à la suite, fichier par fichier, et `armes_table.md` est le tableau des armes d'`IMPL_WOG_ARMES.md`.
`IMPL_WOG_MENU.tmpl.md` est le gabarit d'un document pas encore publié (menus de Wings of Glory).
