import 'dart:io';

/// Durée du calcul témoin quand le pire livre prend environ 130 ms par série
/// (ordinateur de développement, `docs/qualite/performances.md`).
const int temoinReferenceMicros = 17000;

/// Combien de fois cette machine est plus lente que la référence, 1 au
/// minimum. Toujours 1 dans la CI : la limite y reste celle de GEN-10.
double lenteurMachine(int temoinMicros, {bool? ci}) {
  if (ci ?? Platform.environment['CI'] == 'true') return 1;
  final lenteur = temoinMicros / temoinReferenceMicros;
  return lenteur < 1 ? 1 : lenteur;
}

/// Durée d'un calcul fixe, en microsecondes. Il ressemble au travail du
/// générateur (textes, ensembles) sans en utiliser le code : un générateur
/// devenu lent ne change pas cette durée.
int mesurerTemoin() {
  final chrono = Stopwatch()..start();
  _calculTemoin();
  return (chrono..stop()).elapsedMicroseconds;
}

/// La mesure du milieu : un instant très lent ou très rapide ne compte pas.
int mediane(List<int> mesures) =>
    (mesures.toList()..sort())[mesures.length ~/ 2];

int _calculTemoin() {
  final vus = <String, int>{};
  for (var i = 0; i < 25000; i++) {
    final phrase = 'Verset $i du livre ${i % 50}, Chapitre ${i % 150}';
    for (final mot in phrase.toLowerCase().split(' ')) {
      vus[mot] = (vus[mot] ?? 0) + mot.length;
    }
  }
  final mots = vus.keys.toList()..sort();
  if (mots.length < 25000) throw StateError('témoin faussé');
  return mots.length;
}
