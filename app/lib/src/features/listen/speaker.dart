import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

/// Reads text aloud with the phone's own voice.
abstract interface class Speaker {
  /// False when the phone has no voice for [language] ('en' or 'or').
  Future<bool> setLanguage(String language);

  /// 1.0 is normal speed.
  Future<void> setSpeed(double speed);

  /// Completes when [text] was spoken (or [stop] was called).
  Future<void> speak(String text);
  Future<void> stop();

  /// Keeps the screen on while listening.
  Future<void> keepAwake(bool on);
}

class PhoneSpeaker implements Speaker {
  final FlutterTts _tts = FlutterTts();
  Completer<void>? _speaking;

  PhoneSpeaker() {
    _tts.setCompletionHandler(_finished);
    _tts.setErrorHandler((_) => _finished());
  }

  void _finished() {
    final c = _speaking;
    _speaking = null;
    if (c != null && !c.isCompleted) c.complete();
  }

  @override
  Future<bool> setLanguage(String language) async {
    final code = language == 'or' ? 'or-IN' : 'en-IN';
    if (await _tts.isLanguageAvailable(code) == true) {
      await _tts.setLanguage(code);
      return true;
    }
    if (language == 'en' && await _tts.isLanguageAvailable('en-US') == true) {
      await _tts.setLanguage('en-US');
      return true;
    }
    return false;
  }

  @override
  Future<void> setSpeed(double speed) => _tts.setSpeechRate(speed / 2);

  @override
  Future<void> speak(String text) async {
    _finished();
    final c = _speaking = Completer<void>();
    if (await _tts.speak(text) != 1) _finished();
    return c.future;
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    _finished();
  }

  @override
  Future<void> keepAwake(bool on) => WakelockPlus.toggle(enable: on);
}

final speakerProvider = Provider<Speaker>((ref) => PhoneSpeaker());
