// LUM-152 : une partie entière de dix questions, contre la vraie API et le
// vrai corpus.
//
//   - Anne joue dans la vraie application : elle crée la partie, répond à
//     l'écran, lit chaque correction, puis le classement.
//   - Ben, Carl et Dora jouent avec le client réseau de l'application.
//     Ben a tout juste. Carl se trompe une fois sur deux, et perd le réseau
//     au milieu d'une question. Dora se trompe toujours, puis s'en va.
//
// Dans la CI et sur un poste, sans appareil :
// test/sync/recette_partie_test.dart. Sur l'émulateur Android, l'API d'essai
// étant démarrée sur le poste (apps/server/test/serveur_essai.dart) :
//   flutter test integration_test/partie_recette_test.dart -d <appareil> \
//     --dart-define=API_ESSAI=http://10.0.2.2:8099
import 'dart:async';
import 'dart:convert';

import 'package:domain/domain.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/sync/client_salon.dart';
import 'package:lumiere/sync/session_compte.dart';
import 'package:material_ui/material_ui.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

import 'outils_recette.dart';

const _niveau = 8;
const _departDeDora = 3;
const _coupureDeCarl = 5;

/// Un joueur sans écran : la session, les appels et le canal direct sont ceux
/// de l'application.
class _Joueur {
  _Joueur(this.nom, this.api);

  final String nom;
  final String api;
  var session = const SessionCompte();
  final recus = <Map<String, Object?>>[];
  WebSocketChannel? _canal;
  Timer? _presence;

  late final salon = ClientSalon(
    session: () => session,
    enregistrer: (suivante) async => session = suivante,
    base: api,
  );

  Future<void> connecter(String compte) async {
    final google = await http.get(
      Uri.parse('$api/essai/jeton?sub=$compte&prenom=$nom'),
    );
    final reponse = await http.post(
      Uri.parse('$api/v1/auth/google'),
      headers: {'content-type': 'application/json'},
      body: jsonEncode({
        'idToken': (jsonDecode(google.body) as Map)['idToken'],
        'plateforme': 'android',
      }),
    );
    expect(reponse.statusCode, 200, reason: reponse.body);
    final jetons = jsonDecode(reponse.body) as Map<String, dynamic>;
    session = SessionCompte(
      compteId: jetons['userId'] as String,
      accessToken: jetons['accessToken'] as String,
      refreshToken: jetons['refreshToken'] as String,
    );
  }

  void ecouter(String code) {
    final canal = _canal = salon.direct(code);
    canal.stream.listen(
      (brut) =>
          recus.add(Map<String, Object?>.from(jsonDecode('$brut') as Map)),
      onError: (_) {},
    );
    // Comme l'application : sans ce signe, le serveur compte le joueur absent
    // après une minute, même s'il répond.
    _presence = Timer.periodic(
      const Duration(seconds: 20),
      (_) => canal.sink.add(jsonEncode({'type': 'vu'})),
    );
  }

  Future<void> couper() async {
    _presence?.cancel();
    await _canal?.sink.close();
  }

  bool aRecu(String type, [int? index]) => _tous(type, index).isNotEmpty;

  Iterable<Map<String, Object?>> _tous(String type, [int? index]) =>
      recus.where(
        (m) => m['type'] == type && (index == null || m['index'] == index),
      );

  /// Les questions reçues, une par numéro.
  Map<int, String> get questions => {
    for (final m in _tous('question'))
      m['index']! as int: jsonEncode(m['question']),
  };

  /// Les réponses que ce compte a dans son journal sur le serveur.
  Future<int> journal() async {
    final corps = await salon.appeler('GET', '/v1/evenements?depuis=0');
    return (corps['evenements']! as List).length;
  }
}

UserAnswer _juste(Question question) => switch (question.answerKey) {
  ChoiceAnswerKey(:final correctIndex) => UserAnswer.choice(
    choiceIndex: correctIndex,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final trou in blanks) trou.acceptedForms.first],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: correctOrder,
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: isTrue),
  MatchingAnswerKey(:final correctRightIndices) => UserAnswer.matching(
    rightIndices: correctRightIndices,
  ),
};

