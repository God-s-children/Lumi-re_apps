import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

/// Le verrou que tient l'onglet actif (Web Locks). Le navigateur le rend
/// tout seul quand l'onglet se ferme ou se recharge, même brutalement.
const String _verrou = 'lumiere-onglet-actif';

bool get plusieursOngletsPossibles => true;

/// Vrai tant qu'une demande attend que l'autre onglet se ferme.
bool _enAttente = false;

/// Demande à être l'onglet actif. [change] reçoit `true` quand il le
/// devient, `false` si un autre l'est déjà ou prend sa place. Dans ce cas,
/// l'onglet reprend tout seul quand l'autre se ferme.
void demanderOnglet(void Function(bool actif) change) {
  // Un navigateur ancien, ou une page sans HTTPS : pas de verrou. Mieux
  // vaut une application sans cette protection que pas d'application.
  if (!web.window.navigator.has('locks')) {
    change(true);
    return;
  }
  unawaited(_tenir(web.LockOptions(ifAvailable: true), change));
}

/// Prend la place de l'onglet actif, à la demande de l'utilisateur.
void prendreOnglet(void Function(bool actif) change) =>
    unawaited(_tenir(web.LockOptions(steal: true), change));

/// Recharge toute l'application, depuis l'accueil.
void rechargerApplication() => web.window.location.assign('/');

Future<void> _tenir(
  web.LockOptions options,
  void Function(bool actif) change,
) async {
  JSAny? accorde(web.Lock? verrou) {
    if (verrou == null) return null; // un autre onglet le tient
    change(true);
    // Une promesse jamais tenue garde le verrou jusqu'à la fin de l'onglet.
    return JSPromise((JSFunction _, JSFunction _) {}.toJS);
  }

  try {
    await web.window.navigator.locks
        .request(_verrou, options, accorde.toJS)
        .toDart;
  } on Object {
    // Un autre onglet a pris la place.
  }
  // Arrivé ici, cet onglet n'est pas, ou n'est plus, l'onglet actif.
  change(false);
  if (_enAttente) return;
  _enAttente = true;
  unawaited(
    _tenir(web.LockOptions(), (actif) {
      _enAttente = false;
      change(actif);
    }),
  );
}
