# La scène de l'accueil

L'accueil montre une Bible ouverte sur une pierre, au soleil couchant, en relief et vivante (`lib/ui/accueil/scene_accueil.dart`, `shaders/accueil.frag`). Ce dossier prépare ses deux images, rangées dans `assets/images/accueil/`.

## Provenance

- **L'image** (1536 x 1024) a été fournie par le propriétaire du projet (Djo145) le 15 décembre 2026, pour l'accueil de Lumière.
- **La carte de profondeur** a été calculée une seule fois, hors de l'application, avec **Depth Anything V2 Small** (licence Apache-2.0), sur cette image (en 1036 x 686). L'application ne contient aucun modèle d'apprentissage automatique ni aucun calcul de ce genre : elle lit seulement le fichier `donnees.png` qui en résulte.

## Les fichiers

| Fichier | Contenu |
| --- | --- |
| `scene.jpg` | L'image, adoucie : un peu moins saturée (surtout les oranges les plus vifs du ciel), hautes lumières moins dures. Sur les pages, l'image d'origine imite des lettres (aucun vrai texte biblique) : chaque ligne y devient un trait gris, comme un texte vu de trop loin pour être lu. L'application ne montre que le vrai texte de la Segond 1910. JPEG qualité 88, taille d'origine : sur un ordinateur, elle couvre l'écran, et la page de droite doit rester nette quand la caméra s'en approche. |
| `donnees.png` | 768 x 512, opaque. **R** : la profondeur finale (0 le ciel, 1 la pierre au premier plan). **G** : 0,5 partout, l'eau du ruisseau vers 0, le papier des pages vers 1. **B** : la force du vent (feuillage de l'arbre, herbe). Le ciel se déduit de R. |

Pas de canal alpha dans `donnees.png` : le décodeur prémultiplierait les autres canaux par lui.

### La profondeur

Le modèle voit bien la pierre et le livre, mais il sature au loin : collines, prés et ciel s'y confondent presque. La profondeur finale :

- vaut 0 dans le ciel (au-dessus d'une ligne de crête tracée à la main, là où le modèle ne voit rien de proche) ;
- étage le lointain (collines, arbres, prés) entre 0,07 et 0,45, avec une rampe verticale (un sol vu en perspective) mêlée au logarithme de la profondeur du modèle ;
- va de 0,6 (le fond de la pierre) à 1 (le premier plan) pour la pierre et le livre ;
- est adoucie (flou gaussien) pour que la parallaxe ne déchire pas les contours.

Les masques de l'eau et du papier sont des tracés à la main (en pixels de l'image d'origine, dans le script).

## Refaire les images

Avec Python, numpy et Pillow, l'image d'origine et la profondeur du modèle (`.npy`) :

```sh
python -P tool/scene_accueil/preparer_scene.py bible.png profondeur.npy assets/images/accueil
```
