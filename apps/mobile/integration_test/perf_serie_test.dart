// LUM-093, critère d'acceptation : aucune image de plus de 50 ms pendant la
// construction d'une série (CLI-04).
//
// Pendant qu'une animation tourne, on construit des séries avec le vrai
// générateur, hors du fil d'interface, et on relève la durée de chaque
// image (du signal de synchronisation à la fin du rendu).
//
// Lancer sur l'appareil de référence, en mode profil :
//   flutter drive --profile --driver=test_driver/integration_test.dart \
//     --target=integration_test/perf_serie_test.dart
// ou, plus simplement : flutter test integration_test/perf_serie_test.dart
//
// Sur le Web, il n'y a pas d'isolat : la série est construite par étapes
// dans le fil d'interface. Le test y relève les durées sans les exiger
// (voir docs/PASSATION.md, LUM-093).
import 'dart:ui';

import 'package:domain/domain.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:lumiere/calcul/executeur.dart';
import 'package:lumiere/calcul/generateur_hors_fil.dart';
import 'package:lumiere/data/open_data_layer.dart';

/// Durée maximale d'une image pendant la construction (critère du ticket).
const Duration imageMax = Duration(milliseconds: 50);

/// Nombre de séries construites pendant la mesure.
const int series = 8;

SeriesGenerator vraiGenerateur(
  CorpusRepository corpus,
  Future<void> Function()? pause,
) => DiscoverySeriesGenerator(corpus, pause: pause);

SeriesRequest demande(int index) => SeriesRequest(
  seriesId: 'perf-$index',
  profileId: 'perf',
  bookId: 'Mark',
  level: 1,
  kind: SeriesKind.discovery,
  index: index,
);

/// Une animation continue : l'écran redessine une image à chaque
/// rafraîchissement, comme un indicateur de chargement.
class AnimationContinue extends StatefulWidget {
  const AnimationContinue({super.key});

  @override
  State<AnimationContinue> createState() => _AnimationState();
}

class _AnimationState extends State<AnimationContinue>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 1),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.ltr,
    child: Center(
      child: RotationTransition(
        turns: _c,
        child: const SizedBox.square(
          dimension: 120,
          child: ColoredBox(color: Color(0xFFFDBA74)),
        ),
      ),
    ),
  );
}

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  // Les images sont dessinées en temps réel pendant les attentes du test.
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('aucune image de plus de 50 ms pendant la construction '
      'd\'une série', (tester) async {
    await tester.pumpWidget(const AnimationContinue());

    final donnees = await openDataLayer();
    addTearDown(donnees.close);
    final generateur = GenerateurHorsFil(
      corpus: () async => donnees.corpus,
      fabrique: vraiGenerateur,
      executeur: executeurDeLaPlateforme(),
      version: generatorVersion,
    );

    // Mise en route : lecture du livre, premier isolat, premières images.
    expect(await generateur.buildSeries(demande(0)), isNotNull);
    await Future<void>.delayed(const Duration(milliseconds: 500));

    final images = <FrameTiming>[];
    void releve(List<FrameTiming> lot) => images.addAll(lot);
    SchedulerBinding.instance.addTimingsCallback(releve);
    final chrono = Stopwatch()..start();
    var questions = 0;
    for (var i = 1; i <= series; i++) {
      final serie = await generateur.buildSeries(demande(i));
      expect(serie, isNotNull, reason: 'série $i');
      questions += serie!.questions.length;
    }
    chrono.stop();
    // Les durées arrivent par lots, avec un peu de retard.
    await Future<void>.delayed(const Duration(seconds: 1));
    SchedulerBinding.instance.removeTimingsCallback(releve);

    expect(images, isNotEmpty, reason: 'aucune image relevée');
    final durees = [for (final f in images) f.totalSpan]..sort();
    final pire = durees.last;
    final lentes = durees.where((d) => d > imageMax).length;
    final resume =
        '$series séries ($questions questions) en '
        '${chrono.elapsedMilliseconds} ms ; ${images.length} images, '
        'médiane ${durees[durees.length ~/ 2].inMilliseconds} ms, '
        'pire ${pire.inMilliseconds} ms, $lentes au-dessus de '
        '${imageMax.inMilliseconds} ms';
    // ignore: avoid_print
    print('LUM-093 perf : $resume');
    binding.reportData = {
      'series': series,
      'questions': questions,
      'construction_ms': chrono.elapsedMilliseconds,
      'images': images.length,
      'pire_image_ms': pire.inMilliseconds,
      'images_lentes': lentes,
    };

    if (!kIsWeb) {
      expect(pire, lessThanOrEqualTo(imageMax), reason: resume);
    }
  });
}
