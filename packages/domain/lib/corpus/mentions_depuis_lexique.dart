/// Mentions de noms propres calculées à la lecture, pour un livre qui n'a
/// pas encore de mentions relues (LUM-031). Le lexique est celui du palier A
/// (`proper_names`) : aucune annotation n'est inventée hors de ce lexique.
library;

import '../model/corpus.dart';
import '../model/tier_b.dart';
import '../text/normaliser.dart';

/// Un mot : lettres, éventuellement reliées par des traits d'union.
final RegExp _mot = RegExp(r'\p{L}+(?:-\p{L}+)*', unicode: true);

/// Les noms d'une ou deux lettres (« On », « Aï ») se confondent avec des
/// mots courants. Ils restent dans le lexique du validateur, pas dans QUI.
const int _longueurMin = 3;

class _Nom {
  const _Nom({required this.id, required this.type, required this.affichage});

  final String id;
  final String type;
  final String affichage;
}

/// Retrouve, dans [versets] (dans l'ordre du livre), chaque nom du lexique
/// [noms]. Le plus long nom l'emporte. Les mentions et les entités sont
/// dans un ordre stable.
({List<Mention> mentions, List<Entity> entities}) mentionsDepuisLexique({
  required List<ProperName> noms,
  required List<({String id, String text})> versets,
}) {
  final parForme = <String, _Nom>{};
  var maxMots = 1;
  for (final nom in noms) {
    if (nom.normalizedForm.length < _longueurMin) continue;
    final mots = nom.normalizedForm
        .split(' ')
        .where((m) => m.isNotEmpty)
        .length;
    if (mots > maxMots) maxMots = mots;
    parForme.putIfAbsent(nom.normalizedForm, () {
      final cle = normaliser(nom.canonicalForm);
      return _Nom(
        id: cle == 'jesus'
            ? 'PERS:jesus'
            : 'AUTO:${_typeEntite(nom.type)}:${cle.replaceAll(' ', '-')}',
        type: _typeEntite(nom.type),
        affichage: nom.canonicalForm,
      );
    });
  }

  final mentions = <Mention>[];
  final entites = <String, Entity>{};
  for (final verset in versets) {
    final mots = _mot.allMatches(verset.text).toList();
    var i = 0;
    while (i < mots.length) {
      _Nom? trouve;
      var pris = 1;
      final plafond = maxMots < mots.length - i ? maxMots : mots.length - i;
      for (var k = plafond; k >= 1; k--) {
        final cle = normaliser(
          verset.text.substring(mots[i].start, mots[i + k - 1].end),
        );
        final nom = parForme[cle];
        if (nom == null) continue;
        trouve = nom;
        pris = k;
        break;
      }
      if (trouve != null) {
        final debut = mots[i].start;
        final fin = mots[i + pris - 1].end;
        mentions.add(
          Mention(
            verseId: verset.id,
            start: debut,
            end: fin - 1,
            form: verset.text.substring(debut, fin),
            entityId: trouve.id,
          ),
        );
        entites.putIfAbsent(
          trouve.id,
          () => Entity(
            id: trouve!.id,
            type: trouve.type,
            displayName: trouve.affichage,
          ),
        );
        i += pris;
      } else {
        i++;
      }
    }
  }

  final liste = entites.values.toList()..sort((a, b) => a.id.compareTo(b.id));
  return (mentions: mentions, entities: liste);
}

String _typeEntite(String type) => switch (type) {
  'lieu' => 'LIEU',
  'peuple' => 'GROUPE',
  'personne' => 'PERS',
  _ => 'AUTRE',
};
