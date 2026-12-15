import 'package:livekit_client/livekit_client.dart';

import '../config/livekit_config.dart';

class LiveKitService {
  Room? _room;

  bool _connected = false;
  bool _transmitting = false;

  Room? get room => _room;

  bool get isConnected => _connected;

  bool get isTransmitting => _transmitting;

  int get participantCount {
    if (_room == null || !_connected) return 0;

    return _room!.remoteParticipants.length + 1;
  }

  // ==========================================
  // CONECTAR A LIVEKIT
  // ==========================================

  Future<void> connect(String token) async {
    if (_room != null) {
      await disconnect();
    }

    final room = Room();

    _room = room;

    try {
      await room.connect(LiveKitConfig.serverUrl, token);

      await room.localParticipant?.setMicrophoneEnabled(false);

      _connected = true;
      _transmitting = false;
    } catch (_) {
      await disconnect();
      rethrow;
    }
  }

  // ==========================================
  // ACTIVAR MICRÓFONO
  // ==========================================

  Future<void> startTransmission() async {
    final participant = _room?.localParticipant;

    if (!_connected || participant == null) return;

    await participant.setMicrophoneEnabled(true);

    _transmitting = true;
  }

  // ==========================================
  // DESACTIVAR MICRÓFONO
  // ==========================================

  Future<void> stopTransmission() async {
    final participant = _room?.localParticipant;

    if (participant == null) return;

    await participant.setMicrophoneEnabled(false);

    _transmitting = false;
  }

  // ==========================================
  // DESCONECTAR
  // ==========================================

  Future<void> disconnect() async {
    final room = _room;

    _room = null;
    _connected = false;
    _transmitting = false;

    if (room == null) return;

    try {
      await room.localParticipant?.setMicrophoneEnabled(false);
    } finally {
      try {
        await room.disconnect();
      } finally {
        await room.dispose();
      }
    }
  }
}
