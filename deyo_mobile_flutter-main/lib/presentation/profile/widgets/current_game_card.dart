import 'package:deyo_mobile/presentation/profile/widgets/game_gradient_overlay.dart';
import 'package:deyo_mobile/presentation/profile/widgets/game_header.dart';
import 'package:deyo_mobile/presentation/profile/widgets/game_progress_bar.dart';
import 'package:deyo_mobile/presentation/profile/widgets/rotated_game_banner.dart';
import 'package:deyo_mobile/presentation/profile/widgets/rotated_game_label.dart';
import 'package:deyo_mobile/data/models/game.dart';
import 'package:flutter/material.dart';

class CurrentGameCard extends StatelessWidget {
  final Game game;
  final int level;
  final int round;
  final int totalRounds;
  final int score;

  const CurrentGameCard({
    super.key,
    required this.game,
    required this.level,
    required this.round,
    required this.totalRounds,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color.fromARGB(10, 0, 0, 0).withOpacity(0.05),
            offset: const Offset(0, 2),
            blurRadius: 4,
            spreadRadius: 0.5,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -5,
            bottom: 0,
            child: RotatedGameBanner(imageUrl: game.banner),
          ),
            const GameGradientOverlay(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      GameHeader(level: level, score: score),
                      const SizedBox(height: 16),
                      GameProgressBar(current: round, total: totalRounds),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            bottom: -4,
            right: -10,
            child: RotatedGameLabel(name: game.name),
          ),
        ],
      ),
    );
  }
}
