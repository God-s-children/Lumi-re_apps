import 'dart:convert';
import 'dart:io';

/// Niveaux pour lesquels un livre peut fournir les 10 questions d'une partie.
class CapaciteParties {
  CapaciteParties(this._niveaux);

  final Map<String, Set<int>> _niveaux;

  factory CapaciteParties.depuisJson(String texte) {
    final brut = jsonDecode(texte);
    if (brut is! Map) {
      throw const FormatException('capacite_parties.json illisible');
    }
    return CapaciteParties({
      for (final entree in brut.entries)
        '${entree.key}': {
          for (final niveau in entree.value as List) niveau as int,
        },
    });
  }

  factory CapaciteParties.depuisFichier(File fichier) =>
      CapaciteParties.depuisJson(fichier.readAsStringSync());

  /// Cherche le fichier à côté du serveur, puis depuis la racine du dépôt.
  factory CapaciteParties.depuisDisque() {
    for (final chemin in [
      'data/capacite_parties.json',
      'apps/server/data/capacite_parties.json',
      '/data/capacite_parties.json',
    ]) {
      final fichier = File(chemin);
      if (fichier.existsSync()) return CapaciteParties.depuisFichier(fichier);
    }
    throw StateError('data/capacite_parties.json est introuvable.');
  }

  bool suffisant(String livre, int niveau) =>
      _niveaux[livre]?.contains(niveau) ?? false;
}
