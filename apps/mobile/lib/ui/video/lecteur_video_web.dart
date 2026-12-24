import 'dart:js_interop_unsafe';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

/// Le site est isolé (COEP, voir `web/_headers`) : il ne peut montrer une
/// page d'un autre site que dans un cadre « credentialless », sans cookies.
/// Firefox et Safari ne le connaissent pas : `null`, la vidéo s'ouvre alors
/// dans un nouvel onglet.
Widget? lecteurVideo(String id, String titre) {
  final cadre = web.HTMLIFrameElement();
  if (web.window.crossOriginIsolated && !cadre.has('credentialless')) {
    return null;
  }
  return HtmlElementView.fromTagName(
    tagName: 'iframe',
    onElementCreated: (element) {
      (element as web.HTMLIFrameElement)
        ..setAttribute('credentialless', '')
        ..title = titre
        ..allow = 'autoplay; encrypted-media; fullscreen; picture-in-picture'
        ..allowFullscreen = true
        ..referrerPolicy = 'strict-origin-when-cross-origin'
        ..style.border = '0'
        ..src =
            'https://www.youtube-nocookie.com/embed/$id'
            '?autoplay=1&rel=0&hl=fr&cc_lang_pref=fr';
    },
  );
}
