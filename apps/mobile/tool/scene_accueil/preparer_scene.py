"""Prépare les trois images de la scène d'accueil (voir README.md à côté).

    python -P preparer_scene.py <bible.png> <profondeur.npy> <dossier de sortie> <dossier des herbes>

- `<bible.png>` : l'image d'origine (1536 x 1024), fournie par le
  propriétaire du projet.
- `<profondeur.npy>` : la profondeur relative (inverse : grand = proche)
  calculée une fois, hors de l'application, par Depth Anything V2 Small
  (Apache-2.0) sur cette image, en 1036 x 686.

Écrit dans le dossier de sortie :

- `scene.jpg` : l'image, adoucie (un peu moins saturée, hautes lumières
  moins dures), en 1536 x 1024. Sur les pages, l'image d'origine imite des
  lettres : à leur place, le vrai texte du Psaume 119 (Segond 1910), lu
  dans le corpus de l'application (`assets/corpus/corpus.sqlite.gz`) et
  imprimé avec Literata (`assets/fonts`). On garde la taille d'origine :
  sur un ordinateur, l'image couvre tout l'écran, et la page de droite
  doit rester nette quand la caméra s'en approche.
- `donnees.png` : 768 x 512, opaque (pas de canal alpha, que le décodeur
  prémultiplierait) :
    - R : la profondeur finale, 0 pour le ciel, 1 pour la pierre au premier
      plan ;
    - G : 0,5 partout, sauf l'eau du ruisseau (vers 0) et le papier des
      pages (vers 1), qui ne se touchent pas ;
    - B : la force du vent (feuilles de l'arbre, herbe, buissons).
  Le ciel se déduit de R (il est seul à valoir presque 0).
- `relief.png` : la même profondeur sur 16 bits, pour le plongeon (voir
  `relief_16_bits`) ; 768 x 512, opaque, R l'octet fort, G l'octet
  faible, B nul.

Dépend de numpy et Pillow seulement (et de gzip et sqlite3, de la
bibliothèque standard, pour lire le corpus). Les tracés à la main (ligne
des collines, ruisseau, pages, lignes de texte) sont en pixels de l'image
d'origine.
"""

import gzip
import sqlite3
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ASSETS = Path(__file__).resolve().parents[2] / 'assets'
CORPUS = ASSETS / 'corpus' / 'corpus.sqlite.gz'
POLICES = ASSETS / 'fonts'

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

# Le texte imprimé sur les pages : le Psaume 119 de la Segond 1910, lu dans
# le corpus de l'application au moment où le script tourne (voir
# `imprimer_psaume`). Le verset 105, celui de l'accueil, tombe sur la page
# de droite, là où plonge la caméra : sa première ligne finit au point
# `PAGE` du shader (768, 599), au milieu de la colonne de gauche.
LIVRE, CHAPITRE = 'Ps', 119
PREMIER_VERSET, DERNIER_VERSET = 71, 120

# Les deux pages : le milieu (à mi-hauteur des minuscules) de la première
# et de la dernière ligne de texte, de gauche à droite, suivi pas à pas sur
# les lignes de la photo (elles montent depuis la reliure, s'arrondissent,
# puis redescendent vers la tranche). Leurs bouts donnent les bords des
# colonnes, droits. Voir `Page`.
PAGE_GAUCHE = dict(
    haut=[(294, 507), (335, 501.5), (373, 495.8), (412, 490.5), (440, 488),
          (462, 487), (488, 489), (503, 492)],
    bas=[(368, 722), (394, 717.5), (421, 712.6), (447, 707.2), (473, 701.6),
         (500, 695.7), (526, 689.8), (556, 686.4), (577, 683.6),
         (598, 681.8), (618, 681.9), (639, 684.3), (662, 690)],
)
PAGE_DROITE = dict(
    haut=[(608, 527), (629, 520.3), (647, 516.2), (664, 514.1), (681, 513.8),
          (699, 514.8), (716, 516.7), (740, 521.7), (775, 527.5),
          (811, 532.9), (846, 540.6)],
    bas=[(702, 702), (723, 687), (745, 677.5), (768, 672.5), (791, 671),
         (813, 671.5), (836, 674), (850, 676), (891, 682.5), (931, 687.5),
         (975, 690.5)],
)
# Là où la photo imitait des lettres (titre et grands chiffres compris) :
# le papier y est refait avant d'imprimer le psaume.
ENCRE_GAUCHE = [(282, 492), (330, 484), (390, 478), (440, 476), (500, 479),
                (522, 492), (600, 610), (668, 694), (600, 702), (470, 724),
                (372, 748), (345, 700), (315, 600)]
