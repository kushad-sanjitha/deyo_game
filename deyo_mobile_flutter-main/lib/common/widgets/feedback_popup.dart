import 'dart:math';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';

class FeedbackPopup {
  static final List<String> _feedbackImages = [
    'assets/images/feedback/perfect.webp',
    'assets/images/feedback/great.webp',
    'assets/images/feedback/good.webp',
  ];

  static final _random = Random();
  static final _audioPlayer = AudioPlayer();

  static Future<void> show(
    BuildContext context, {
    String? imagePath,
    String? audioPath,
  }) async {
    final selectedImage =
        imagePath ?? _feedbackImages[_random.nextInt(_feedbackImages.length)];
    final selectedAudio = audioPath ?? 'audio/feedback/win.mp3';

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (_) => _FeedbackDialog(
            imagePath: selectedImage,
            audioPath: selectedAudio,
          ),
    );
  }
}

class _FeedbackDialog extends StatefulWidget {
  final String imagePath;
  final String audioPath;

  const _FeedbackDialog({required this.imagePath, required this.audioPath});

  @override
  State<_FeedbackDialog> createState() => _FeedbackDialogState();
}

class _FeedbackDialogState extends State<_FeedbackDialog>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _shakeAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _shakeAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));

    _controller.forward();

    _fadeIn();
    _playAudioAndClose();
  }

    @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _fadeIn() {
    Future.delayed(const Duration(milliseconds: 40), () {
      setState(() {
      });
    });
  }

  Future<void> _playAudioAndClose() async {
    try {
      await FeedbackPopup._audioPlayer.play(AssetSource(widget.audioPath));
    } catch (e) {
      debugPrint('Error playing audio: $e');
    }

    await Future.delayed(const Duration(seconds: 1));
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: AnimatedBuilder(
        animation: _shakeAnimation,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(_shakeAnimation.value, 0),
            child: child,
          );
        },
        child: Image.asset(widget.imagePath, width: 350, height: 350),
      ),
    );
  }
}
