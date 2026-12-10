import 'package:domain/domain.dart';

/// Source SQL indisponible hors VM (Chrome).
class SqlCompatCorpus {
  const SqlCompatCorpus({
    required this.label,
    required this.seriesPerLevel,
    required this.open,
    required this.close,
  });

  final String label;
  final int seriesPerLevel;
  final CorpusRepository Function() open;
  final void Function() close;
}

/// Aucun corpus fichier sur le navigateur.
List<SqlCompatCorpus> sqlCompatCorpora() => const [];