ENCRE_DROITE = [(578, 525), (600, 505), (640, 479), (700, 477), (765, 481),
                (800, 492), (845, 515), (905, 575), (985, 668), (990, 700),
                (940, 702), (840, 692), (760, 694), (712, 714), (688, 712),
                (660, 660), (630, 610), (603, 575)]
# Le signet rouge, qui n'est pas du papier.
SIGNET = [(690, 735), (720, 740), (760, 800), (830, 935), (800, 930),
          (770, 900), (700, 790)]


# Les arbres isolés du pré : centre, ligne du sol, demi-largeur, hauteur
# (en pixels).
ARBRES_DU_PRE = [
    (765, 432, 58, 106), (597, 416, 48, 60), (356, 402, 52, 108),
    (278, 398, 42, 84), (121, 384, 36, 64), (1512, 384, 40, 78),
    (1208, 404, 48, 52), (1300, 378, 58, 48),
]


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


def lire_psaume(corpus):
    """Le nom du livre et les versets (numéro, texte) du passage, tels que
    le corpus de l'application les donne (la Segond 1910)."""
    with gzip.open(corpus) as f:
        octets = f.read()
    base = sqlite3.connect(':memory:')
    base.deserialize(octets)
    (nom,) = base.execute(
        'SELECT nom_court FROM books WHERE id = ?', (LIVRE,)).fetchone()
    versets = base.execute(
        'SELECT number, text FROM verses WHERE book_id = ? AND chapter = ?'
        ' AND number BETWEEN ? AND ? ORDER BY number',
        (LIVRE, CHAPITRE, PREMIER_VERSET, DERNIER_VERSET),
    ).fetchall()
    base.close()
    assert [n for n, _ in versets] == list(
        range(PREMIER_VERSET, DERNIER_VERSET + 1))
    return nom, versets


# La mise en page, en em (la taille du texte) : deux colonnes par page.
# Les lignes par colonne, page de gauche puis page de droite : autant que
# sur la photo, où les lignes de la page de droite sont plus grandes (plus
# serrées, elles s'y mêleraient pendant le plongeon).
RANGEES = (43, 31)
INTERLIGNE = 1.2
COLONNE = 18.0     # la largeur d'une colonne
ENTRE = 1.4        # entre les deux colonnes, un filet au milieu
RETRAIT = 1.0      # les lignes qui continuent un verset
STROPHE = 0.6      # le blanc entre deux strophes de huit versets, en lignes
EM = 40            # pixels par em, à plat


class Polices:
    def __init__(self):
        self.texte = ImageFont.truetype(str(POLICES / 'Literata-Medium.ttf'), EM)
        self.numero = ImageFont.truetype(
            str(POLICES / 'Literata-SemiBold.ttf'), round(EM * 0.72))
        self.titre = ImageFont.truetype(
            str(POLICES / 'Literata-SemiBold.ttf'), round(EM * 1.3))

    def largeur(self, texte, police=None):
        return (police or self.texte).getlength(texte) / EM


