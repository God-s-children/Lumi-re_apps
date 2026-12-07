/// Rendu d'un message d'encouragement : variables et typographie (LUM-081,
/// ENC-03, guide éditorial).
library;

import '../model/encouragement.dart';

/// La liste fermée des variables autorisées (ENC-03).
const Set<String> encouragementVariables = {
  'livre.formeNominale',
  'livre.formeGenitive',
  'livre.nomCourt',
  'score',
  'total',
  'niveau',
  'serie',
  'pourcentage',
  'categorie',
  'revisionsDues',
};

final RegExp _variable = RegExp(r'\{([^{}]*)\}');

/// Les variables écrites dans [text], dans l'ordre, sans doublon.
List<String> variablesIn(String text) =>
    {for (final m in _variable.allMatches(text)) m.group(1)!}.toList();

/// Les problèmes d'écriture d'un texte : variable inconnue, accolade seule.
/// Liste vide si le texte est correct.
List<String> templateProblems(String text) => [
  for (final v in variablesIn(text))
    if (!encouragementVariables.contains(v)) 'variable inconnue : {$v}',
  if (text.replaceAll(_variable, '').contains(RegExp('[{}]')))
    'accolade sans variable',
];

/// Remplace les variables de [text] par les valeurs de [context], puis
/// applique la typographie française du guide éditorial :
/// - apostrophe droite → apostrophe typographique (’), comme dans la Segond ;
/// - espace insécable avant « : ; ! ? % » et « », après « « ».
///
/// Lève une [ArgumentError] pour une variable inconnue, et une [StateError]
/// si une variable n'a pas de valeur : un message ne s'affiche jamais avec
/// une accolade.
String renderEncouragement(String text, EncouragementContext context) {
  final problems = templateProblems(text);
  if (problems.isNotEmpty) throw ArgumentError(problems.join(' ; '));
  final values = <String, Object?>{
    'livre.formeNominale': context.book?.nominalForm,
    'livre.formeGenitive': context.book?.genitiveForm,
    'livre.nomCourt': context.book?.shortName,
    'score': context.score,
    'total': context.total,
    'niveau': context.level,
    // Le rang de série commence à 0 ; on affiche « série 1 », « série 2 »…
    'serie': context.seriesIndex == null ? null : context.seriesIndex! + 1,
    'pourcentage': context.percentage,
    'categorie': context.categoryName,
    'revisionsDues': context.revisionsDue,
  };
  final filled = text.replaceAllMapped(_variable, (m) {
    final value = values[m.group(1)];
    if (value == null) {
      throw StateError('aucune valeur pour {${m.group(1)}}');
    }
    return '$value';
  });
  return frenchTypography(filled);
}

/// Espace insécable (U+00A0).
const String nbsp = ' ';

/// Apostrophe typographique et espaces insécables du français.
String frenchTypography(String text) => text
    .replaceAll("'", '’')
    .replaceAllMapped(RegExp(r' ([:;!?%»])'), (m) => '$nbsp${m[1]}')
    .replaceAll('« ', '«$nbsp');