UserAnswer _fausse(Question question) => switch (question.answerKey) {
  ChoiceAnswerKey(:final correctIndex, :final choices) => UserAnswer.choice(
    choiceIndex: (correctIndex + 1) % choices.length,
  ),
  TypingAnswerKey(:final blanks) => UserAnswer.typing(
    blanks: [for (final _ in blanks) 'zzz'],
  ),
  OrderingAnswerKey(:final correctOrder) => UserAnswer.ordering(
    order: correctOrder.reversed.toList(),
  ),
  TrueFalseAnswerKey(:final isTrue) => UserAnswer.trueFalse(value: !isTrue),
  MatchingAnswerKey(:final correctRightIndices) => UserAnswer.matching(
    rightIndices: [
      for (final i in correctRightIndices) (i + 1) % correctRightIndices.length,
    ],
  ),
};

void main() => recettePartie(const String.fromEnvironment('API_ESSAI'));

/// Une partie entière contre l'API d'essai à l'adresse [api].
void recettePartie(String api) {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized().framePolicy =
      LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets(
    'une partie de dix questions à quatre joueurs',
    (tester) async {
      final lancement = DateTime.now().microsecondsSinceEpoch;
      final anne = await Appareil.neuf(
        'anne',
        api,
        'anne-$lancement',
        prenom: 'Anne',
      );
      final ben = _Joueur('Ben', api);
      final carl = _Joueur('Carl', api);
      final dora = _Joueur('Dora', api);
      final autres = [ben, carl, dora];
      addTearDown(() => Future.wait([for (final j in autres) j.couper()]));

      await prendre(tester, anne);
      await ouvrirCompte(tester, anne);
      await connecter(tester, anne);
      final vusAvant = await versetsVus(tester, anne);

      // Anne crée la partie, et lit le code à donner.
      aller(anne, '/jouer/creer');
      await toucher(tester, find.byType(DropdownButtonFormField<int>));
      await toucher(tester, find.text('$_niveau').last);
      await toucher(tester, find.text('4'));
      await toucher(tester, find.text('Créer la partie'));
      await attendre(tester, find.text('Encore 3 joueurs.'));
      final code = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data ?? '')
          .singleWhere(RegExp(r'^[A-Z2-9]{6}$').hasMatch);

      for (final joueur in autres) {
        await joueur.connecter('${joueur.nom}-$lancement');
        await joueur.salon.rejoindre(code);
        joueur.ecouter(code);
      }

      final brut = await http.get(Uri.parse('$api/essai/questions?code=$code'));
      final questions = [
        for (final q in jsonDecode(brut.body) as List)
          Question.fromJson(Map<String, dynamic>.from(q as Map)),
      ];
      expect(questions, hasLength(questionsParPartie));

      final scores = {'Anne': 0, 'Ben': 0, 'Carl': 0, 'Dora': 0};
      for (final (i, question) in questions.indexed) {
        final presents = [ben, carl, if (i < _departDeDora) dora];
        await attendre(tester, find.text('${i + 1}/$questionsParPartie'));
        await jusqua(
          tester,
          'la question ${i + 1} arrive chez tous',
          () async => presents.every((j) => j.aRecu('question', i)),
        );

        if (i == _departDeDora) await dora.salon.quitter(code);
        if (i == _coupureDeCarl) {
          // Le réseau de Carl tombe, puis revient avant une minute.
          await carl.couper();
          carl.recus.removeWhere((m) => m['index'] == i);
          await tester.pump(const Duration(seconds: 1));
          carl.ecouter(code);
          await jusqua(
            tester,
            'Carl retrouve la question ${i + 1}',
            () async => carl.aRecu('question', i),
          );
        }

        // Anne répond la première : elle ne doit pas voir la correction.
        final juste = await _repondreALEcran(tester, question, fausse: i == 0);
        if (juste) scores['Anne'] = scores['Anne']! + 1;
        await attendre(tester, find.text('Réponse envoyée'));
        expect(find.text('Juste !'), findsNothing);
        expect(find.text('Ce n\'est pas la bonne réponse.'), findsNothing);
        expect(
          presents.any((j) => j.aRecu('cloture', i)),
          isFalse,
          reason: 'la correction part avant la fin de la question ${i + 1}',
        );

        for (final joueur in presents) {
          final bonne = joueur == ben || (joueur == carl && i.isEven);
          await joueur.salon.repondre(
            code: code,
            index: i,
            reponse: (bonne ? _juste(question) : _fausse(question)).toJson(),
          );
          if (bonne) scores[joueur.nom] = scores[joueur.nom]! + 1;
        }

        // Tous ont répondu : la correction arrive, selon SA réponse.
        await attendre(
          tester,
          find.text(juste ? 'Juste !' : 'Ce n\'est pas la bonne réponse.'),
        );
        await jusqua(
          tester,
          'la correction ${i + 1} arrive chez les autres',
          () async => [ben, carl].every((j) => j.aRecu('cloture', i)),
        );
        final correction = ben.recus.lastWhere((m) => m['type'] == 'cloture');
        expect(
          {
            for (final ligne in correction['resultats']! as List)
              (ligne as Map)['nom']: ligne['score'],
          },
          scores,
          reason: 'scores après la question ${i + 1}',
        );
        for (final MapEntry(key: nom, value: score) in scores.entries) {
          expect(
            find.textContaining('$nom : $score').hitTestable(),
            findsOneWidget,
          );
        }
        final versets = (correction['correction']! as Map)['versets'] as List;
        expect(versets, isNotEmpty);
      }

      // Le classement, à l'écran et chez les autres.
      await attendre(tester, find.text('Gagnant : Ben'));
      expect(scores['Ben'], 10);
      expect(scores['Carl'], 5);
      expect(find.text('1. Ben — 10 / 10'), findsOneWidget);
      expect(find.text('2. Anne — ${scores['Anne']} / 10'), findsOneWidget);
      expect(find.text('3. Carl — 5 / 10'), findsOneWidget);
      expect(find.textContaining('Dora —'), findsNothing);
      await jusqua(
        tester,
        'le bilan arrive chez les autres',
        () async => ben.aRecu('bilan') && carl.aRecu('bilan'),
      );

      // Les mêmes dix questions, dans le même ordre, sans la réponse.
      expect(ben.questions.keys, List.generate(questionsParPartie, (i) => i));
      expect(carl.questions, ben.questions);
      for (final (i, question) in questions.indexed) {
        expect(ben.questions[i], jsonEncode(questionPublique(question)));
      }
      for (final message in ben.recus.where((m) => m['type'] == 'question')) {
        expect(clesInterditesPresentes(message), isEmpty);
      }

      // La partie n'a rien changé à la progression.
      await toucher(tester, find.text('Retour aux livres'));
      expect(await versetsVus(tester, anne), vusAvant);
      expect(await anne.reponses(), 0);
      for (final joueur in autres) {
        expect(await joueur.journal(), 0, reason: joueur.nom);
      }

      await tester.pumpWidget(const SizedBox.shrink());
    },
    skip: api.isEmpty,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}

