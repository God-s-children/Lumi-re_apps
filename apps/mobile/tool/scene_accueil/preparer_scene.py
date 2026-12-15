"""Prépare les deux images de la scène d'accueil (voir README.md à côté).

    python -P preparer_scene.py <bible.png> <profondeur.npy> <dossier de sortie>

- `<bible.png>` : l'image d'origine (1536 x 1024), fournie par le
  propriétaire du projet.
- `<profondeur.npy>` : la profondeur relative (inverse : grand = proche)
  calculée une fois, hors de l'application, par Depth Anything V2 Small
  (Apache-2.0) sur cette image, en 1036 x 686.

Écrit dans le dossier de sortie :

- `scene.jpg` : l'image, adoucie (un peu moins saturée, hautes lumières
  moins dures), le texte des pages réduit à des traits gris (l'image
  d'origine y imite des lettres), en 1536 x 1024. On garde la taille d'origine : sur un
  ordinateur, l'image couvre tout l'écran, et la page de droite doit rester
  nette quand la caméra s'en approche.
- `donnees.png` : 768 x 512, opaque (pas de canal alpha, que le décodeur
  prémultiplierait) :
    - R : la profondeur finale, 0 pour le ciel, 1 pour la pierre au premier
      plan ;
    - G : 0,5 partout, sauf l'eau du ruisseau (vers 0) et le papier des
      pages (vers 1), qui ne se touchent pas ;
    - B : la force du vent (feuilles de l'arbre, herbe, buissons).
  Le ciel se déduit de R (il est seul à valoir presque 0).

Dépend de numpy et Pillow seulement. Les tracés à la main (ligne des
collines, ruisseau, pages) sont en pixels de l'image d'origine.
"""

import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

LARGEUR, HAUTEUR = 1536, 1024
LARGEUR_DONNEES, HAUTEUR_DONNEES = 768, 512

# La crête des collines, de gauche à droite : au-dessus, c'est le ciel (ou
# l'arbre, que la profondeur du modèle distingue).
CRETE = [
    (0, 120), (250, 145), (300, 150), (350, 155), (400, 165), (450, 180),
    (500, 190), (550, 200), (600, 205), (650, 210), (700, 215), (736, 222),
    (786, 228), (836, 235), (886, 240), (936, 248), (986, 258), (1036, 262),
    (1086, 262), (1136, 255), (1186, 245), (1236, 238), (1286, 232),
    (1336, 228), (1386, 222), (1436, 215), (1486, 210), (1536, 208),
]

# Le ruisseau, à droite du livre, et les deux pierres qui en sortent.
RUISSEAU = [
    (1160, 455), (1210, 460), (1240, 480), (1280, 520), (1360, 555),
    (1450, 570), (1536, 585), (1536, 725), (1420, 700), (1300, 665),
    (1200, 640), (1120, 612), (1060, 585), (1010, 548), (1040, 515),
    (1100, 485),
]
PIERRES_DU_RUISSEAU = [((1287, 645), (78, 24)), ((1262, 540), (32, 12))]

# Le papier des deux pages ouvertes, tranches dorées comprises.
PAGES = [
    (245, 490), (330, 478), (430, 470), (500, 478), (543, 505), (580, 478),
    (660, 468), (760, 480), (830, 505), (880, 545), (940, 610), (1000, 670),
    (1060, 730), (1060, 750), (900, 760), (760, 762), (690, 770),
    (620, 775), (560, 790), (450, 795), (330, 800), (240, 812), (196, 700),
    (188, 540),
]
# Les blocs de texte imprimés sur les deux pages (titre courant et
# « Psaumes » compris). L'image d'origine y montre de fausses lettres, que
# l'approche de la caméra agrandirait : elles deviennent des traits gris
# (voir `abstraire_texte`).
TEXTE_GAUCHE = [(284, 479), (528, 479), (536, 490), (650, 702), (370, 748)]
TEXTE_DROITE = [(565, 500), (636, 478), (765, 478), (835, 508), (1002, 700),
                (690, 738)]
# Le signet rouge, qui n'est pas du papier.
SIGNET = [(690, 735), (720, 740), (760, 800), (830, 935), (800, 930),
          (770, 900), (700, 790)]


def lissage(m, rayon):
    """Flou gaussien (séparable, bords répétés) d'un tableau de flottants."""
    n = int(np.ceil(rayon * 3))
    noyau = np.exp(-0.5 * (np.arange(-n, n + 1) / rayon) ** 2)
    noyau = (noyau / noyau.sum()).astype(np.float32)
    m = np.asarray(m, dtype=np.float32)
    for axe in (0, 1):
        etendu = np.pad(m, [(n, n) if a == axe else (0, 0) for a in (0, 1)],
                        mode='edge')
        m = sum(
            k * np.take(etendu, np.arange(i, i + m.shape[axe]), axis=axe)
            for i, k in enumerate(noyau)
        )
    return m


