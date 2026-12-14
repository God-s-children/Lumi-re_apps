// La scène de l'accueil (LUM-106) : une lumière douce qui descend dans la
// brume, avec des poussières qui flottent dans ses rayons. Le jour, une
// brume de pierre claire ; la nuit, une veillée à la lampe.
//
// Les couleurs viennent de la Palette du thème ; le bas de la scène se
// fond exactement dans le fond de l'écran.
#version 460 core
#include <flutter/runtime_effect.glsl>

precision mediump float;

uniform vec2 uTaille;    // taille en pixels
uniform float uTemps;    // secondes
uniform vec2 uSource;    // la source de lumière, de 0 à 1 dans la scène
uniform vec3 uFond;      // le fond de l'écran (bas de la scène)
uniform vec3 uBrume;     // la brume (haut de la scène)
uniform vec3 uLueur;     // la lumière au plus clair
uniform float uForce;    // de 0 (éteinte) à 1
uniform vec2 uPointeur;  // la souris, de -1 à 1 : un léger relief

out vec4 fragColor;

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

// Une couche de poussières : peu nombreuses, qui montent lentement en
// oscillant, et scintillent à peine.
float poussieres(vec2 p, float echelle, float vitesse, float t) {
  vec2 q = p * echelle + vec2(0.0, t * vitesse);
  vec2 id = floor(q);
  vec2 f = fract(q) - 0.5;
  float h = hasard(id);
  vec2 pos = (vec2(hasard(id + 3.1), hasard(id + 7.7)) - 0.5) * 0.7;
  pos.x += 0.12 * sin(t * 0.45 + h * 6.2831);
  float r = length(f - pos);
  float grain = smoothstep(0.07, 0.0, r) * step(0.72, h);
  float scintille = 0.55 + 0.45 * sin(t * 1.1 + h * 40.0);
  return grain * scintille;
}

void main() {
  vec2 frag = FlutterFragCoord().xy;
  vec2 uv = frag / uTaille;
  float format = uTaille.x / uTaille.y;
  float t = uTemps;

  // Coordonnées où un pixel est carré ; la source suit un peu la souris.
  vec2 p = vec2(uv.x * format, uv.y);
  vec2 source = vec2(
    (uSource.x + uPointeur.x * 0.035) * format,
    uSource.y + uPointeur.y * 0.025
  );
  vec2 d = p - source;
  float ecart = length(d);

  // La brume en haut, le fond en bas.
  vec3 couleur = mix(uBrume, uFond, smoothstep(0.05, 1.0, uv.y));

  // Deux couches de brouillard qui dérivent lentement, en sens contraires.
  float b1 = nuage(vec2(p.x * 1.5 + t * 0.022, p.y * 2.3 - t * 0.008));
  float b2 = nuage(vec2(p.x * 3.2 - t * 0.035, p.y * 3.6 + t * 0.012) + 5.0);
  float brouillard = b1 * 0.65 + b2 * 0.35;
  couleur = mix(couleur, uBrume, (brouillard - 0.4) * 0.6);

  // Les rayons : ils partent de la source et descendent en s'élargissant.
  float angle = atan(d.x, d.y);
  float rayons = nuage(vec2(angle * 5.0 + 3.0, t * 0.05));
  rayons = smoothstep(0.3, 0.85, rayons);
  float cone = smoothstep(1.25, 0.0, abs(angle));
  float portee = exp(-ecart * 1.5);
  float lumiereRayons = rayons * cone * portee * (0.5 + 0.5 * brouillard);

  // Le halo, qui respire très lentement.
  float souffle = 0.93 + 0.07 * sin(t * 0.6);
  float halo = exp(-ecart * ecart * 10.0) * 0.85 + exp(-ecart * 3.0) * 0.3;

  float lumiere = (halo * souffle + lumiereRayons * 0.75) * uForce;
  couleur = mix(couleur, uLueur, clamp(lumiere, 0.0, 1.0));

  // Les poussières ne se voient que dans la lumière.
  float grains = poussieres(p, 18.0, -0.10, t) + poussieres(p + 3.7, 31.0, -0.06, t) * 0.7;
  float eclairage = clamp(portee * 1.6 * (0.4 + cone), 0.0, 1.0);
  couleur = mix(couleur, uLueur, clamp(grains * eclairage * 0.8 * uForce, 0.0, 1.0));

  // Le bas de la scène rejoint le fond de l'écran, sans couture.
  couleur = mix(couleur, uFond, smoothstep(0.72, 1.0, uv.y));

  // Un tramage imperceptible contre les bandes dans les dégradés.
  couleur += (hasard(frag + fract(t)) - 0.5) / 255.0;

  fragColor = vec4(couleur, 1.0);
}