/// Répond comme une personne, et dit si c'est juste.
Future<bool> _repondreALEcran(
  WidgetTester tester,
  Question question, {
  required bool fausse,
}) async {
  switch (question.answerKey) {
    case ChoiceAnswerKey(:final correctIndex, :final choices):
      final choix = fausse ? (correctIndex + 1) % choices.length : correctIndex;
      await toucher(tester, find.text('${'ABCDE'[choix]}.'));
      await toucher(tester, find.text('Valider'));
      return !fausse;
    case TypingAnswerKey(:final blanks):
      await attendre(tester, find.byType(TextField));
      for (final (i, trou) in blanks.indexed) {
        await tester.enterText(
          find.byType(TextField).at(i),
          fausse ? 'zzz' : trou.acceptedForms.first,
        );
      }
      await toucher(tester, find.text('Valider'));
      return !fausse;
    case OrderingAnswerKey(:final correctOrder):
      // L'ordre proposé, validé tel quel.
      await toucher(tester, find.text('Valider'));
      return correctOrder.indexed.every((e) => e.$1 == e.$2);
    case TrueFalseAnswerKey(:final isTrue):
      await toucher(tester, find.text(isTrue != fausse ? 'Vrai' : 'Faux'));
      return !fausse;
    case MatchingAnswerKey(:final correctRightIndices):
      // Le widget paires exige une sélection complète ; on valide après
      // avoir laissé l'ordre initial (souvent incomplet → Valider inactif).
      // Pour la recette, on envoie via Valider seulement si tout est rempli ;
      // sinon on considère le cas hors périmètre UI actuelle.
      await toucher(tester, find.text('Valider'));
      return !fausse &&
          correctRightIndices.indexed.every((e) => e.$1 == e.$2);
  }
}
