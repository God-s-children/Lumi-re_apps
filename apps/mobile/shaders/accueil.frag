// La scène de l'accueil : une Bible ouverte sur une pierre, au soleil
// couchant, au bord d'un pré traversé par un ruisseau. Une photo, et sa
// profondeur (calculée une fois, hors de l'application) qui lui donnent du
// relief : la caméra flotte doucement, et tout vit un peu, sans bruit.
//
// - Parallaxe avec occultation (une marche dans la carte de profondeur),
//   conduite par une dérive lente de la caméra et, sur un ordinateur, par
//   la souris.
// - Le ciel : les nuages dérivent, le soleil respire, ses rayons bougent à
//   peine. Une brume légère sur le lointain.
// - Un seul vent pour toute la scène (voir rafale) : une brise qui vient de
//   la gauche, avec des rafales lentes. Elle passe dans l'arbre, court sur
//   le pré en faisant briller l'herbe, puis plie les herbes derrière la
//   pierre (rendues dans Blender, voir herbes) et emporte le pollen.
// - L'eau scintille, des grains de pollen flottent dans la lumière (avec un
//   flou de profondeur).
// - La nuit : la même scène à l'heure bleue, une lueur après le coucher du
//   soleil, quelques étoiles, des lucioles ; les pages gardent la lumière
//   d'une lampe.
// - Le voyage : la caméra plonge dans la page de droite, qui devient la
//   couleur du papier de l'écran suivant.
//
// Le fichier donnees.png : R la profondeur (0 le ciel, 1 le premier plan),
// G l'eau (vers 0) et le papier des pages (vers 1), B la force du vent.
// Le fichier relief.png : la même profondeur sur 16 bits (R l'octet fort,
// G l'octet faible), pour la marche dans la profondeur : sur 8 bits, ses
// paliers se verraient pendant le plongeon.
// Le fichier herbes.webp : trois rangs d'herbes l'un sous l'autre, sur fond
// transparent (couleurs prémultipliées par Flutter).
#version 460 core
#include <flutter/runtime_effect.glsl>

precision highp float;

uniform vec2 uTaille;     // taille en pixels
uniform float uTemps;     // secondes
uniform float uAllumage;  // de 0 (la couleur du fond) à 1 (la scène)
uniform float uVoyage;    // de 0 (au repos) à 1 (dans la page)
uniform float uNuit;      // 0 le jour, 1 la nuit
uniform vec2 uPointeur;   // la souris, de -1 à 1
uniform vec4 uCadrage;    // ancrage x et y (0 à 1), largeur visible minimale, marge
uniform float uFondu;     // où le bas de l'image se fond dans le fond (2 : jamais)
uniform vec3 uFond;       // la couleur du fond de l'écran (le papier)

uniform sampler2D uImage;
uniform sampler2D uDonnees;
uniform sampler2D uRelief;
uniform sampler2D uHerbes;

out vec4 fragColor;

const float FORMAT_IMAGE = 1.5;            // 1536 x 1024
const vec2 SOLEIL = vec2(0.6854, 0.2604);  // dans l'image
const vec2 PAGE = vec2(0.50, 0.585);       // le milieu de la page de droite
const float PROFONDEUR_PAGE = 0.77;
// Le voyage : la page vient 1 / 0,17 = 6 fois plus près, et le relief
// (voir projeter) y ajoute la parallaxe d'un vrai déplacement.
const float PLONGEON = 0.83;
const float RELIEF = 1.1;
// Au-delà du pré (l < LOINTAIN : l'arbre en haut à gauche, les collines,
// le ciel), le relief ne garde qu'une part PENTE_LOINTAIN de l'écart.
const float LOINTAIN = 0.45;
const float PENTE_LOINTAIN = 0.2;
const int PAS = 32;      // pas de la marche pendant le voyage (11 au repos)
const int AFFINAGE = 6;  // pas de dichotomie : des contours sans marches

float hasard(vec2 p) {
  p = fract(p * vec2(123.34, 456.21));
  p += dot(p, p + 45.32);
  return fract(p.x * p.y);
}

float bruit(vec2 p) {
  vec2 i = floor(p);
  vec2 f = fract(p);
  vec2 u = f * f * (3.0 - 2.0 * f);
  return mix(
    mix(hasard(i), hasard(i + vec2(1.0, 0.0)), u.x),
    mix(hasard(i + vec2(0.0, 1.0)), hasard(i + vec2(1.0, 1.0)), u.x),
    u.y
  );
}

