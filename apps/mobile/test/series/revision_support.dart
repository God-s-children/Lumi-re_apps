// Outils des tests de révision (LUM-099).
import 'package:domain/domain.dart';
import 'package:domain/testing/testing.dart';

/// Les versets support de cinq questions de l'extrait de Marc.
const List<String> cinqVersets = [
  'Mark.4.40',
  'Mark.1.3',
  'Mark.1.1',
  'Mark.1.2',
  'Mark.4.38',
];

/// Une réponse fausse en découverte sur [verset], à [quand] : le verset
/// entre en boîte 1 et sera dû le lendemain.
JournalEvent reponseFausse(String verset, DateTime quand) =>
    JournalEvent.answer(
      eventId: 'faux-$verset',
      profileId: 'profil-local',
      deviceId: 'appareil-local',
      occurredAt: quand.toUtc(),
      corpusVersion: markSampleCorpusVersion,
      generatorVersion: FakeSeriesGenerator.generatorVersion,
      seriesId: 'decouverte-1',
      seriesKind: SeriesKind.discovery,
      bookId: 'Mark',
      level: 1,
      fingerprint: 'ancienne-$verset',
      patternId: PatternId.fillBlankChoice,
      supportVerseIds: [verset],
      status: AnswerStatus.incorrect,
    );

/// Un générateur de test. En révision, il sert les questions de l'extrait
/// qui portent sur un verset dû. Il garde la dernière demande reçue.
///
/// Le faux générateur du domaine n'a qu'une question par patron : une fois
/// posées, il n'aurait plus rien de nouveau pour une révision (GEN-09).
/// Ici, les empreintes déjà servies ne l'empêchent pas de répondre.
class GenerateurRevision implements SeriesGenerator {
  SeriesRequest? derniereDemande;

  @override
  String get version => FakeSeriesGenerator.generatorVersion;

  @override
  Future<Series?> buildSeries(SeriesRequest request) {
    derniereDemande = request;
    return const FakeSeriesGenerator().buildSeries(
      request.copyWith(servedFingerprints: const []),
    );
  }
}
