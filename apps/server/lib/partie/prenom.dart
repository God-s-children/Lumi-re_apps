/// Prénom affiché dans un salon. Jamais le courriel (LUM-151).
String prenomAffiche({String? givenName, String? name}) {
  final prenom = givenName?.trim() ?? '';
  if (prenom.isNotEmpty && !prenom.contains('@')) return prenom;
  final complet = name?.trim() ?? '';
  if (complet.isNotEmpty && !complet.contains('@')) {
    return complet.split(RegExp(r'\s+')).first;
  }
  return 'Joueur';
}
