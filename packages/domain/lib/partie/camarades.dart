/// Demandes, acceptations, retraits et blocages (LUM-155).
///
/// Une paire de comptes n'existe qu'une fois. Les identifiants sont rangés
/// pour cela. Le courriel n'est pas stocké.
library;

/// État d'un lien entre deux comptes.
enum StatutLien { demande, accepte, bloque }

/// Un lien entre deux comptes.
class LienComptes {
  const LienComptes({
    required this.compteA,
    required this.compteB,
    required this.statut,
    required this.demandeur,
  });

  final String compteA;
  final String compteB;
  final StatutLien statut;
  final String? demandeur;

  bool implique(String compte) => compte == compteA || compte == compteB;

  String autre(String compte) => compte == compteA ? compteB : compteA;
}

/// Le carnet des liens. Les méthodes renvoient `null` si l'action est
/// acceptée, ou un code d'erreur.
class CarnetCamarades {
  final List<LienComptes> _liens = [];

  List<LienComptes> get liens => List.unmodifiable(_liens);

  /// Demande, ou acceptation si l'autre a déjà demandé.
  String? demander(String de, String vers) {
    if (de == vers) return 'soi_meme';
    final existant = _lien(de, vers);
    if (existant != null && existant.statut == StatutLien.bloque) {
      return 'bloque';
    }
    if (existant != null && existant.statut == StatutLien.accepte) {
      return null;
    }
    if (existant != null &&
        existant.statut == StatutLien.demande &&
        existant.demandeur == vers) {
      return accepter(de, vers);
    }
    if (existant != null && existant.statut == StatutLien.demande) {
      return null;
    }
    final (a, b) = _ordonner(de, vers);
    _liens.add(
      LienComptes(
        compteA: a,
        compteB: b,
        statut: StatutLien.demande,
        demandeur: de,
      ),
    );
    return null;
  }

  String? accepter(String de, String vers) {
    if (de == vers) return 'soi_meme';
    final existant = _lien(de, vers);
    if (existant == null || existant.statut != StatutLien.demande) {
      return 'demande_absente';
    }
    if (existant.demandeur == de) return 'demande_absente';
    _remplacer(existant, StatutLien.accepte, existant.demandeur);
    return null;
  }

  String? refuser(String de, String vers) {
    final existant = _lien(de, vers);
    if (existant == null || existant.statut != StatutLien.demande) {
      return 'demande_absente';
    }
    _liens.remove(existant);
    return null;
  }

  String? retirer(String de, String vers) {
    final existant = _lien(de, vers);
    if (existant == null || existant.statut != StatutLien.accepte) {
      return 'lien_absent';
    }
    _liens.remove(existant);
    return null;
  }

  /// Pose un blocage, retire un lien accepté et annule une demande.
  String? bloquer(String de, String vers) {
    if (de == vers) return 'soi_meme';
    final existant = _lien(de, vers);
    if (existant != null) _liens.remove(existant);
    final (a, b) = _ordonner(de, vers);
    _liens.add(
      LienComptes(
        compteA: a,
        compteB: b,
        statut: StatutLien.bloque,
        demandeur: de,
      ),
    );
    return null;
  }

  /// Lève le blocage sans recréer le lien.
  String? leverBlocage(String de, String vers) {
    final existant = _lien(de, vers);
    if (existant == null || existant.statut != StatutLien.bloque) {
      return 'lien_absent';
    }
    _liens.remove(existant);
    return null;
  }

  bool sontCamarades(String a, String b) {
    final lien = _lien(a, b);
    return lien != null && lien.statut == StatutLien.accepte;
  }

  bool estBloque(String a, String b) {
    final lien = _lien(a, b);
    return lien != null && lien.statut == StatutLien.bloque;
  }

  List<String> camaradesDe(String compte) => [
    for (final lien in _liens)
      if (lien.implique(compte) && lien.statut == StatutLien.accepte)
        lien.autre(compte),
  ];

  List<String> demandesRecues(String compte) => [
    for (final lien in _liens)
      if (lien.implique(compte) &&
          lien.statut == StatutLien.demande &&
          lien.demandeur != compte)
        lien.autre(compte),
  ];

  List<Map<String, String?>> exporter() => [
    for (final lien in _liens)
      {
        'a': lien.compteA,
        'b': lien.compteB,
        'statut': lien.statut.name,
        'demandeur': lien.demandeur,
      },
  ];

  void importer(List<Map<String, Object?>> lignes) {
    _liens.clear();
    for (final ligne in lignes) {
      final a = ligne['a'];
      final b = ligne['b'];
      final statut = ligne['statut'];
      if (a is! String || b is! String || statut is! String) continue;
      _liens.add(
        LienComptes(
          compteA: a,
          compteB: b,
          statut: StatutLien.values.byName(statut),
          demandeur: ligne['demandeur'] as String?,
        ),
      );
    }
  }

  /// Suppression de compte : plus aucun lien.
  void effacerCompte(String compte) {
    _liens.removeWhere((lien) => lien.implique(compte));
  }

  LienComptes? _lien(String a, String b) {
    final (x, y) = _ordonner(a, b);
    for (final lien in _liens) {
      if (lien.compteA == x && lien.compteB == y) return lien;
    }
    return null;
  }

  void _remplacer(LienComptes ancien, StatutLien statut, String? demandeur) {
    final index = _liens.indexOf(ancien);
    _liens[index] = LienComptes(
      compteA: ancien.compteA,
      compteB: ancien.compteB,
      statut: statut,
      demandeur: demandeur,
    );
  }

  (String, String) _ordonner(String a, String b) =>
      a.compareTo(b) <= 0 ? (a, b) : (b, a);
}
