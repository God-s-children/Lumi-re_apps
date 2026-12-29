/// Cœur métier de Lumière, en Dart pur : modèles, générateur de questions,
/// validateur, progression et encouragements.
///
/// Ce paquet n'importe jamais Flutter ni Drift (principe PR-4) : il se teste
/// sans interface, sur la VM Dart comme dans le navigateur.
library;

export 'corpus/sql_corpus_repository.dart';
export 'corpus/sql_reader.dart';
export 'encouragements/bank.dart';
export 'encouragements/bank_checks.dart';
export 'encouragements/render.dart';
export 'encouragements/selection.dart';
export 'journal/event_id.dart';
export 'journal/event_store.dart';
export 'model/model.dart';
export 'progress/book_facts.dart';
export 'progress/journal_progress_tracker.dart';
export 'progress/leitner.dart';
export 'progress/levels.dart';
export 'progress/live_journal.dart';
export 'progress/projection.dart';
export 'progress/series_lifecycle.dart';
export 'progress/series_report.dart';
export 'progress/user_state.dart';
export 'ports/ports.dart';
export 'question_bank/prepared_question.dart';
export 'question_bank/quality.dart';
export 'text/normaliser.dart';
export 'validator/distance.dart';
export 'validator/lexical_answer_validator.dart';
export 'validator/lexicons.dart';
export 'validator/proper_names.dart';
export 'validator/typed_input.dart';
export 'generator/generator.dart';
export 'partie/partie.dart';

/// Version du paquet `domain`.

const String domainVersion = '0.0.1';
