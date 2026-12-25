import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_webrtc/flutter_webrtc.dart';

import 'voix.dart';

final moteurVoixProvider = Provider<MoteurVoix>((ref) => MoteurWebRtc());

/// L'adresse d'un serveur STUN, qui dit à un appareil son adresse publique.
/// Vide : la voix ne passe qu'entre appareils du même réseau.
const _stun = String.fromEnvironment('STUN');

/// Le son va d'un appareil à l'autre par WebRTC, chiffré. Rien n'est
/// enregistré.
class MoteurWebRtc implements MoteurVoix {
  MediaStream? _micro;

  @override
  Future<void> ouvrirMicro() async {
    _micro = await navigator.mediaDevices.getUserMedia({
      'audio': true,
      'video': false,
    });
  }

  @override
  Future<void> fermerMicro() async {
    final micro = _micro;
    _micro = null;
    if (micro == null) return;
    for (final piste in micro.getTracks()) {
      await piste.stop();
    }
    await micro.dispose();
  }

  Future<RTCPeerConnection> _connexion() => createPeerConnection({
    'iceServers': [
      if (_stun.isNotEmpty) {'urls': _stun},
    ],
  });

  @override
  Future<LiaisonVoix> emettre() async {
    final liaison = _LiaisonWebRtc(await _connexion(), () => _micro);
    try {
      final micro = _micro;
      if (micro == null) throw StateError('micro fermé');
      liaison.emetteur = await liaison.connexion.addTrack(
        micro.getAudioTracks().first,
        micro,
      );
      return liaison;
    } on Object {
      await liaison.fermer();
      rethrow;
    }
  }

  @override
  Future<LiaisonVoix> ecouter() async =>
      _LiaisonWebRtc(await _connexion(), () => null);
}

class _LiaisonWebRtc extends LiaisonVoix {
  _LiaisonWebRtc(this.connexion, this._micro) {
    connexion
      ..onConnectionState = (etat) {
        if (etat == RTCPeerConnectionState.RTCPeerConnectionStateConnected) {
          onEtat?.call(true);
        } else if (etat ==
            RTCPeerConnectionState.RTCPeerConnectionStateFailed) {
          onEtat?.call(false);
        }
      }
      ..onIceGatheringState = (etat) {
        if (etat == RTCIceGatheringState.RTCIceGatheringStateComplete &&
            !_chemins.isCompleted) {
          _chemins.complete();
        }
      }
      ..onTrack = (evenement) => unawaited(_jouer(evenement));
  }

  final RTCPeerConnection connexion;
  final MediaStream? Function() _micro;
  RTCRtpSender? emetteur;
  RTCVideoRenderer? _lecteur;
  var _fermee = false;
  final _chemins = Completer<void>();

  Future<void> _jouer(RTCTrackEvent evenement) async {
    if (!kIsWeb) {
      // Sans cela, la voix sortirait par l'écouteur, contre l'oreille.
      if (defaultTargetPlatform == TargetPlatform.android) {
        await Helper.setSpeakerphoneOnButPreferBluetooth();
      }
      return;
    }
    // Un navigateur ne joue le son que dans un élément de la page.
    if (evenement.streams.isEmpty) return;
    final lecteur = RTCVideoRenderer();
    await lecteur.initialize();
    if (_fermee) return lecteur.dispose();
    _lecteur = lecteur..srcObject = evenement.streams.first;
  }

  /// La description part avec tous ses chemins : pas de message `candidat`
  /// à remettre dans l'ordre.
  Future<Map<String, Object?>> _decrire(RTCSessionDescription locale) async {
    await connexion.setLocalDescription(locale);
    await _chemins.future.timeout(const Duration(seconds: 2), onTimeout: () {});
    final complete = await connexion.getLocalDescription() ?? locale;
    return {'type': complete.type, 'sdp': complete.sdp};
  }

  Future<void> _distante(Map<String, Object?> lue) =>
      connexion.setRemoteDescription(
        RTCSessionDescription('${lue['sdp']}', '${lue['type']}'),
      );

  @override
  Future<Map<String, Object?>> offre() async =>
      _decrire(await connexion.createOffer());

  @override
  Future<Map<String, Object?>> repondre(Map<String, Object?> offre) async {
    await _distante(offre);
    return _decrire(await connexion.createAnswer());
  }

  @override
  Future<void> accepter(Map<String, Object?> reponse) => _distante(reponse);

  @override
  Future<void> reprendre() async {
    final piste = _micro()?.getAudioTracks().firstOrNull;
    if (piste != null) await emetteur?.replaceTrack(piste);
  }

  @override
  Future<void> fermer() async {
    if (_fermee) return;
    _fermee = true;
    _lecteur?.srcObject = null;
    await _lecteur?.dispose();
    await connexion.close();
    await connexion.dispose();
  }
}
