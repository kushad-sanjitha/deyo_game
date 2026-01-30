import 'dart:async';

import 'package:flutter/material.dart';

class GameTimerController {
  StreamSubscription<int>? _subscription;
  Timer? _timer;
  int? _timeLeft;
  bool _isPaused = false;

  void start({
    required int duration,
    required ValueChanged<int> onTick,
    required VoidCallback onComplete,
  }) {
    _timeLeft = duration;
    onTick(_timeLeft!); // Immediately notify with initial time

    _subscription = Stream.periodic(const Duration(seconds: 1), (i) => i).listen((i) {
      if (_isPaused || _timeLeft == null) return;
      _timeLeft = _timeLeft! - 1;
      if (_timeLeft! <= 0) {
        _subscription?.cancel();
        onComplete();
      } else {
        onTick(_timeLeft!);
      }
    });

    // _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
    //   if (_isPaused) return;
    //   if (_timeLeft != null) _timeLeft = _timeLeft! - 1;
    //
    //   if (_timeLeft != null && _timeLeft! <= 0) {
    //     timer.cancel();
    //     onComplete();
    //   } else {
    //     onTick(_timeLeft!);
    //   }
    // });
  }

  void pause() {
    _isPaused = true;
  }

  void resume() {
    _isPaused = false;
  }

  void stop() {
    _subscription?.cancel();
    _timer?.cancel();
    _isPaused = false;
  }

  void dispose() => stop();

  // void stop() => _timer?.cancel();
  // void dispose() => stop();
}


