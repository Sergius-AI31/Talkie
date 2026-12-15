
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/livekit_service.dart';

class VoiceTestScreen extends StatefulWidget {
  const VoiceTestScreen({super.key});

  @override
  State<VoiceTestScreen> createState() =>
      _VoiceTestScreenState();
}

class _VoiceTestScreenState extends State<VoiceTestScreen>
    with WidgetsBindingObserver {
  final _service = LiveKitService();
  final _tokenController = TextEditingController();

  static const green = Color(0xFF10B981);
  static const background = Color(0xFF0D1117);
  static const surface = Color(0xFF161B22);

  bool _connected = false;
  bool _connecting = false;
  bool _transmitting = false;
  bool _pressed = false;
  bool _changingMic = false;
  bool _closing = false;

  int _participants = 0;

  String _status = 'Sin conexión';

  Timer? _timer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) {
      _release();
    }
  }

  Future<void> _connect() async {
    final token = _tokenController.text.trim();

    if (token.isEmpty || _connecting || _connected) {
      return;
    }

    setState(() {
      _connecting = true;
      _status = 'Conectando con LiveKit...';
    });

    try {
      await _service.connect(token);

      if (!mounted || _closing) {
        await _service.disconnect();
        return;
      }

      _tokenController.clear();

      setState(() {
        _connected = true;
        _status = 'Conectado';
        _participants = _service.participantCount;
      });

      _timer = Timer.periodic(
        const Duration(seconds: 1),
        (_) {
          if (!mounted) return;

          setState(() {
            _participants = _service.participantCount;
          });
        },
      );
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _status = 'Error de conexión. Revisa el token y la red.';
      });
    } finally {
      if (mounted) {
        setState(() => _connecting = false);
      }
    }
  }

  Future<void> _press() async {
    if (!_connected ||
        _connecting ||
        _closing ||
        _changingMic ||
        _pressed) {
      return;
    }

    _pressed = true;
    await _syncMicrophone();
  }

  Future<void> _release() async {
    _pressed = false;
    await _syncMicrophone();
  }

  Future<void> _syncMicrophone() async {
    if (_changingMic || !_connected) return;

    _changingMic = true;

    try {
      while (_connected && _pressed != _transmitting) {
        final enable = _pressed && !_closing;

        if (enable) {
          await _service.startTransmission();
        } else {
          await _service.stopTransmission();
        }

        _transmitting = enable;

        if (mounted) {
          setState(() {
            _status = _transmitting
                ? 'Transmitiendo voz'
                : 'Micrófono silenciado';
          });
        }
      }
    } catch (_) {
      _pressed = false;

      try {
        await _service.stopTransmission();
      } catch (_) {
        try {
          await _service.disconnect();
        } catch (_) {}
        _connected = false;
      }

      _transmitting = false;

      if (mounted) {
        setState(() {
          _status = 'Error de micrófono. Revisa los permisos.';
        });
      }
    } finally {
      _changingMic = false;
    }
  }

  Future<void> _disconnect() async {
    if (_closing) return;

    _closing = true;
    _pressed = false;

    _timer?.cancel();

    while (_changingMic) {
      await Future<void>.delayed(
        const Duration(milliseconds: 30),
      );
    }

    try {
      await _service.disconnect();
    } catch (_) {
      // Se restablece el estado visual.
    }

    if (!mounted) return;

    setState(() {
      _connected = false;
      _transmitting = false;
      _participants = 0;
      _closing = false;
      _status = 'Desconectado';
    });
  }

  KeyEventResult _handleKeyboard(
    FocusNode node,
    KeyEvent event,
  ) {
    if (!_connected ||
        event.logicalKey != LogicalKeyboardKey.space) {
      return KeyEventResult.ignored;
    }

    if (event is KeyDownEvent) {
      _press();
    }

    if (event is KeyUpEvent) {
      _release();
    }

    return KeyEventResult.handled;
  }

  @override
  void dispose() {
    _closing = true;
    _pressed = false;

    WidgetsBinding.instance.removeObserver(this);

    _timer?.cancel();
    _tokenController.dispose();

    unawaited(_service.disconnect().catchError((Object _) {}));

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final activeColor = _transmitting
        ? const Color(0xFF00E676)
        : green;

    return PopScope(
      canPop: !_connected && !_connecting && !_closing,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop || _connecting) return;

        await _disconnect();

        if (context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _handleKeyboard,
        onFocusChange: (focused) {
          if (!focused) {
            _release();
          }
        },
        child: Scaffold(
          backgroundColor: background,
          appBar: AppBar(
            title: const Text('Talkie · Prueba de voz'),
          ),
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 500,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.all(24),
                        children: [
                          const Icon(
                            Icons.graphic_eq_rounded,
                            color: green,
                            size: 64,
                          ),
                          const SizedBox(height: 20),
                          const Text(
                            'Motor de voz',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'LIVEKIT · WEBRTC',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: green,
                              letterSpacing: 2,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 30),
                          Container(
                            padding: const EdgeInsets.all(22),
                            decoration: BoxDecoration(
                              color: surface,
                              borderRadius:
                                  BorderRadius.circular(18),
                            ),
                            child: Column(
                              children: [
                                Icon(
                                  _connected
                                      ? Icons.wifi_tethering
                                      : Icons.wifi_off,
                                  color: _connected
                                      ? green
                                      : Colors.grey,
                                  size: 36,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  _status,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  '$_participants participantes',
                                  style: const TextStyle(
                                    color: Colors.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (!_connected) ...[
                            const SizedBox(height: 24),
                            TextField(
                              controller: _tokenController,
                              obscureText: true,
                              autocorrect: false,
                              enableSuggestions: false,
                              decoration: const InputDecoration(
                                labelText: 'Token temporal',
                                prefixIcon: Icon(
                                  Icons.key_rounded,
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            FilledButton.icon(
                              onPressed: _connecting
                                  ? null
                                  : _connect,
                              icon: const Icon(Icons.link),
                              label: Text(
                                _connecting
                                    ? 'Conectando...'
                                    : 'Conectar a sala',
                              ),
                            ),
                          ],
                          const SizedBox(height: 24),
                          const Text(
                            'PRUEBA DE DESARROLLO',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Audio real. Sin grabaciones. '
                            'Control de turnos todavía no implementado.',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (_connected)
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          children: [
                            Listener(
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (_) => _press(),
                              onPointerUp: (_) => _release(),
                              onPointerCancel: (_) => _release(),
                              child: AnimatedContainer(
                                duration: const Duration(
                                  milliseconds: 150,
                                ),
                                width: 190,
                                height: 190,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: activeColor.withValues(
                                    alpha: _transmitting
                                        ? 0.9
                                        : 0.12,
                                  ),
                                  border: Border.all(
                                    color: activeColor,
                                    width: 3,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: activeColor
                                          .withValues(
                                        alpha: _transmitting
                                            ? 0.4
                                            : 0.08,
                                      ),
                                      blurRadius: 30,
                                    ),
                                  ],
                                ),
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.mic_rounded,
                                      size: 60,
                                      color: _transmitting
                                          ? Colors.black
                                          : green,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _transmitting
                                          ? 'HABLANDO'
                                          : 'PTT',
                                      style: TextStyle(
                                        color: _transmitting
                                            ? Colors.black
                                            : green,
                                        fontWeight:
                                            FontWeight.bold,
                                        letterSpacing: 2,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              _transmitting
                                  ? 'Suelta para silenciar'
                                  : 'Mantén presionado para hablar',
                              style: const TextStyle(
                                color: Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 20),
                            TextButton.icon(
                              onPressed: _closing
                                  ? null
                                  : _disconnect,
                              icon: const Icon(
                                Icons.call_end,
                                color: Colors.red,
                              ),
                              label: const Text(
                                'Desconectar',
                                style: TextStyle(
                                  color: Colors.red,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
