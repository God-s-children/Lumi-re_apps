/// Règles pures d'une partie entre joueurs (LUM-150).
///
/// Aucune de ces fonctions n'écrit dans le journal du livre : le score de
/// la partie ne change pas la progression.
library;

import '../model/answer.dart';
import '../model/question.dart';
import '../model/series.dart';
import '../ports/answer_validator.dart';
import '../ports/series_generator.dart';

/// Nombre de questions d'une partie.
const int questionsParPartie = 10;

/// Longueur la plus grande d'un message écrit dans une salle (LUM-153).
const int longueurMaxMessage = 200;

/// Le texte d'un message, sur une seule ligne. Vide s'il ne contient rien de
/// visible. Les marques qui retournent le sens de lecture sont retirées :
/// elles serviraient à écrire à la place d'un autre nom.
String nettoyerMessage(String brut) {
  final texte = brut
      .replaceAll(RegExp(r'[\u202A-\u202E\u2066-\u2069]'), '')
      .replaceAll(RegExp(r'[\p{Cc}\p{Zl}\p{Zp}]+', unicode: true), ' ')
      .trim();
  final visible = RegExp(r'[^\p{Cc}\p{Cf}\p{Z}]', unicode: true);
  return visible.hasMatch(texte) ? texte : '';
}

/// Un joueur déconnecté devient absent après ce délai.
const Duration delaiAbsence = Duration(seconds: 60);

/// Une salle qui n'a pas commencé expire après ce délai.
const Duration dureeCode = Duration(minutes: 30);

/// Alphabet du code : sans 0, O, 1 ni I.
const String alphabetCode = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

/// Vrai pour 2, 3 ou 4 places. 1 et 5 sont refusées.
bool placesAcceptees(int places) => places >= 2 && places <= 4;

/// Temps imparti selon le patron.
Duration tempsImparti(PatternId patron) => switch (patron) {
  PatternId.fillBlankChoice ||
  PatternId.chapter ||
  PatternId.episode ||
  PatternId.who ||
  PatternId.trueFalse ||
  PatternId.intruder ||
  PatternId.bankMcq ||
  PatternId.bankTrueFalse ||
  PatternId.bankFillFact => const Duration(seconds: 20),
  PatternId.order ||
  PatternId.verseEnding ||
  PatternId.bankOrder ||
  PatternId.bankMatch => const Duration(seconds: 30),
  // Un verset et jusqu'à cinq autres à lire.
  PatternId.nextVerse => const Duration(seconds: 45),
  PatternId.fillBlankTyped => const Duration(seconds: 45),
  // Les patrons de récitation prévus par LUM-150 (citeReference 30 s,
  // writeVerse 90 s) s'ajouteront ici avec eux : le switch est exhaustif.
};

/// 1 si la première réponse est juste, 0 sinon. `null` (temps écoulé ou
/// absence) vaut 0.
int pointsDe(ValidationResult? resultat) =>
    resultat?.status == AnswerStatus.correct ? 1 : 0;

/// Corrige [reponse] avec le validateur du jeu seul. Une réponse absente
/// vaut 0, sans appeler le validateur.
int pointsReponse({
  required AnswerValidator validateur,
  required Question question,
  required UserAnswer? reponse,
}) {
  if (reponse == null) return 0;
  return pointsDe(validateur.validate(question, reponse));
}

/// Une ligne du classement.
class LigneClassement {
  const LigneClassement({
    required this.compteId,
    required this.nom,
    required this.score,
    required this.rang,
  });

  final String compteId;
  final String nom;
  final int score;
  final int rang;
}

/// Le bilan : scores, rangs, gagnants.
class BilanPartie {
  const BilanPartie({
    required this.lignes,
    required this.gagnantIds,
    required this.libelle,
  });

  final List<LigneClassement> lignes;
  final List<String> gagnantIds;

  /// « Gagnant » ou « Égalité ».
  final String libelle;

  String get phrase {
    final noms = [
      for (final ligne in lignes)
        if (gagnantIds.contains(ligne.compteId)) ligne.nom,
    ];
    return '$libelle : ${noms.join(', ')}';
  }
}

/// Tri par score décroissant, puis par nom. Les joueurs du score le plus
/// haut sont tous gagnants.
BilanPartie classement(
  List<({String compteId, String nom, int score})> scores,
) {
  final tries = [...scores]
    ..sort((a, b) {
      final parScore = b.score.compareTo(a.score);
      if (parScore != 0) return parScore;
      return a.nom.toLowerCase().compareTo(b.nom.toLowerCase());
    });
  if (tries.isEmpty) {
    return const BilanPartie(lignes: [], gagnantIds: [], libelle: 'Égalité');
  }
  final meilleur = tries.first.score;
  final gagnants = [
    for (final ligne in tries)
      if (ligne.score == meilleur) ligne.compteId,
  ];
  final lignes = [
    for (final ligne in tries)
      LigneClassement(
        compteId: ligne.compteId,
        nom: ligne.nom,
        score: ligne.score,
        rang: 1 + tries.where((autre) => autre.score > ligne.score).length,
      ),
  ];
  return BilanPartie(
    lignes: lignes,
    gagnantIds: gagnants,
    libelle: gagnants.length == 1 ? 'Gagnant' : 'Égalité',
  );
}

/// Vrai si [vuLe] date d'au moins [delaiAbsence].
bool estAbsent(DateTime vuLe, DateTime maintenant) =>
    maintenant.difference(vuLe) >= delaiAbsence;

/// Dix questions de découverte. La graine de la salle est le profil de la
/// série : la même graine redonne la même série, quel que soit l'appareil.
/// `null` si le livre n'a pas assez de versets pour ce niveau.
Future<List<Question>?> serieDePartie({
  required SeriesGenerator generateur,
  required String livre,
  required int niveau,
  required int graine,
}) async {
  final serie = await generateur.buildSeries(
    SeriesRequest(
      seriesId: 'partie-$graine',
      profileId: 'partie-$graine',
      bookId: livre,
      level: niveau,
      kind: SeriesKind.discovery,
      index: 0,
    ),
  );
  if (serie == null || serie.questions.length < questionsParPartie) {
    return null;
  }
  return serie.questions.take(questionsParPartie).toList();
}

/// Code de 6 caractères. [tirage] parcourt l'alphabet ; [pris] évite un
/// doublon parmi les salles encore ouvertes.
String codeDepuisTirage(int tirage, Set<String> pris) {
  final base = alphabetCode.length;
  for (var essai = 0; essai < 1000; essai++) {
    var n = (tirage.abs() + essai) % 0x7fffffff;
    final lettres = StringBuffer();
    for (var i = 0; i < 6; i++) {
      lettres.write(alphabetCode[n % base]);
      n ~/= base;
    }
    final code = lettres.toString();
    if (!pris.contains(code)) return code;
  }
  throw StateError('Aucun code disponible.');
}

/// Met le code en majuscules et retire les espaces.
String normaliserCode(String code) =>
    code.trim().toUpperCase().replaceAll(' ', '');