def trace(points, taille=(LARGEUR, HAUTEUR)):
    image = Image.new('L', taille, 0)
    ImageDraw.Draw(image).polygon(points, fill=255)
    return np.asarray(image, dtype=np.float32) / 255


def affiner_crete(rgb, crete):
    """La crête tracée à la main n'est qu'approchée : dans chaque colonne,
    on la descend ou la remonte jusqu'à la vraie limite entre le ciel et la
    colline, là où la lumière chute le plus (le ciel est plus clair)."""
    luma = lissage(rgb @ np.array([0.2126, 0.7152, 0.0722], np.float32), 1.5)
    chute = np.zeros_like(luma)
    chute[3:-3] = luma[:-6] - luma[6:]
    affinee = crete.copy()
    for x in range(LARGEUR):
        haut = int(crete[x]) - 12
        bas = int(crete[x]) + 40
        affinee[x] = haut + int(np.argmax(chute[haut:bas, x]))
    # Le disque du soleil, plus clair que tout, creuserait une encoche :
    # devant lui, la crête passe tout droit.
    a, b = 985, 1115
    affinee[a:b] = np.linspace(affinee[a], affinee[b], b - a)
    # Une crête sans dents : médiane puis lissage le long de la ligne.
    n = 15
    etendue = np.pad(affinee, n, mode='edge')
    affinee = np.array([np.median(etendue[x:x + 2 * n + 1])
                        for x in range(LARGEUR)])
    affinee = lissage(affinee[None, :], 3)[0]
    # À gauche, l'arbre cache la crête : on garde le tracé.
    return np.where(np.arange(LARGEUR) < 250, crete, affinee)


def lisse(x):
    """Le palier doux (smoothstep) de 0 à 1, pour x déjà dans [0, 1]."""
    return x * x * (3 - 2 * x)


def abstraire_texte(rgb):
    """Sur les pages, le texte de l'image n'est qu'une imitation : de
    fausses lettres, qu'aucune Bible ne contient. L'application ne montre
    que le vrai texte de la Segond 1910 ; ici, chaque ligne devient un trait
    gris, comme un texte vu de trop loin pour être lu.

    - Le papier sous l'encre se retrouve en prenant, autour de chaque
      pixel, le plus clair (les lettres sont plus foncées que lui), puis en
      l'adoucissant : l'ombre de la reliure et la lumière du soleil restent.
    - L'encre, étalée le long des lignes (à l'horizontale, les lignes
      penchent à peine), puis posée en gris léger sur ce papier.
    """
    luma_poids = np.array([0.2126, 0.7152, 0.0722], np.float32)
    blocs = np.clip(trace(TEXTE_GAUCHE) + trace(TEXTE_DROITE), 0, 1)
    blocs = lissage(blocs, 2)
    image = Image.fromarray((rgb * 255 + 0.5).astype(np.uint8))
    papier = image.filter(ImageFilter.MaxFilter(9))
    papier = papier.filter(ImageFilter.GaussianBlur(5))
    papier = np.asarray(papier, dtype=np.float32) / 255
    luma_papier = papier @ luma_poids
    encre = (luma_papier - rgb @ luma_poids) / np.maximum(luma_papier, 1e-3)
    encre = np.clip(encre, 0, 1)
    # Les lettres effacées (avec leur bord adouci) ; ailleurs, l'image
    # reste telle quelle, sans halo sur les bords des pages.
    tache = Image.fromarray((encre * 255).astype(np.uint8))
    tache = np.asarray(tache.filter(ImageFilter.MaxFilter(3)), np.float32)
    tache = lisse(np.clip((tache / 255 - 0.04) / 0.11, 0, 1))
    propre = rgb + (papier - rgb) * tache[..., None]
    # Les traits : l'encre étalée sur 15 pixels le long de la ligne.
    n = 7
    cumul = np.cumsum(np.pad(encre, ((0, 0), (n + 1, n)), mode='edge'), axis=1)
    etalee = (cumul[:, 2 * n + 1:] - cumul[:, :-2 * n - 1]) / (2 * n + 1)
    etalee = lissage(etalee, 0.6)
    traits = lisse(np.clip((etalee * 1.6 - 0.10) / 0.30, 0, 1))
    gris = propre * (1 - 0.3 * traits[..., None])
    return rgb + (gris - rgb) * blocs[..., None]


def adoucir(rgb):
    """Une heure dorée plus douce : un peu moins de saturation (surtout
    pour les oranges les plus vifs du ciel), et une épaule sur les hautes
    lumières, pour que le soleil et ses reflets ne brûlent plus."""
    luma = rgb @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
    saturation = rgb.max(-1) - rgb.min(-1)
    garde = 0.88 - 0.12 * saturation
    rgb = luma[..., None] + (rgb - luma[..., None]) * garde[..., None]
    seuil = 0.74
    au_dessus = np.maximum(luma - seuil, 0)
    nouvelle = np.where(
        luma > seuil,
        seuil + (1 - seuil) * 0.9 * (1 - np.exp(-au_dessus / (1 - seuil))),
        luma,
    )
    rgb = rgb * (nouvelle / np.maximum(luma, 1e-4))[..., None]
    return np.clip(rgb, 0, 1)


