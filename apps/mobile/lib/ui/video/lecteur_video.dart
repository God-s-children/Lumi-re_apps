/// Le lecteur YouTube dans la page, sur le Web ; ailleurs, `null` : la vidéo
/// s'ouvre dans le navigateur intégré.
library;

export 'lecteur_video_natif.dart'
    if (dart.library.js_interop) 'lecteur_video_web.dart';
