import 'package:domain/domain.dart';

/// Reconstruit une question affichable à partir de [questionPublique].
///
/// La clé réelle n'est pas dans le message. Les champs de clé posés ici
/// servent seulement à dessiner les choix, les trous ou l'ordre. Ils ne
/// sont jamais montrés comme correction : le bandeau vient du serveur.
Question questionDepuisPublique(
  Map<String, Object?> publique, {
  required int index,
}) {
  final mode = '${publique['mode']}';
  final passage = [
    for (final segment in (publique['passage'] as List? ?? const []))
      if (segment is Map)
        PassageSegment.fromJson(Map<String, dynamic>.from(segment)),
  ];
  final cle = switch (mode) {
    'choice' => AnswerKey.choice(
      choices: [
        for (final label in (publique['choix'] as List? ?? const []))
          Choice(parts: ['$label']),
      ],
      correctIndex: 0,
    ),
    'typing' => AnswerKey.typing(
      blanks: [
        for (var i = 0; i < ((publique['trous'] as num?)?.toInt() ?? 1); i++)
          const Blank(acceptedForms: ['']),
      ],
      severity: Severity.normal,
    ),
    'ordering' => AnswerKey.ordering(
      items: [
        for (final item in (publique['elements'] as List? ?? const [])) '$item',
      ],
      correctOrder: [
        for (var i = 0; i < ((publique['elements'] as List?)?.length ?? 0); i++)
          i,
      ],
    ),
    // Les paires sont montrées ; l'association juste reste sur le serveur.
    'matching' => AnswerKey.matching(
      left: [
        for (final item in (publique['gauche'] as List? ?? const [])) '$item',
      ],
      right: [
        for (final item in (publique['droite'] as List? ?? const [])) '$item',
      ],
      correctRightIndices: [
        for (var i = 0; i < ((publique['droite'] as List?)?.length ?? 0); i++)
          i,
      ],
    ),
    _ => const AnswerKey.trueFalse(isTrue: false),
  };
  return Question(
    fingerprint: 'partie-$index',
    // Un patron d'une version plus récente (D26) : l'écran ne se sert que du
    // mode de réponse, la question se joue quand même.
    patternId:
        PatternId.values.asNameMap()['${publique['patternId']}'] ??
        PatternId.chapter,
    gridRow: (publique['gridRow'] as num?)?.toInt() ?? 1,
    prompt: '${publique['prompt'] ?? ''}',
    passage: passage,
    passageVerseId: publique['passageVerseId'] as String?,
    contextVerseIds: [
      for (final id in (publique['contextVerseIds'] as List? ?? const []))
        '$id',
    ],
    supportVerseIds: const [],
    answerKey: cle,
    seed: 0,
    generatorVersion: '${publique['generatorVersion'] ?? ''}',
    corpusVersion: '${publique['corpusVersion'] ?? ''}',
  );
}

/// Versets de la correction officielle, pour le bandeau.
Map<String, Verse> versetsDeCorrection(List<Object?> versets) {
  final sortie = <String, Verse>{};
  for (final brut in versets) {
    if (brut is! Map) continue;
    final id = '${brut['id'] ?? ''}';
    final morceaux = id.split('.');
    if (morceaux.length < 3) continue;
    sortie[id] = Verse(
      id: id,
      bookId: morceaux.first,
      chapter: int.tryParse(morceaux[1]) ?? 0,
      number: int.tryParse(morceaux[2]) ?? 0,
      text: '${brut['texte'] ?? ''}',
      normalizedText: '${brut['texte'] ?? ''}',
    );
  }
  return sortie;
}
