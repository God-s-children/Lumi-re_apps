"""Modélise et rend dans Blender les herbes qui poussent derrière la pierre
de la scène d'accueil (voir README.md à côté).

    blender -b --factory-startup --python-exit-code 1 \
        -P herbes_blender.py -- <dossier de sortie>

Écrit `herbes_0.png`, `herbes_1.png` et `herbes_2.png` : trois rangs, du
plus lointain au plus proche, sur fond transparent. Chaque rang est rendu
droit, sans vent : c'est le shader qui plie les tiges depuis leur racine,
chaque rang à son rythme. Il n'y a donc ni film à charger, ni boucle.

Une unité vaut 100 pixels de la photo ; la caméra, orthographique, voit
exactement la bande de la photo entre les lignes HAUT et BAS.
"""

import math
import random
import sys

import bpy

HAUT, BAS = 300, 812
LARGEUR, HAUTEUR = 1536, 1024

# Le bord arrière de la pierre, en pixels de la photo : les racines sont
# juste dessous, cachées par la pierre.
BORD = [(0, 545), (150, 545), (925, 572), (1000, 583), (1100, 606),
        (1200, 637), (1300, 662), (1400, 692), (1536, 738)]


def interpoler(points, x):
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        if x <= x1:
            return y0 + (y1 - y0) * (x - x0) / (x1 - x0)
    return points[-1][1]


# Hauteur des herbes (pixels) selon la place : basses devant le ruisseau,
# qui doit rester visible, hautes sur les bords.
TAILLE_DROITE = [(925, 34), (985, 90), (1080, 112), (1150, 62), (1260, 60),
                 (1360, 120), (1460, 215), (1536, 265)]
TAILLE_GAUCHE = [(0, 210), (70, 150), (128, 60)]


def matiere(nom, base, transmise, rugosite=0.55):
    m = bpy.data.materials.new(nom)
    m.use_nodes = True
    n, l = m.node_tree.nodes, m.node_tree.links
    n.clear()
    sortie = n.new('ShaderNodeOutputMaterial')
    melange = n.new('ShaderNodeMixShader')
    melange.inputs[0].default_value = 0.55
    dessus = n.new('ShaderNodeBsdfPrincipled')
    dessus.inputs['Roughness'].default_value = rugosite
    travers = n.new('ShaderNodeBsdfTranslucent')
    teinte = n.new('ShaderNodeAttribute')
    teinte.attribute_name = 'teinte'
    for couleur, cible in ((base, dessus.inputs['Base Color']),
                           (transmise, travers.inputs['Color'])):
        mix = n.new('ShaderNodeMix')
        mix.data_type = 'RGBA'
        mix.blend_type = 'MULTIPLY'
        mix.inputs['Factor'].default_value = 1
        entrees = [e for e in mix.inputs if e.type == 'RGBA']
        entrees[0].default_value = (*couleur, 1)
        l.new(teinte.outputs['Color'], entrees[1])
        l.new([s for s in mix.outputs if s.type == 'RGBA'][0], cible)
    l.new(dessus.outputs[0], melange.inputs[1])
    l.new(travers.outputs[0], melange.inputs[2])
    l.new(melange.outputs[0], sortie.inputs[0])
    return m


class Maille:
    """Un maillage qu'on remplit ruban par ruban, avec une teinte par
    sommet (sombre au pied, où la lumière n'entre pas)."""

    def __init__(self):
        self.sommets, self.faces, self.teintes, self.matieres = [], [], [], []

    def ruban(self, axe, largeurs, travers, teintes, matiere, creux=0.0):
        """Un ruban plié en V le long de [axe] : une feuille d'herbe."""
        debut = len(self.sommets)
        for p, w, t in zip(axe, largeurs, teintes):
            tx, ty = travers
            for cote, prof in ((-1, 0), (0, creux * w), (1, 0)):
                self.sommets.append((p[0] + tx * cote * w,
                                     p[1] + ty * cote * w + prof, p[2]))
                self.teintes.append(t)
        for i in range(len(axe) - 1):
            a, b = debut + 3 * i, debut + 3 * i + 3
            for k in (0, 1):
                self.faces.append((a + k, a + k + 1, b + k + 1, b + k))
                self.matieres.append(matiere)

    def grain(self, centre, direction, longueur, epaisseur, teinte, matiere):
        """Un grain allongé (épillet, pétale) : un losange en volume."""
        d = len(self.sommets)
        cx, cy, cz = centre
        dx, dz = direction
        e = epaisseur
        self.sommets += [
            (cx, cy, cz),
            (cx + dx * longueur * .45 - dz * e, cy, cz + dz * longueur * .45 + dx * e),
            (cx + dx * longueur * .45, cy - e, cz + dz * longueur * .45),
            (cx + dx * longueur * .45 + dz * e, cy, cz + dz * longueur * .45 - dx * e),
            (cx + dx * longueur, cy, cz + dz * longueur),
        ]
        self.teintes += [teinte] * 5
        self.faces += [(d, d + 1, d + 2), (d, d + 2, d + 3),
                       (d + 4, d + 2, d + 1), (d + 4, d + 3, d + 2)]
        self.matieres += [matiere] * 4

    def objet(self, nom, matieres):
        m = bpy.data.meshes.new(nom)
        m.from_pydata(self.sommets, [], self.faces)
        for mat in matieres:
            m.materials.append(mat)
        m.polygons.foreach_set('material_index', self.matieres)
        attr = m.color_attributes.new('teinte', 'FLOAT_COLOR', 'POINT')
        attr.data.foreach_set('color', [c for t in self.teintes for c in (*t, 1)])
        m.shade_smooth()
        o = bpy.data.objects.new(nom, m)
        bpy.context.scene.collection.objects.link(o)
        return o


