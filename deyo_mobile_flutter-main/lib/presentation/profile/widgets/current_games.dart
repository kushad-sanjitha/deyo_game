import 'package:deyo_mobile/presentation/profile/widgets/current_game_card.dart';
import 'package:deyo_mobile/providers/games/games_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:provider/provider.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';

class CurrentGames extends StatelessWidget {
  const CurrentGames({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<UserProvider, GamesProvider>(
      builder: (context, userProvider, gameProvider, _) {
        final user = userProvider.user;
        final currentLevel = user.currentLevel;
        final currentRound = user.currentRound;
        final currentGameId = currentLevel['game'];

        if (currentGameId == null) {
          return Padding(
            padding: const EdgeInsets.all(2),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 32),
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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // SVG icon
                  SizedBox(
                    height: 64,
                    width: 64,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SvgPicture.asset(
                        'assets/icons/no-game.svg',
                        height: 64,
                        width: 64,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'No game in progress',
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.black54,
                      fontFamily: 'Rubik',
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        }
        if (gameProvider.games.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final game = gameProvider.games.firstWhere(
          (g) => g.id == currentGameId,
          orElse: () => throw Exception('Current game not found'),
        );

        // return Container();

        return CurrentGameCard(
          game: game,
          level: currentLevel['level'],
          round: currentRound,
          totalRounds: currentLevel['config']?['totalRounds'] ?? 1,
          score: user.totalScore,
        );
      },
    );
  }
}
