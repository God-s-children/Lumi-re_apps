/// Un seul onglet de Lumière à la fois (LUM-113) : sur le Web, un verrou du
/// navigateur ; ailleurs, rien à partager.
library;

export 'onglet_web.dart' if (dart.library.io) 'onglet_natif.dart';