def tige(x, z, hauteur, penche, courbe, r, pas=12):
    """L'axe d'une tige : elle monte, penche, et retombe un peu au bout."""
    y = r.uniform(-.25, .25)
    points = []
    for i in range(pas + 1):
        u = i / pas
        points.append((x + hauteur * (penche * u + courbe * u ** 2.4), y,
                       z + hauteur * (u - .28 * abs(courbe) * u ** 3)))
    return points


def nuance(r, u, chaleur=0.0):
    """Sombre au pied, claire au bout ; chaque brin a sa couleur."""
    ombre = .07 + .93 * min(1, u * 1.15) ** 1.7
    return ombre * (1 + chaleur), ombre * (1 + .3 * chaleur), ombre * (1 - .4 * chaleur)


def planter(m, r, rang, x, taille):
    z = (HAUTEUR - interpoler(BORD, x)) / 100 - .22
    h = taille / 100 + .22
    sorte = r.random()
    chaleur = r.uniform(-.25, .60)
    if sorte < .84:
        # Une feuille d'herbe, longue et fine, vue plus ou moins de profil.
        hauteur = h * r.uniform(.45, 1.0)
        axe = tige(x / 100, z, hauteur, r.gauss(.04, .16),
                   r.choice((-1, 1)) * r.uniform(.05, .55), r)
        w = r.uniform(.016, .036) * (.75 + .12 * rang) * min(1.25, .6 + hauteur * .35)
        n = len(axe) - 1
        larg = [w * (1 - (i / n) ** 2.2) * (.7 + .3 * min(1, 4 * i / n)) + .0015
                for i in range(n + 1)]
        a = r.uniform(-.9, .9)
        m.ruban(axe, larg, (math.cos(a), math.sin(a)),
                [nuance(r, i / n, chaleur) for i in range(n + 1)], 0, .5)
    elif sorte < .965:
        # Une graminée : une tige fine et son épi, dont les grains prennent
        # la lumière.
        hauteur = h * r.uniform(.85, 1.25)
        axe = tige(x / 100, z, hauteur, r.gauss(.05, .1),
                   r.choice((-1, 1)) * r.uniform(.1, .4), r, 16)
        n = len(axe) - 1
        m.ruban(axe, [.0075] * (n + 1), (1, 0),
                [nuance(r, i / n, .35) for i in range(n + 1)], 0)
        epis = 22
        for k in range(epis):
            u = .70 + .30 * k / (epis - 1)
            i = min(n - 1, int(u * n))
            f = u * n - i
            p = [axe[i][c] + (axe[i + 1][c] - axe[i][c]) * f for c in range(3)]
            dx, dz = axe[i + 1][0] - axe[i][0], axe[i + 1][2] - axe[i][2]
            angle = math.atan2(dz, dx) + (-1) ** k * r.uniform(.25, .6)
            l = r.uniform(.06, .10) * (1 - .55 * abs(2 * (k / epis) - .8))
            m.grain(p, (math.cos(angle), math.sin(angle)), l, l * .17,
                    (r.uniform(.8, 1.1),) * 3, 1)
    else:
        # Une petite marguerite, vue un peu par-dessous, à contre-jour.
        hauteur = h * r.uniform(.6, .9)
        axe = tige(x / 100, z, hauteur, r.gauss(0, .1), r.uniform(-.15, .15), r)
        n = len(axe) - 1
        m.ruban(axe, [.009] * (n + 1), (1, 0),
                [nuance(r, i / n) for i in range(n + 1)], 0)
        cx, cy, cz = axe[-1]
        rayon, aplati = r.uniform(.075, .10), r.uniform(.4, .75)
        for k in range(15):
            a = 2 * math.pi * k / 15 + r.uniform(-.07, .07)
            dx, dz = math.cos(a), math.sin(a) * aplati
            m.grain((cx + dx * .02, cy + .01 * math.sin(a), cz + dz * .02),
                    (dx, dz), rayon * r.uniform(.88, 1.05), rayon * .15,
                    (r.uniform(.9, 1),) * 3, 2)
        for k in range(24):
            a, d = r.uniform(0, 6.28), r.uniform(0, .024)
            m.grain((cx + d * math.cos(a), cy - .03, cz + d * math.sin(a) * aplati),
                    (0, 1), .012, .006, (1, 1, 1), 3)


