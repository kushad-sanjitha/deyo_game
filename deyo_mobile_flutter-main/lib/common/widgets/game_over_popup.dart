import 'dart:ui';
import 'package:deyo_mobile/common/widgets/animated_star.dart';
import 'package:deyo_mobile/common/widgets/primary_button.dart';
import 'package:flutter/material.dart';

enum ResultType { gameOver, levelComplete }

class GameOverPopup extends StatelessWidget {
  final int currentScore;
  final int highScore;
  final ResultType resultType;
  final VoidCallback onHome;
  final VoidCallback onAction;

  const GameOverPopup({
    super.key,
    required this.currentScore,
    required this.highScore,
    required this.resultType,
    required this.onHome,
    required this.onAction,
  });

  int _calculateStars() {
    if (currentScore == 0) return 0; // No stars if the score is 0
    if (currentScore >= highScore * 0.8) return 3; // 3 stars for 80% or more
    if (currentScore >= highScore * 0.5) return 2; // 2 stars for 50% or more
    return 1; // 1 star for any score greater than 0 but less than 50%
  }

  String get _actionLabel =>
      resultType == ResultType.levelComplete ? 'Next' : 'Retry';

      IconData get _actionIcon =>
      resultType == ResultType.levelComplete ? Icons.play_arrow_rounded : Icons.refresh;

  @override
  Widget build(BuildContext context) {
    final starCount = _calculateStars();

    return Center(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
            child: Container(
              width: 320,
              padding: const EdgeInsets.only(top: 40, bottom: 32),
              decoration: BoxDecoration(
                color: const Color(0x0D898989),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0x17FFFFFF), width: 2),
                boxShadow: const [
                  BoxShadow(
                    color: Color.fromARGB(20, 255, 255, 255),
                    offset: Offset(0, 2),
                    blurRadius: 4,
                  ),
                ],
              ),
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // Bird behind content
                  Positioned(
                    top: -25,
                    left: 0,
                    right: 10,
                    child: Image.asset(
                      'assets/images/deyo_bird.webp',
                      width: 130,
                      height: 130,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(
                      top: 80,
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _scoreBox(label: 'Your Score', value: currentScore),
                        const SizedBox(height: 12),
                        _scoreBox(label: 'Your Best', value: highScore),
                        const SizedBox(height: 32),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SizedBox(
                              width: 100,
                              height: 38,
                              child: PrimaryButton(
                                label: 'Home',
                                fontSize: 14,
                                onPressed: onHome,
                                borderRadius: 12,
                                icon: Icons.home_filled,
                              ),
                            ),
                             SizedBox(
                              width: 100,
                              height: 38,
                              child: PrimaryButton(
                                label: _actionLabel,
                                fontSize: 14,
                                borderRadius: 12,
                                onPressed: onAction,
                                icon: _actionIcon,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Stars overlapping top border with center star higher
          Positioned(
            top: -30,
            child: SizedBox(
              width: 160,
              height: 60,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned(
                    left: 0,
                    top: 10,
                    child: AnimatedStar(isFilled: starCount >= 1, delayMilliseconds: 0),
                  ),
                  Positioned(
                    top: 0,
                    child: AnimatedStar(isFilled: starCount >= 2, delayMilliseconds: 300),
                  ),
                  Positioned(
                    right: 0,
                    top: 10,
                    child: AnimatedStar(isFilled: starCount >= 3, delayMilliseconds: 600),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _scoreBox({required String label, required int value}) {
    return Container(
      width: 260,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color.fromARGB(255, 150, 150, 150),
        border: Border.all(color: const Color(0x66FFFFFF), width: 2),
        borderRadius: BorderRadius.circular(8),
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            offset: Offset(0, 4),
            blurRadius: 0,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            '$label:',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontFamily: 'Rubik',
              decoration: TextDecoration.none,
            ),
          ),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 16,
              color: Colors.black,
              fontWeight: FontWeight.w700,
              fontFamily: 'Rubik',
              decoration: TextDecoration.none,
            ),
          ),
        ],
      ),
    );
  }
}