def main(source, profondeur, sortie):
    image = Image.open(source).convert('RGB')
    assert image.size == (LARGEUR, HAUTEUR), image.size
    rgb = np.asarray(image, dtype=np.float32) / 255
    douce = adoucir(abstraire_texte(rgb))
    Image.fromarray((douce * 255 + 0.5).astype(np.uint8)).save(
        f'{sortie}/scene.jpg', quality=88, optimize=True, progressive=True,
    )

    # La profondeur du modèle, à la taille de l'image.
    d = np.load(profondeur).astype(np.float32)
    d = np.asarray(
        Image.fromarray(d).resize((LARGEUR, HAUTEUR), Image.BICUBIC),
        dtype=np.float32,
    )
    d = np.maximum(d, 0)
    y = (np.arange(HAUTEUR, dtype=np.float32)[:, None] + 0.5) / HAUTEUR
    y = np.broadcast_to(y, (HAUTEUR, LARGEUR))

    # Le ciel : au-dessus de la crête, là où le modèle ne voit rien de
    # proche (les trous entre les feuilles de l'arbre en font partie).
    crete = affiner_crete(rgb, np.interp(np.arange(LARGEUR), *zip(*CRETE)))
    crete = crete / HAUTEUR
    ciel = (y < crete[None, :]) & (d < 0.12)
    ciel = lissage(ciel.astype(np.float32), 1.5)

    # Le lointain (collines, prés, arbres) : le modèle sature et les
    # confond presque ; une rampe verticale (un sol vu en perspective) et
    # son logarithme les étagent.
    log = np.log1p(d * 8) / np.log1p(1.5 * 8)
    rampe = np.clip((y - 0.22) / (0.62 - 0.22), 0, 1)
    lointain = 0.07 + 0.38 * np.clip(np.maximum(log, 0.5 * (log + rampe)), 0, 1)

    # Le proche (la pierre et le livre) : de 0,6 au fond de la pierre à 1
    # au premier plan. Le passage de l'un à l'autre se fait en douceur.
    proche = 0.6 + 0.4 * np.clip((d - 2.5) / (8.7 - 2.5), 0, 1)
    passage = np.clip((d - 0.9) / (2.4 - 0.9), 0, 1)
    passage = passage * passage * (3 - 2 * passage)
    profondeur_finale = lointain + (proche - lointain) * passage
    profondeur_finale = profondeur_finale * (1 - ciel)
    # Des bords adoucis : la parallaxe ne déchire pas les contours.
    profondeur_finale = lissage(profondeur_finale, 2.5)

    # L'eau et le papier.
    eau = trace(RUISSEAU)
    for (cx, cy), (rx, ry) in PIERRES_DU_RUISSEAU:
        pierre = Image.new('L', (LARGEUR, HAUTEUR), 0)
        ImageDraw.Draw(pierre).ellipse((cx - rx, cy - ry, cx + rx, cy + ry),
                                       fill=255)
        eau = eau * (1 - np.asarray(pierre, dtype=np.float32) / 255)
    eau = lissage(eau, 3)
    papier = trace(PAGES) * (1 - trace(SIGNET))
    papier = lissage(papier, 2)
    eau_papier = 0.5 + 0.5 * papier - 0.5 * eau

    # Le vent : fort dans le feuillage de l'arbre (plus au bout des
    # branches qu'au tronc), léger dans l'herbe et les buissons, nul sur la
    # pierre, le livre, l'eau et le ciel.
    x = (np.arange(LARGEUR, dtype=np.float32)[None, :] + 0.5) / LARGEUR
    x = np.broadcast_to(x, (HAUTEUR, LARGEUR))
    # L'arbre : le seul relief que le modèle voit en haut à gauche.
    arbre = ((x < 0.42) & (y < 0.36) & (d > 0.25)).astype(np.float32)
    feuillage = arbre * (0.45 + 0.55 * np.clip(x / 0.3, 0, 1))
    # L'herbe : rien sur les collines lointaines, de plus en plus près
    # du premier plan.
    sous_crete = np.clip((y - crete[None, :] - 0.04) / 0.12, 0, 1)
    herbe = sous_crete * (0.3 + 0.4 * np.clip((y - 0.3) / 0.3, 0, 1))
    vent = np.maximum(feuillage, herbe) * (1 - ciel) * (1 - passage) * (1 - eau)
    vent = lissage(vent, 2)

    donnees = np.stack([profondeur_finale, eau_papier, vent], -1)
    donnees = Image.fromarray((np.clip(donnees, 0, 1) * 255 + 0.5).astype(np.uint8))
    donnees = donnees.resize((LARGEUR_DONNEES, HAUTEUR_DONNEES), Image.LANCZOS)
    donnees.save(f'{sortie}/donnees.png', optimize=True)


if __name__ == '__main__':
    main(*sys.argv[1:4])