def main(sortie):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s = bpy.context.scene
    matieres = [
        matiere('herbe', (.045, .070, .014), (.33, .34, .050)),
        matiere('epi', (.24, .16, .06), (.78, .50, .20)),
        matiere('petale', (.52, .47, .40), (.80, .66, .48)),
        matiere('coeur', (.48, .25, .03), (.55, .28, .03)),
    ]
    # Des touffes plutôt qu'une haie : la densité varie le long du bord.
    rangs = []
    for rang in range(3):
        r = random.Random(119 + rang)
        m = Maille()
        for tailles, nombre in ((TAILLE_DROITE, 235), (TAILLE_GAUCHE, 62)):
            debut, fin = tailles[0][0], tailles[-1][0]
            touffes = [r.uniform(debut, fin) for _ in range(max(4, nombre // 11))]
            for _ in range(nombre):
                if r.random() < .72:
                    x = r.gauss(r.choice(touffes), 13)
                else:
                    x = r.uniform(debut, fin)
                if not debut <= x <= fin:
                    continue
                taille = interpoler(tailles, x) * (1.12 - .22 * rang)
                planter(m, r, rang, x, taille)
        rangs.append(m.objet(f'rang_{rang}', matieres))

    cam = bpy.data.cameras.new('camera')
    cam.type = 'ORTHO'
    cam.ortho_scale = LARGEUR / 100
    camera = bpy.data.objects.new('camera', cam)
    camera.location = (LARGEUR / 200, -20, (HAUTEUR - (HAUT + BAS) / 2) / 100)
    camera.rotation_euler = (math.pi / 2, 0, 0)
    s.collection.objects.link(camera)
    s.camera = camera

    # Le soleil couchant, derrière les herbes et bas : il les traverse.
    soleil = bpy.data.lights.new('soleil', 'SUN')
    soleil.energy, soleil.color, soleil.angle = 4.6, (1, .70, .38), .05
    o = bpy.data.objects.new('soleil', soleil)
    o.rotation_euler = (math.radians(-68), 0, math.radians(-12))
    s.collection.objects.link(o)
    # La lumière rosée du ciel, douce, de partout.
    monde = bpy.data.worlds.new('ciel')
    monde.use_nodes = True
    fond = monde.node_tree.nodes.get('Background')
    fond.inputs[0].default_value = (.95, .72, .60, 1)
    fond.inputs[1].default_value = .55
    s.world = monde

    s.render.engine = 'CYCLES'
    s.cycles.samples = 160
    s.cycles.use_denoising = False
    prefs = bpy.context.preferences.addons['cycles'].preferences
    for genre in ('OPTIX', 'CUDA'):
        try:
            prefs.compute_device_type = genre
            prefs.get_devices()
            for d in prefs.devices:
                d.use = d.type == genre
            s.cycles.device = 'GPU'
            break
        except TypeError:
            continue
    s.render.film_transparent = True
    s.render.resolution_x, s.render.resolution_y = LARGEUR, BAS - HAUT
    s.render.resolution_percentage = 100
    s.view_settings.view_transform = 'Standard'
    s.render.image_settings.file_format = 'PNG'
    s.render.image_settings.color_mode = 'RGBA'
    for rang, objet in enumerate(rangs):
        for autre in rangs:
            autre.hide_render = autre is not objet
        s.render.filepath = f'{sortie}/herbes_{rang}.png'
        bpy.ops.render.render(write_still=True)
    print('HERBES OK', [len(o.data.polygons) for o in rangs])


if __name__ == '__main__':
    main(sys.argv[sys.argv.index('--') + 1])