float nuage(vec2 p) {
  float v = 0.0;
  float a = 0.5;
  for (int i = 0; i < 4; i++) {
    v += a * bruit(p);
    p = p * 2.03 + vec2(17.0, 9.0);
    a *= 0.5;
  }
  return v;
}

// Au-delà des bords de l'image (un écran plus haut qu'elle), on la
// prolonge en miroir : du ciel au-dessus, de la pierre en dessous.
vec2 miroir(vec2 uv) {
  return 1.0 - abs(1.0 - abs(uv));
}

// La profondeur sur 16 bits, interpolée entre les pixels de la carte.
// L'octet fort et l'octet faible s'interpolent chacun ; leur somme
// pondérée reste exacte (l'interpolation est linéaire), même là où
// l'octet faible repasse de 255 à 0.
float profondeur(vec2 uv) {
  vec2 octets = texture(uRelief, miroir(uv)).rg;
  return dot(octets, vec2(65280.0, 255.0) / 65535.0);
}

// Le plongeon du voyage, adouci au début et à la fin.
float adoucir(float x) {
  x = clamp(x, 0.0, 1.0);
  return x * x * x * (x * (x * 6.0 - 15.0) + 10.0);
}

// L'écart du plan l à la page pour le relief : tel quel devant la page et
// jusqu'au pré, puis PENTE_LOINTAIN fois moins vite au-delà de LOINTAIN
// (raccordé en douceur sur ± 0,1). Sans cela, le feuillage de l'arbre, en
// haut à gauche, grandissait bien moins que le ciel derrière lui, et ses
// bords s'étiraient en traînées pendant le plongeon. Nul à la page,
// toujours décroissant.
float distanceRelief(float l) {
  float x = LOINTAIN - l;
  float k = clamp(x + 0.1, 0.0, 0.2);
  float rampe = k * k * 2.5 + max(x - 0.1, 0.0);  // max(x, 0) adouci
  return PROFONDEUR_PAGE - l - (1.0 - PENTE_LOINTAIN) * rampe;
}

// Où se trouve, dans l'image, le point du plan de profondeur l vu en s ?
// La caméra se décale de [camera] (les plans proches bougent plus que le
// ciel, la page reste en place). Pendant le voyage, elle s'approche de la
// page : tout grandit autour d'elle ([echelle], la part de l'image encore
// vue), et un peu plus ce qui est devant elle que ce qui est derrière
// ([relief]) : assez pour le relief, pas assez pour qu'un pas de la
// profondeur ou le bord d'un plan se voie.
// Le lointain recule presque d'un bloc, comme un décor (voir distanceRelief).
vec2 projeter(vec2 s, float l, vec2 camera, float echelle, float relief) {
  float ecart = exp(relief * distanceRelief(l));
  return PAGE + ((s - PAGE) * ecart - camera * (l - PROFONDEUR_PAGE)) * echelle;
}

// La force du vent en q (coordonnées de l'image), de 0 à 1 : des rafales
// larges qui traversent la scène de gauche à droite en une dizaine de
// secondes, avec un peu de désordre dedans.
float rafale(vec2 q, float t) {
  float large = bruit(vec2(q.x * 2.2 - t * 0.21, q.y * 1.6 + t * 0.03));
  float fine = bruit(vec2(q.x * 6.5 - t * 0.46, q.y * 5.0 + 11.0));
  return smoothstep(0.15, 0.9, 0.7 * large + 0.3 * fine);
}

// Les herbes derrière la pierre : la bande de la photo qu'elles occupent,
// et la profondeur de leur rang le plus lointain (entre le pré et la pierre).
const float HERBES_HAUT = 300.0 / 1024.0;
const float HERBES_BANDE = 0.5;
const float HERBES_PROFONDEUR = 0.52;

// Le bord arrière de la pierre, où les herbes prennent racine.
float racine(float x) {
  float d = max(x - 0.602, 0.0);
  return x < 0.3 ? 0.532 : 0.5586 + d * (0.247 + 0.401 * d);
}

