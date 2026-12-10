import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';

/// Suara: membacakan teks dan pencarian lewat mikrofon. Diganti tiruan di tes.
class Voice {
  /// Bacakan [parts] berurutan. false bila suara bahasa Indonesia tidak ada.
  Future<bool> speak(List<String> parts) async => false;

  Future<void> stop() async {}

  /// Mulai mendengarkan. false bila tidak tersedia atau izin ditolak.
  Future<bool> listen({
    required ValueChanged<String> onText,
    required VoidCallback onDone,
  }) async => false;

  Future<void> stopListening() async {}
}

class DeviceVoice extends Voice {
  final _tts = FlutterTts();
  final _speech = SpeechToText();
  VoidCallback? _onDone;
  var _session = 0;

  void _done() {
    final done = _onDone;
    _onDone = null;
    done?.call();
  }

  @override
  Future<bool> speak(List<String> parts) async {
    final session = ++_session;
    try {
      if (await _tts.isLanguageAvailable('id-ID') != true) return false;
      await _tts.setLanguage('id-ID');
      await _tts.awaitSpeakCompletion(true);
      for (final part in parts) {
        if (session != _session) break; // dihentikan atau diganti
        await _tts.speak(part);
      }
      return true;
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
      return false;
    }
  }

  @override
  Future<void> stop() async {
    _session++;
    try {
      await _tts.stop();
    } catch (_) {
      // Tidak ada yang sedang dibacakan.
    }
  }

  @override
  Future<bool> listen({
    required ValueChanged<String> onText,
    required VoidCallback onDone,
  }) async {
    try {
      final ready = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') _done();
        },
        onError: (_) => _done(),
      );
      if (!ready) return false;
      _onDone = onDone;
      await _speech.listen(
        onResult: (r) => onText(r.recognizedWords),
        listenOptions: SpeechListenOptions(localeId: 'id_ID'),
      );
      return true;
    } catch (e, s) {
      FlutterError.reportError(FlutterErrorDetails(exception: e, stack: s));
      return false;
    }
  }

  @override
  Future<void> stopListening() async {
    await _speech.stop();
    _done();
  }
}

final voiceProvider = Provider<Voice>((ref) => Voice());
