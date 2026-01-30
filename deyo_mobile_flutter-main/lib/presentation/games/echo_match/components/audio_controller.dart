import 'dart:async';
import 'dart:ui';

import 'package:audioplayers/audioplayers.dart';

class GameAudioController {
  final AudioPlayer _player = AudioPlayer();
  final AudioCache _cache = AudioCache();
  StreamSubscription<void>? _subscription;

  Future<void> preloadAudio(String url) async {
    await _cache.load(url);
  }

  void play(String? url, {VoidCallback? onComplete}) async {
    if (url == null || url.isEmpty) return;

    _subscription?.cancel();
    await _player.play(UrlSource(url));
    _subscription = _player.onPlayerComplete.listen((_) => onComplete?.call());
  }

  void pause() => _player.pause();
  void resume() => _player.resume();
  void stop() => _player.stop();

  void dispose() {
    _player.dispose();
    _subscription?.cancel();
    _cache.clearAll();
  }
}