// Le rang d'herbes [rang] (0 le plus lointain) vu en p. Chaque tige plie
// depuis sa racine, d'autant plus qu'on monte ; les rangs ne plient pas
// ensemble : on lit la profondeur du bouquet dans leur décalage.
vec4 herbes(vec2 p, float rang, float t) {
  float hauteur = (racine(p.x) - p.y) / 0.2;
  if (hauteur < -0.2 || hauteur > 1.7) return vec4(0.0);
  hauteur = max(hauteur, 0.0);
  float g = rafale(vec2(p.x - rang * 0.05, 0.55), t);
  float phase = rang * 2.1;
  float plie = 0.02 + 0.17 * g
      + (0.02 + 0.045 * g) * sin(t * (1.2 - rang * 0.13) + p.x * 10.0 + phase)
      + 0.010 * sin(t * 2.1 + p.x * 31.0 + phase * 1.7);
  float monte = hauteur * sqrt(hauteur);
  vec2 q = p;
  q.x -= plie * monte * 0.2 / FORMAT_IMAGE;
  // Une tige qui plie s'abaisse un peu.
  q.y -= plie * plie * monte * 0.09;
  float v = (q.y - HERBES_HAUT) / HERBES_BANDE;
  if (v < 0.004 || v > 0.996 || q.x < 0.0 || q.x > 1.0) return vec4(0.0);
  vec4 herbe = texture(uHerbes, vec2(q.x, (v + rang) / 3.0));
  // Pliée, l'herbe montre son dos à la lumière.
  herbe.rgb *= 0.92 + 0.3 * g * min(hauteur, 1.0);
  return herbe;
}

// Une couche de grains (pollen le jour, lucioles la nuit) dans un plan de
// profondeur, vue en p (coordonnées de ce plan). Renvoie l'intensité.
float grains(vec2 p, float densite, float graine, float t, float flou, float rayon) {
  vec2 q = vec2(p.x * FORMAT_IMAGE, p.y) * densite;
  // Portés par le vent, vers la droite, en retombant à peine.
  q += vec2(-t * 0.11, -t * 0.035) * (0.6 + graine * 0.1);
  vec2 id = floor(q);
  vec2 f = fract(q);
  float h = hasard(id + graine * 7.31);
  if (h < 0.55) return 0.0;
  vec2 pos = 0.25 + 0.5 * vec2(hasard(id + 1.3 + graine), hasard(id + 7.1 + graine));
  pos += 0.14 * vec2(sin(t * 0.31 + h * 20.0), cos(t * 0.23 + h * 13.0));
  float r = length(f - pos) / rayon;
  float bord = mix(0.25, 1.0, flou);
  float disque = 1.0 - smoothstep(1.0 - bord, 1.0, r);
  float scintille = 0.65 + 0.35 * sin(t * 0.9 + h * 40.0);
  return disque * scintille / (1.0 + flou * 2.5);
}

