import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart'; // Add this

class AnimatedStar extends StatefulWidget {
  final bool isFilled;
  final int delayMilliseconds;

  const AnimatedStar({
    super.key,
    required this.isFilled,
    required this.delayMilliseconds,
  });

  @override
  AnimatedStarState createState() => AnimatedStarState();
}

class AnimatedStarState extends State<AnimatedStar> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scaleAnimation;
  bool _wasFilled = false;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _scaleAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.elasticOut),
    );

    _triggerAnimation();
  }

  void _triggerAnimation() async {
    if (widget.isFilled && !_wasFilled) {
      await Future.delayed(Duration(milliseconds: widget.delayMilliseconds));
      if (mounted) {
        _controller.forward();
        _playStarSound();
        _wasFilled = true;
      }
    }
  }

  Future<void> _playStarSound() async {
    try {
      await _audioPlayer.play(AssetSource('audio/feedback/star_pop.mp3'));
    } catch (e) {
      print('Error playing star sound: $e');
    }
  }

  @override
  void didUpdateWidget(covariant AnimatedStar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_wasFilled && widget.isFilled) {
      _triggerAnimation();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SvgPicture.asset(
          'assets/images/star.svg',
          width: 50,
          height: 50,
        ),
        ScaleTransition(
          scale: _scaleAnimation,
          child: widget.isFilled
              ? SvgPicture.asset(
                  'assets/images/star_fill.svg',
                  width: 50,
                  height: 50,
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
