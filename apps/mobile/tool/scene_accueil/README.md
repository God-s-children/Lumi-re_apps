# La scène de l'accueil

L'accueil montre une Bible ouverte sur une pierre, au soleil couchant, en relief et vivante (`lib/ui/accueil/scene_accueil.dart`, `shaders/accueil.frag`). Ce dossier prépare ses quatre images, rangées dans `assets/images/accueil/`.

## Provenance

- **L'image** (1536 x 1024) a été fournie par le propriétaire du projet (Djo145) le 15 décembre 2026, pour l'accueil de Lumière.
- **La carte de profondeur** a été calculée une seule fois, hors de l'application, avec **Depth Anything V2 Small** (licence Apache-2.0), sur cette image (en 1036 x 686). L'application ne contient aucun modèle d'apprentissage automatique ni aucun calcul de ce genre : elle lit seulement les fichiers `donnees.png` et `relief.png` qui en résultent.

## Les fichiers

| Fichier | Contenu |
| --- | --- |
| `scene.jpg` | L'image, adoucie : un peu moins saturée (surtout les oranges les plus vifs du ciel), hautes lumières moins dures. Sur les pages, l'image d'origine imite des lettres (aucun vrai texte biblique) : elles sont remplacées par le vrai texte du **Psaume 119:71–120** de la Segond 1910 (voir plus bas). JPEG qualité 88, taille d'origine : sur un ordinateur, elle couvre l'écran, et la page de droite doit rester nette quand la caméra s'en approche. |
| `donnees.png` | 768 x 512, opaque. **R** : la profondeur finale (0 le ciel, 1 la pierre au premier plan). **G** : 0,5 partout, l'eau du ruisseau vers 0, le papier des pages vers 1. **B** : la force du vent (feuillage de l'arbre, cimes des arbres du pré, herbe ; le pied des arbres reste fixe). Le ciel se déduit de R. |
| `relief.png` | 768 x 512, opaque. La même profondeur finale, sur 16 bits : **R** l'octet fort, **G** l'octet faible, **B** nul. Le shader s'en sert pour la marche dans la profondeur (la parallaxe et le plongeon). |

| `herbes.webp` | Trois rangs d'herbes, de graminées et de marguerites, l'un sous l'autre, sur fond transparent (1536 x 512 par rang : la bande de la photo entre les lignes 300 et 812). Le shader les plie dans le vent, depuis la racine, entre le pré et la pierre. |

Pas de canal alpha dans `donnees.png` et `relief.png` : le décodeur prémultiplierait les autres canaux par lui. Dans `herbes.webp`, cette prémultiplication est voulue.

### Pourquoi 16 bits pour la profondeur

Pendant le plongeon (« Lire la Bible »), la caméra s'approche de la page de droite : tout grandit autour d'elle, et ce qui est devant un peu plus que ce qui est derrière (le relief). Sur 8 bits, la profondeur va par paliers de 1/255 ; chacun change un peu cet agrandissement, de quelques pixels une fois la page six fois plus près : les bords des pages et les tranches dorées faisaient des marches d'escalier, et le texte de la page de gauche ondulait. Sur 16 bits, les paliers sont 256 fois plus fins.

Le shader lit les deux octets interpolés (bilinéaire) et les recombine : d = (65280 R + 255 G) / 65535. C'est exact, même entre deux pixels où l'octet faible repasse de 255 à 0 (l'octet fort monte alors d'autant) : l'interpolation est linéaire, la recombinaison aussi.

### La profondeur

Le modèle voit bien la pierre et le livre, mais il sature au loin : collines, prés et ciel s'y confondent presque. La profondeur finale :

- vaut 0 dans le ciel (au-dessus d'une ligne de crête tracée à la main, là où le modèle ne voit rien de proche) ;
- étage le lointain (collines, arbres, prés) entre 0,07 et 0,45, avec une rampe verticale (un sol vu en perspective) mêlée au logarithme de la profondeur du modèle ;
- va de 0,6 (le fond de la pierre) à 1 (le premier plan) pour la pierre et le livre ;
- est adoucie (flou gaussien) pour que la parallaxe ne déchire pas les contours.

Les masques de l'eau et du papier sont des tracés à la main (en pixels de l'image d'origine, dans le script).

### Le texte des pages

Les pages montrent le **Psaume 119, versets 71 à 120, de la Segond 1910**, lus dans le corpus de l'application (`assets/corpus/corpus.sqlite.gz`, livre `Ps`) au moment où le script tourne : seuls la référence et les deux numéros de versets sont écrits dans le script, aucun mot. Les mots sont imprimés tels quels, dans l'ordre ; une colonne peut s'arrêter au milieu d'un verset, qui continue en haut de la suivante, comme dans un livre. Le verset 105, celui de l'accueil (« Ta parole est une lampe à mes pieds… »), est au milieu de la colonne de gauche de la page de droite : sa première ligne finit là où plonge la caméra (le point `PAGE` du shader).

L'étape `imprimer_psaume` :

1. **Le papier.** Là où la photo imitait des lettres (le titre « Psaumes » et les grands chiffres compris), le papier se retrouve par une fermeture (le plus clair autour de chaque pixel, puis le plus sombre) : les traits fins disparaissent, l'ombre de la reliure, la lumière du soleil et l'éclat doré restent. Un grain très fin, comme celui du papier autour.
2. **La mise en page,** à plat et en grand : deux colonnes par page, de 43 lignes à gauche et de 31 à droite (autant que sur la photo, où les lignes de la page de droite sont plus grandes : plus serrées, elles s'y mêleraient pendant le plongeon), en Literata (`assets/fonts`), numéros des versets en petit gras, lignes de suite en retrait, justifiées, un blanc entre les strophes de huit versets, un filet entre les colonnes, le titre courant « PSAUMES 119 » (le nom du livre vient aussi du corpus) et son filet.
3. **La pose sur la page.** Pour chaque page, la première et la dernière ligne de texte ont été suivies pas à pas sur les fausses lignes de la photo (à chaque pas, l'inclinaison qui rend les lignes les plus nettes). Une perspective (homographie) sur leurs quatre bouts donne la fuite (les lignes du haut, plus loin, plus serrées) ; un carreau de Coons y ajoute la courbure (les lignes montent depuis la reliure, s'arrondissent, puis redescendent vers la tranche). Chaque pixel de la photo retrouve son point de la page à plat (méthode de Newton), avec 4 x 4 échantillons par pixel contre le crénelage.
4. **L'encre,** brun très sombre, se multiplie au papier, un peu moins noire là où le soleil éblouit, à peine floue, comme sur la photo.

### Les herbes et le vent

Les herbes sont modélisées et rendues par `herbes_blender.py` dans **Blender** (gratuit), à contre-jour comme la photo. Elles n'imitent aucun modèle téléchargé : tout est construit par le script.

Un seul vent traverse la scène, de gauche à droite (la fonction `rafale` du shader) : une brise lente qui fait céder les branches, plier les herbes, courir la lumière sur le pré et dériver le pollen.

## Refaire les images

Avec Python, numpy et Pillow, l'image d'origine et la profondeur du modèle (`.npy`) et les herbes rendues par Blender (`herbes_0.png` à `herbes_2.png`) ; le script lit le corpus et les polices dans `assets/`, et refait les images :

```sh
blender -b --factory-startup --python-exit-code 1 -P tool/scene_accueil/herbes_blender.py -- dossier_herbes
python -P tool/scene_accueil/preparer_scene.py bible.png profondeur.npy assets/images/accueil dossier_herbes
```