// Une couche de lucioles : un point qui s'allume et s'éteint lentement,
// avec un halo, et qui erre.
float luciole(vec2 p, float densite, float graine, float t) {
  vec2 q = vec2(p.x * FORMAT_IMAGE, p.y) * densite;
  vec2 id = floor(q);
  vec2 f = fract(q);
  float h = hasard(id + graine * 3.17);
  if (h < 0.6) return 0.0;
  vec2 pos = 0.3 + 0.4 * vec2(hasard(id + 2.9 + graine), hasard(id + 5.3 + graine));
  pos += 0.18 * vec2(sin(t * 0.21 + h * 17.0), sin(t * 0.17 + h * 29.0));
  vec2 d = f - pos;
  float r2 = dot(d, d);
  float eclat = exp(-r2 * 5000.0) + 0.3 * exp(-r2 * 300.0);
  float allume = 0.5 + 0.5 * sin(t * (0.5 + h * 0.6) + h * 30.0);
  return eclat * allume * allume * allume;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 ecran = frag / uTaille;
  float t = uTemps;
  float nuit = clamp(uNuit, 0.0, 1.0);
  float voyage = adoucir(uVoyage);

  // Le cadrage : l'image couvre l'écran, centrée sur l'ancrage ; sur un
  // écran étroit, elle garde au moins une certaine largeur visible et se
  // prolonge en hauteur. La marge laisse de la place à la parallaxe.
  float formatEcran = uTaille.x / uTaille.y;
  vec2 fenetre = formatEcran > FORMAT_IMAGE
      ? vec2(1.0, FORMAT_IMAGE / formatEcran)
      : vec2(formatEcran / FORMAT_IMAGE, 1.0);
  fenetre *= max(1.0, uCadrage.z / fenetre.x);
  fenetre *= 1.0 - uCadrage.w;
  // L'allumage : un léger recul de la caméra en même temps que la lumière.
  fenetre *= 1.0 - 0.035 * (1.0 - adoucir(uAllumage));
  vec2 origine = (1.0 - fenetre) * uCadrage.xy;
  vec2 s = origine + ecran * fenetre;
  // Pendant le voyage, la page vient au centre de l'écran.
  s += (PAGE - (origine + 0.5 * fenetre)) * voyage;

  // La caméra : une dérive lente (une figure de Lissajous), la souris, et
  // pendant le voyage, une descente vers la page.
  vec2 camera = vec2(
    sin(t * 0.11) + 0.5 * sin(t * 0.047 + 2.0),
    0.6 * sin(t * 0.083 + 1.3)
  ) * 0.0045;
  camera += uPointeur * vec2(0.007, 0.004);
  camera += vec2(0.0, -0.05) * voyage;
  float echelle = 1.0 - PLONGEON * voyage;
  float relief = RELIEF * voyage;

  // La marche dans la profondeur, du plus proche au plus lointain : le
  // premier plan touché est celui qu'on voit.
  // Puis quelques pas de dichotomie entre le dernier plan manqué et le
  // premier touché, pour que les contours restent nets.
  float pasMax = voyage > 0.0 ? float(PAS) : 11.0;
  float touche = 0.0;
  float manque = 1.0;
  for (int i = 0; i < PAS; i++) {
    if (float(i) >= pasMax) break;
    float l = 1.0 - float(i) / (pasMax - 1.0);
    touche = l;
    if (profondeur(projeter(s, l, camera, echelle, relief)) >= l) break;
    manque = l;
  }
  for (int i = 0; i < AFFINAGE; i++) {
    float milieu = 0.5 * (touche + manque);
    if (profondeur(projeter(s, milieu, camera, echelle, relief)) >= milieu) {
      touche = milieu;
    } else {
      manque = milieu;
    }
  }
  float lVu = touche;
  vec2 uv = projeter(s, lVu, camera, echelle, relief);

  vec3 donnees = texture(uDonnees, miroir(uv)).rgb;
  float h = donnees.r;
  float eau = clamp(1.0 - 2.0 * donnees.g, 0.0, 1.0);
  float papier = clamp(2.0 * donnees.g - 1.0, 0.0, 1.0);
  float vent = donnees.b;
  float ciel = 1.0 - smoothstep(0.012, 0.035, h);
  // Hors de l'image (prolongée en miroir), plus d'eau ni de vent.
  float dedans = step(0.0, uv.y) * step(uv.y, 1.0);
  eau *= dedans;
  vent *= dedans;

  // Ce qui bouge dans l'image elle-même.
  vec2 uc = uv;
  float lustre = 0.0;
  if (vent > 0.004) {
    float g = rafale(uv, t);
    // Les branches cèdent à la rafale et reviennent, chacune à son rythme.
    vec2 branche = vec2(
      0.0042 * g + 0.0016 * sin(t * 1.15 + uv.x * 13.0 + uv.y * 8.0),
      0.0012 * g + 0.0013 * sin(t * 0.93 + uv.x * 17.0 - uv.y * 6.0)
    );
    // Les feuilles et les brins frémissent, sans ordre.
    vec2 grain = uv * vec2(105.0, 70.0) + vec2(-t * 1.5, t * 0.5);
    vec2 fremit = vec2(bruit(grain), bruit(grain + 37.0)) - 0.5;
    uc -= vent * (branche + fremit * vec2(0.0026, 0.0022) * (0.35 + g));
    // Dans le pré, la rafale se voit surtout à la lumière : l'herbe se
    // couche et brille, en vagues qui se resserrent vers l'horizon.
    float pre = smoothstep(0.355, 0.42, uv.y);
    if (pre > 0.0) {
      float loin = 0.16 / (uv.y - 0.27);
      vec2 sol = vec2((uv.x - 0.5) * loin * 5.0, loin * 6.0);
      float vague = 0.65 * bruit(sol * vec2(1.0, 1.4) + vec2(-t * 0.42, t * 0.05))
          + 0.35 * bruit(sol * vec2(3.1, 3.7) + vec2(-t * 1.05, 5.0));
      lustre = pre * min(vent * 2.2, 1.0) * (smoothstep(0.32, 0.78, vague) - 0.4);
    }
  }
  // L'eau ondule et descend le courant.
  uc += eau * vec2(
    sin(uv.y * 260.0 - t * 2.2) * 0.0007,
    sin(uv.x * 180.0 + t * 1.6) * 0.0005
  );
  // Les nuages se gonflent et dérivent, très lentement ; des voiles
  // passent devant. Le bruit ne se calcule que dans le ciel.
  float voiles = 0.0;
  if (ciel > 0.002) {
    vec2 derive = vec2(
      nuage(uv * vec2(3.0, 6.0) + vec2(t * 0.012, 0.0)),
      nuage(uv * vec2(3.0, 6.0) + vec2(5.2, t * 0.008))
    ) - 0.5;
    uc += ciel * derive * vec2(0.006, 0.003);
    voiles = nuage(uv * vec2(2.2, 7.0) + vec2(-t * 0.018, t * 0.002));
    voiles = smoothstep(0.45, 0.85, voiles) * ciel * smoothstep(0.32, 0.05, uv.y);
  }

  vec3 couleur = texture(uImage, miroir(uc)).rgb;
  couleur = mix(couleur, mix(couleur, vec3(1.0, 0.86, 0.74), 0.5), voiles * 0.22);
  couleur *= 1.0 + lustre * vec3(0.42, 0.38, 0.2);

  // Les herbes, entre le pré et la pierre (qui les cache, comme le livre).
  float derriere = 1.0 - smoothstep(0.545, 0.59, lVu);
  if (derriere > 0.0) {
    for (int k = 0; k < 3; k++) {
      float rang = float(k);
      vec2 p = projeter(s, HERBES_PROFONDEUR + 0.02 * rang, camera, echelle, relief);
      vec4 herbe = herbes(p, rang, t) * derriere;
      couleur = couleur * (1.0 - herbe.a) + herbe.rgb;
      eau *= 1.0 - herbe.a;
      ciel *= 1.0 - herbe.a;
      h = mix(h, HERBES_PROFONDEUR, herbe.a);
    }
  }

  // Le soleil : son halo respire, ses rayons tournent à peine.
  vec2 versSoleil = (uv - SOLEIL) * vec2(FORMAT_IMAGE, 1.0);
  float distanceSoleil = length(versSoleil);
  float souffle = 1.0 + 0.07 * sin(t * 0.5) + 0.03 * sin(t * 1.3 + 1.0);
  float halo = exp(-distanceSoleil * distanceSoleil * 60.0) * 0.45
      + exp(-distanceSoleil * 4.0) * 0.16;
  float angle = atan(versSoleil.y, versSoleil.x);
  vec2 pRayons = vec2(angle * 6.0 + t * 0.03, t * 0.05);
  float rayons = 0.65 * bruit(pRayons) + 0.35 * bruit(pRayons * 2.03 + 17.0);
  rayons = smoothstep(0.42, 0.78, rayons) * exp(-distanceSoleil * 2.6);
  rayons *= 1.0 - 0.6 * smoothstep(0.55, 0.85, h);
  float lumiereSoleil = halo * souffle + rayons * 0.14;

  // La brume du lointain, avec une nappe qui flotte dans la vallée.
  float lointain = (1.0 - h) * (1.0 - h);
  float nappe = smoothstep(0.03, 0.12, h) * smoothstep(0.42, 0.18, h);
  if (nappe > 0.0) {
    nappe *= nuage(uv * vec2(4.0, 14.0) + vec2(t * 0.01, 0.0));
  }

  // Le scintillement de l'eau, là où le soleil s'y reflète.
  vec2 cellule = uv * vec2(170.0, 400.0) + vec2(-t * 1.2, 0.0);
  float eclat = hasard(floor(cellule));
  float clin = pow(max(0.0, sin(t * (1.5 + eclat * 2.5) + eclat * 50.0)), 12.0);
  vec2 dansCellule = fract(cellule) - 0.5;
  float point = 1.0 - smoothstep(0.05, 0.3, length(dansCellule * vec2(1.0, 0.6)));
  float reflet = smoothstep(0.45, 0.85, dot(couleur, vec3(0.299, 0.587, 0.114)));
  float scintillement = eau * point * clin * step(0.6, eclat) * reflet;

  // Le jour : l'heure dorée, adoucie.
  vec3 jour = couleur;
  jour = mix(jour, vec3(1.0, 0.86, 0.68), lointain * 0.10 + nappe * 0.08);
  jour = 1.0 - (1.0 - jour) * (1.0 - vec3(1.0, 0.88, 0.66) * lumiereSoleil);
  jour += vec3(1.0, 0.95, 0.82) * scintillement * 0.55;

  // La nuit : l'heure bleue. Les couleurs s'éteignent et refroidissent,
  // sans aller jusqu'au noir ; le soleil n'est plus qu'une lueur.
  vec3 nocturne = vec3(0.0);
  if (nuit > 0.001) {
    float luma = dot(couleur, vec3(0.2126, 0.7152, 0.0722));
    // Près du feuillage de l'arbre, la profondeur adoucie arrondirait la
    // silhouette : là, le ciel est ce qui reste clair entre les feuilles,
    // et la silhouette suit leurs vrais contours.
    float arbre = (1.0 - smoothstep(0.42, 0.47, uv.x)) * (1.0 - smoothstep(0.3, 0.36, uv.y));
    float cielLoin = 1.0 - smoothstep(0.003, 0.02, h);
    float cielClair = (1.0 - smoothstep(0.05, 0.25, h)) * smoothstep(0.6, 0.78, luma);
    float cielEntreFeuilles = mix(ciel, max(cielLoin, cielClair), arbre);
    // Le disque du soleil disparaît derrière la colline.
    if (distanceSoleil < 0.08) {
      vec3 autour = vec3(0.0);
      for (int k = 0; k < 6; k++) {
        float a = float(k) * 1.0472;
        autour += texture(uImage, SOLEIL + vec2(cos(a) / FORMAT_IMAGE, sin(a) * 0.5) * 0.075).rgb;
      }
      autour /= 6.0;
      float disque = 1.0 - smoothstep(0.02, 0.08, distanceSoleil);
      luma = mix(luma, dot(autour, vec3(0.2126, 0.7152, 0.0722)) * 0.8, disque);
    }
    luma = luma / (1.0 + 0.8 * luma);
    // Le pré et la pierre : des bleus gris, un peu de leur couleur.
    vec3 sol = mix(vec3(0.1, 0.11, 0.155), vec3(0.42, 0.43, 0.5), clamp(luma * 1.5, 0.0, 1.0));
    sol = mix(sol, sol * couleur / max(luma, 0.05) * 0.55, 0.18);
    // Le ciel : bleu profond en haut, encore rose et pêche sur la crête.
    float hauteur = smoothstep(0.02, 0.27, uv.y);
    vec3 teinteCiel = mix(vec3(0.2, 0.23, 0.36), vec3(0.62, 0.48, 0.47), hauteur);
    vec3 cielNuit = teinteCiel * (0.55 + 0.9 * luma);
    // Les collines lointaines et le haut de l'arbre deviennent des
    // silhouettes, plus sombres que le ciel.
    sol *= mix(0.72, 1.0, smoothstep(0.06, 0.4, h)) * mix(0.8, 1.0, smoothstep(0.08, 0.3, uv.y));
    nocturne = mix(sol, cielNuit, cielEntreFeuilles);
    // La lueur au-dessus de la crête, où le soleil s'est couché.
    vec2 versLueur = (uv - SOLEIL - vec2(0.0, 0.01)) * vec2(FORMAT_IMAGE * 0.5, 2.6);
    float lueur = exp(-dot(versLueur, versLueur) * 5.0);
    nocturne += vec3(0.36, 0.22, 0.14) * lueur * (0.4 + 0.6 * ciel);
    // Les étoiles, rares et à peine visibles, dans le haut du ciel.
    vec2 ce = uv * vec2(180.0, 120.0);
    float etoile = hasard(floor(ce) + 3.7);
    float eclatEtoile = 1.0 - smoothstep(0.03, 0.12, length(fract(ce) - 0.5));
    eclatEtoile *= step(0.93, etoile) * (0.55 + 0.45 * sin(t * (0.6 + etoile * 2.0) + etoile * 80.0));
    nocturne += vec3(0.86, 0.88, 0.95) * eclatEtoile * ciel * smoothstep(0.22, 0.04, uv.y) * 0.5;
    // Les pages gardent la lumière chaude d'une lampe.
    vec3 lampe = mix(vec3(dot(couleur, vec3(0.33))), couleur, 0.5) * vec3(0.8, 0.7, 0.56);
    nocturne = mix(nocturne, lampe, papier * 0.65);
    // Et leur lumière se pose sur la pierre autour du livre.
    vec2 versLivre = (uv - vec2(0.42, 0.66)) * vec2(FORMAT_IMAGE * 0.75, 1.6);
    float flaque = exp(-dot(versLivre, versLivre) * 5.0) * (1.0 - papier);
    nocturne += vec3(0.3, 0.2, 0.11) * flaque * smoothstep(0.5, 0.75, h) * 0.6;
    // Une brume bleue dans la vallée.
    nocturne = mix(nocturne, vec3(0.3, 0.33, 0.42), nappe * 0.12 + lointain * 0.06);
    nocturne += vec3(0.62, 0.66, 0.78) * scintillement * 0.2;
  }
  couleur = mix(jour, nocturne, nuit);

  // Les grains : du pollen dans la lumière le jour, des lucioles la nuit.
  // Chaque couche a sa profondeur : elle suit la parallaxe, se cache
  // derrière ce qui est plus proche, et se floute hors de la mise au point
  // (la page).
  float pollen = 0.0;
  float lucioles = 0.0;
  for (int c = 0; c < 3; c++) {
    float fc = float(c);
    float l = 0.4 + fc * 0.26;              // 0,4 0,66 0,92
    float densite = 22.0 - fc * 7.0;
    float flou = abs(l - PROFONDEUR_PAGE) * 3.0;
    vec2 p = projeter(s, l, camera, echelle, relief);
    float devant = 1.0 - smoothstep(l - 0.02, l + 0.04, lVu);
    float g = grains(p, densite, fc + 1.0, t, flou, 0.06 + fc * 0.03);
    pollen += g * devant * (1.0 - 0.6 * step(1.5, fc));
    if (nuit > 0.001) {
      // Les lucioles restent au-dessus du pré, sous la crête.
      float pre = smoothstep(0.3, 0.4, p.y) * smoothstep(0.85, 0.62, p.y);
      lucioles += luciole(p, 10.0 + fc * 3.0, fc + 9.0, t) * devant * pre;
    }
  }
  float eclairage = 0.35 + 0.65 * exp(-distanceSoleil * 2.2);
  couleur += vec3(1.0, 0.92, 0.78) * pollen * 0.3 * eclairage * (1.0 - nuit);
  couleur += vec3(0.95, 0.84, 0.5) * lucioles * 0.55 * nuit;

  // Hors de l'image, le prolongement en miroir s'efface dans un ton calme.
  float horsHaut = smoothstep(0.0, 0.3, -uv.y);
  float horsBas = smoothstep(0.0, 0.3, uv.y - 1.0);
  vec3 tonCiel = mix(vec3(0.97, 0.78, 0.62), vec3(0.22, 0.24, 0.33), nuit);
  vec3 tonPierre = mix(vec3(0.83, 0.69, 0.56), vec3(0.25, 0.24, 0.27), nuit);
  couleur = mix(couleur, tonCiel, horsHaut * 0.85);
  couleur = mix(couleur, tonPierre, horsBas * 0.7);
  // Sur un téléphone, le bas de l'image se fond dans le papier de l'écran,
  // où se posent les boutons.
  couleur = mix(couleur, uFond, smoothstep(uFondu, uFondu + 0.16, uv.y));

  // Le voyage : la page s'illumine, puis tout devient le papier du fond.
  float clarte = smoothstep(0.4, 0.9, voyage);
  vec2 versPage = (ecran - 0.5) * vec2(formatEcran, 1.0);
  float eclatPage = exp(-dot(versPage, versPage) * mix(6.0, 0.5, clarte));
  couleur = mix(couleur, mix(uFond, vec3(1.0, 0.97, 0.9), 0.5 * (1.0 - nuit)), clarte * eclatPage * 0.6);
  couleur = mix(couleur, uFond, smoothstep(0.7, 0.98, voyage));

  // L'allumage, depuis la couleur du fond.
  couleur = mix(uFond, couleur, adoucir(uAllumage));

  // Un tramage imperceptible contre les bandes dans les dégradés.
  couleur += (hasard(frag + fract(t * 7.0)) - 0.5) / 255.0;

  fragColor = vec4(clamp(couleur, 0.0, 1.0), 1.0);
}