def composer(versets, polices):
    """Range les versets dans les quatre colonnes des deux pages, comme dans
    une Bible imprimée : chaque verset commence une ligne, son numéro en
    petit gras ; les lignes qui le continuent sont en retrait, justifiées
    sauf la dernière ; un blanc sépare les strophes de huit versets. Les
    mots sont ceux du corpus, dans l'ordre, sans rien couper ni ajouter.

    Renvoie, par colonne, les morceaux à imprimer (x en em, rang de la
    ligne, texte, police), et le numéro du dernier verset entamé (la page
    peut s'arrêter au milieu d'un verset, comme dans un livre)."""
    espace = polices.largeur(' ')
    colonnes = [[]]
    y = 0.0
    dernier = None
    for numero, texte in versets:
        if (numero - 1) % 8 == 0 and y > 0:
            y += STROPHE
        lignes, courante = [], []
        retrait = polices.largeur(str(numero), polices.numero) + 0.3
        for mot in texte.split(' '):
            essai = ' '.join(courante + [mot])
            if courante and polices.largeur(essai) > COLONNE - retrait:
                lignes.append((retrait, courante))
                courante, retrait = [], RETRAIT
            courante.append(mot)
        lignes.append((retrait, courante))
        for i, (retrait, mots) in enumerate(lignes):
            if y > RANGEES[(len(colonnes) - 1) // 2] - 1 + 1e-6:
                if len(colonnes) == 4:
                    return colonnes, dernier
                colonnes.append([])
                y = 0.0
            if i == 0:
                colonnes[-1].append((0.0, y, str(numero), polices.numero))
            dernier = numero
            largeurs = [polices.largeur(m) for m in mots]
            jeu = espace
            if i < len(lignes) - 1 and len(mots) > 1:
                jeu = (COLONNE - retrait - sum(largeurs)) / (len(mots) - 1)
                if jeu > 3 * espace:
                    jeu = espace
            x = retrait
            for mot, l in zip(mots, largeurs):
                colonnes[-1].append((x, y, mot, polices.texte))
                x += l + jeu
            y += 1
    return colonnes, dernier


def imprimer_page(colonnes, rangees, titre, polices):
    """L'encre d'une page à plat (0 le papier, 1 l'encre), et où tombe le
    bloc de texte : (x, y) du milieu de la première ligne à gauche, largeur
    et hauteur jusqu'au milieu de la dernière ligne, en pixels."""
    largeur = 2 * COLONNE + ENTRE
    hauteur = (rangees - 1) * INTERLIGNE
    marge, dessus, dessous = 1.0, 3.2 * INTERLIGNE, 1.2 * INTERLIGNE
    image = Image.new('L', (round((largeur + 2 * marge) * EM),
                            round((hauteur + dessus + dessous) * EM)), 0)
    dessin = ImageDraw.Draw(image)
    ox, oy = marge * EM, dessus * EM

    def ligne(y):
        return oy + y * INTERLIGNE * EM

    # Le milieu de la ligne est à mi-hauteur des minuscules.
    sous_milieu = 0.255 * EM
    for c, morceaux in enumerate(colonnes):
        x0 = c * (COLONNE + ENTRE)
        for x, y, texte, police in morceaux:
            dessin.text((ox + (x0 + x) * EM, ligne(y) + sous_milieu), texte,
                        font=police, fill=255, anchor='ls')
    # Le filet entre les colonnes, le titre courant et son filet.
    filet = 0.05 * EM
    milieu = ox + (COLONNE + ENTRE / 2) * EM
    dessin.rectangle((milieu - filet / 2, ligne(-0.8), milieu + filet / 2,
                      ligne(rangees - 0.6)), fill=255)
    dessin.rectangle((ox, ligne(-1.15) - filet / 2, ox + largeur * EM,
                      ligne(-1.15) + filet / 2), fill=255)
    approche = 0.18
    total = sum(polices.largeur(c, polices.titre) for c in titre)
    total += approche * (len(titre) - 1)
    x = ox + (largeur - total) / 2 * EM
    for c in titre:
        dessin.text((x, ligne(-2.0) + sous_milieu), c, font=polices.titre,
                    fill=255, anchor='ls')
        x += (polices.largeur(c, polices.titre) + approche) * EM
    encre = np.asarray(image, dtype=np.float32) / 255
    return encre, (ox, oy, largeur * EM, hauteur * EM)


def homographie(coins):
    """La perspective qui envoie le carré unité sur les quatre coins (haut
    gauche, haut droit, bas droit, bas gauche)."""
    a, b = [], []
    for (u, v), (x, y) in zip([(0, 0), (1, 0), (1, 1), (0, 1)], coins):
        a += [[u, v, 1, 0, 0, 0, -u * x, -v * x], [0, 0, 0, u, v, 1, -u * y, -v * y]]
        b += [x, y]
    return np.append(np.linalg.solve(np.array(a, float), np.array(b, float)),
                     1).reshape(3, 3)


def projeter(h, u, v):
    w = h[2, 0] * u + h[2, 1] * v + h[2, 2]
    return np.stack([(h[0, 0] * u + h[0, 1] * v + h[0, 2]) / w,
                     (h[1, 0] * u + h[1, 1] * v + h[1, 2]) / w], -1)


def couper(base, vers, ligne):
    """Pour chaque demi-droite base + t vers, le t où elle croise la ligne
    brisée (prolongée à ses deux bouts), le plus proche de 0."""
    ligne = np.asarray(ligne, dtype=float)
    ligne = np.vstack([ligne[0] - 2 * (ligne[1] - ligne[0]), ligne,
                       ligne[-1] + 2 * (ligne[-1] - ligne[-2])])
    t = np.full(len(base), np.nan)
    for a, b in zip(ligne[:-1], ligne[1:]):
        e = b - a
        det = vers[:, 1] * e[0] - vers[:, 0] * e[1]
        r = a - base
        with np.errstate(divide='ignore', invalid='ignore'):
            ti = (r[:, 1] * e[0] - r[:, 0] * e[1]) / det
            si = (vers[:, 0] * r[:, 1] - vers[:, 1] * r[:, 0]) / det
        ok = (si >= 0) & (si <= 1) & (np.abs(det) > 1e-12)
        t = np.where(ok & (np.isnan(t) | (np.abs(ti) < np.abs(t))), ti, t)
    assert not np.isnan(t).any()
    return t


class Page:
    """Le bloc de texte d'une page de la photo : (u, v) dans le carré unité
    (u de gauche à droite, v du milieu de la première ligne au milieu de la
    dernière) -> pixel de l'image.

    Une perspective (homographie) sur les quatre coins donne la fuite : les
    lignes du haut, plus loin, sont plus serrées. Par-dessus, un carreau de
    Coons ajoute la courbure : l'écart entre la première (la dernière)
    ligne tracée sur la photo et sa version droite se répartit d'une ligne
    à l'autre, en douceur. Les bords des colonnes restent droits, comme des
    droites parallèles à la reliure."""

    def __init__(self, haut, bas, n=257):
        coins = [haut[0], haut[-1], bas[-1], bas[0]]
        self.h = homographie(coins)
        self.s = np.linspace(0, 1, n)
        zero, un = np.zeros(n), np.ones(n)
        self.ecart_haut = self._ecart(self.s, zero, un, haut)
        self.ecart_bas = self._ecart(self.s, un, zero, bas)

    def _ecart(self, u, v, autre_v, ligne):
        """Pour chaque u, de combien la ligne tracée s'écarte de la ligne
        droite, mesuré le long de la verticale de la page en u."""
        base = projeter(self.h, u, v)
        vers = projeter(self.h, u, autre_v) - base
        vers /= np.linalg.norm(vers, axis=1, keepdims=True)
        return vers * couper(base, vers, ligne)[:, None]

    def _le_long(self, ecart, u):
        return np.stack([np.interp(u, self.s, ecart[:, 0]),
                         np.interp(u, self.s, ecart[:, 1])], -1)

    def point(self, u, v):
        return (projeter(self.h, u, v)
                + (1 - v)[..., None] * self._le_long(self.ecart_haut, u)
                + v[..., None] * self._le_long(self.ecart_bas, u))

    def inverse(self, xy):
        """Les (u, v) des pixels xy (n, 2), par la méthode de Newton, en
        partant de la seule perspective."""
        uv = projeter(np.linalg.inv(self.h), xy[:, 0], xy[:, 1])
        e = 1e-4
        for _ in range(10):
            u, v = uv[:, 0], uv[:, 1]
            f = self.point(u, v) - xy
            du = (self.point(u + e, v) - self.point(u - e, v)) / (2 * e)
            dv = (self.point(u, v + e) - self.point(u, v - e)) / (2 * e)
            det = du[:, 0] * dv[:, 1] - du[:, 1] * dv[:, 0]
            pas = np.stack([f[:, 0] * dv[:, 1] - f[:, 1] * dv[:, 0],
                            du[:, 0] * f[:, 1] - du[:, 1] * f[:, 0]], -1)
            uv = np.clip(uv - pas / det[:, None], -1, 2)
        return uv


def poser(encre, bloc, page, finesse=4):
    """L'encre à plat posée sur la page de la photo : pour chaque pixel, la
    part couverte d'encre, moyenne de finesse x finesse échantillons (un
    anticrénelage) lus dans l'image à plat."""
    ox, oy, largeur, hauteur = bloc
    h, w = encre.shape
    # La boîte de l'image à plat, une fois posée.
    t = np.linspace(0, 1, 64)
    u0, u1 = -ox / largeur, (w - ox) / largeur
    v0, v1 = -oy / hauteur, (h - oy) / hauteur
    bord = np.concatenate([
        page.point(u0 + (u1 - u0) * t, np.full_like(t, v0)),
        page.point(u0 + (u1 - u0) * t, np.full_like(t, v1)),
        page.point(np.full_like(t, u0), v0 + (v1 - v0) * t),
        page.point(np.full_like(t, u1), v0 + (v1 - v0) * t),
    ])
    x0, y0 = np.floor(bord.min(0)).astype(int) - 2
    x1, y1 = np.ceil(bord.max(0)).astype(int) + 2
    x0, y0 = max(x0, 0), max(y0, 0)
    x1, y1 = min(x1, LARGEUR), min(y1, HAUTEUR)
    sous = (np.arange(finesse) + 0.5) / finesse
    xs = (np.arange(x0, x1)[:, None] + sous[None, :]).ravel()
    ys = (np.arange(y0, y1)[:, None] + sous[None, :]).ravel()
    gx, gy = np.meshgrid(xs, ys)
    uv = page.inverse(np.stack([gx.ravel(), gy.ravel()], -1))
    # Dans l'image à plat (centres des pixels en + 0,5), bilinéaire.
    px = ox + uv[:, 0] * largeur - 0.5
    py = oy + uv[:, 1] * hauteur - 0.5
    ix, iy = np.floor(px).astype(int), np.floor(py).astype(int)
    fx, fy = px - ix, py - iy
    dedans = (ix >= 0) & (iy >= 0) & (ix < w - 1) & (iy < h - 1)
    ix, iy = np.clip(ix, 0, w - 2), np.clip(iy, 0, h - 2)
    valeur = ((encre[iy, ix] * (1 - fx) + encre[iy, ix + 1] * fx) * (1 - fy)
              + (encre[iy + 1, ix] * (1 - fx) + encre[iy + 1, ix + 1] * fx) * fy)
    valeur = np.where(dedans, valeur, 0)
    valeur = valeur.reshape(y1 - y0, finesse, x1 - x0, finesse).mean((1, 3))
    couverture = np.zeros((HAUTEUR, LARGEUR), dtype=np.float32)
    couverture[y0:y1, x0:x1] = valeur
    return couverture


def imprimer_psaume(rgb, corpus):
    """Les pages de la photo imitaient des lettres, qu'aucune Bible ne
    contient. On y imprime le vrai texte : le Psaume 119 de la Segond 1910,
    lu dans le corpus de l'application.

    - Le papier sous les fausses lettres se retrouve par une fermeture (le
      plus clair autour de chaque pixel, puis le plus sombre : les traits
      fins disparaissent, l'ombre de la reliure et la lumière restent).
    - Le texte est composé et imprimé à plat, en grand (deux colonnes de
      Literata, numéros des versets en petit gras, titre courant), puis
      posé sur chaque page en suivant sa forme (voir `Page`), avec un
      anticrénelage.
    - L'encre, brun très sombre, se multiplie au papier : le dégradé du
      soleil, l'ombre de la reliure et l'éclat doré restent dessous ; un
      peu moins noire là où la lumière éblouit, et à peine floue, comme
      sur la photo."""
    nom, versets = lire_psaume(corpus)
    polices = Polices()
    colonnes, dernier = composer(versets, polices)
    assert dernier == DERNIER_VERSET and len(colonnes) == 4, dernier
    titre = f'{nom.upper()} {CHAPITRE}'

    image = Image.fromarray((rgb * 255 + 0.5).astype(np.uint8))
    papier = image.filter(ImageFilter.MaxFilter(7)).filter(ImageFilter.MinFilter(7))
    papier = papier.filter(ImageFilter.GaussianBlur(3))
    papier = np.asarray(papier, dtype=np.float32) / 255
    zone = lissage(np.clip(trace(ENCRE_GAUCHE) + trace(ENCRE_DROITE), 0, 1), 2)
    # Un grain très fin, comme celui du papier autour.
    grain = lissage(np.random.default_rng(119).normal(size=zone.shape), 0.7)
    papier = papier * (1 + 0.009 * grain[..., None] / grain.std())
    propre = rgb + (papier - rgb) * zone[..., None]

    couverture = np.zeros((HAUTEUR, LARGEUR), dtype=np.float32)
    for page, morceaux, rangees in ((PAGE_GAUCHE, colonnes[:2], RANGEES[0]),
                                    (PAGE_DROITE, colonnes[2:], RANGEES[1])):
        encre, bloc = imprimer_page(morceaux, rangees, titre, polices)
        couverture = np.maximum(couverture, poser(encre, bloc, Page(**page)))
    couverture = lissage(couverture, 0.35)
    luma = propre @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    eblouie = lisse(np.clip((luma - 0.72) / 0.23, 0, 1))[..., None]
    eblouie = 1 - np.array([0.55, 0.45, 0.4], np.float32) * eblouie
    sombre = np.array([0.86, 0.92, 0.93], np.float32)
    encre = couverture[..., None] * sombre * eblouie
    return propre * (1 - encre)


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


def assembler_herbes(dossier, sortie):
    """Les trois rangs d'herbes rendus par Blender (`herbes_blender.py`),
    l'un sous l'autre dans `herbes.webp`, du plus lointain au plus
    proche."""
    rangs = [Image.open(f'{dossier}/herbes_{i}.png').convert('RGBA')
             for i in range(3)]
    largeur, hauteur = rangs[0].size
    planche = Image.new('RGBA', (largeur, 3 * hauteur))
    for i, rang in enumerate(rangs):
        planche.paste(rang, (0, i * hauteur))
    planche.save(f'{sortie}/herbes.webp', quality=86, alpha_quality=92,
                 method=6)


def main(source, profondeur, sortie, herbes):
    assembler_herbes(herbes, sortie)
    image = Image.open(source).convert('RGB')
    assert image.size == (LARGEUR, HAUTEUR), image.size
    rgb = np.asarray(image, dtype=np.float32) / 255
    douce = adoucir(imprimer_psaume(rgb, CORPUS))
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
    # Les arbres du pré : la cime bouge, le pied tient au sol.
    cimes = np.zeros_like(herbe)
    for cx, sol, rx, haut in ARBRES_DU_PRE:
        dx = (x * LARGEUR - cx) / rx
        dy = (sol - y * HAUTEUR) / haut
        dedans = np.clip(3 * (1 - dx * dx - (2 * dy - 1) ** 2), 0, 1)
        cimes = np.maximum(cimes, dedans * np.clip(dy, 0, 1) * 0.75)
    vent = np.maximum(herbe, cimes) * (1 - ciel) * (1 - passage) * (1 - eau)
    vent = lissage(vent, 2)
    # Le feuillage déborde un peu sur le ciel : une feuille poussée par le
    # vent n'est pas coupée au bord du masque (le ciel, lisse, le cache).
    bord = Image.fromarray((feuillage * 255).astype(np.uint8))
    bord = np.asarray(bord.filter(ImageFilter.MaxFilter(17)), np.float32) / 255
    vent = np.maximum(vent, lissage(bord, 5) * (y < 0.36))

    donnees = np.stack([profondeur_finale, eau_papier, vent], -1)
    donnees = Image.fromarray((np.clip(donnees, 0, 1) * 255 + 0.5).astype(np.uint8))
    donnees = donnees.resize((LARGEUR_DONNEES, HAUTEUR_DONNEES), Image.LANCZOS)
    donnees.save(f'{sortie}/donnees.png', optimize=True)

    # La même profondeur, en 16 bits : le plongeon s'y fie (voir
    # `relief_16_bits`).
    relief_16_bits(profondeur_finale).save(f'{sortie}/relief.png', optimize=True)


def relief_16_bits(profondeur):
    """La profondeur finale sur 16 bits, dans une image opaque de la taille
    de `donnees.png` : R l'octet fort, G l'octet faible, B nul.

    Sur 8 bits, chaque palier de profondeur décale l'image de plusieurs
    pixels quand la caméra plonge : les bords des pages font des marches
    d'escalier et le texte ondule. Le shader relit d = (256 R + G) / 65535
    sur des valeurs déjà interpolées (bilinéaire) : c'est exact, car
    l'interpolation est linéaire et le décodage aussi ; quand l'octet
    faible repasse de 255 à 0, l'octet fort monte d'autant."""
    p = Image.fromarray(np.clip(profondeur, 0, 1).astype(np.float32), 'F')
    p = np.asarray(p.resize((LARGEUR_DONNEES, HAUTEUR_DONNEES), Image.LANCZOS))
    n = np.round(np.clip(p, 0, 1) * 65535).astype(np.uint32)
    octets = np.stack([n >> 8, n & 255, np.zeros_like(n)], -1).astype(np.uint8)
    return Image.fromarray(octets, 'RGB')


if __name__ == '__main__':
    main(*sys.argv[1:5])
