import 'package:deyo_mobile/presentation/games/echo_match/providers/single_game_session_provider.dart';
import 'package:deyo_mobile/presentation/games/echo_match/screens/game_content.dart';
import 'package:deyo_mobile/providers/user/user_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class GameScreen extends StatelessWidget {
  final Map<String, dynamic> game;

  const GameScreen({super.key, required this.game});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final gameProvider =
            SingleGameSessionProvider(userProvider: userProvider);
        gameProvider.initData(game);
        return gameProvider;
      },
      child: const GameContent(),
    );
  }
}
