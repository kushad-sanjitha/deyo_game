import 'package:deyo_mobile/globals.dart';
import 'package:deyo_mobile/presentation/leaderboard/screens/leaderboard_screen.dart';
import 'package:flutter/material.dart';

class LeaderboardIndexPage extends StatefulWidget {
  static const index = 1;
  const LeaderboardIndexPage({super.key});

  @override
  State<LeaderboardIndexPage> createState() => _LeaderboardIndexPageState();
}

class _LeaderboardIndexPageState extends State<LeaderboardIndexPage> {
  final LeaderboardScreen _leaderBoardHomePage = const LeaderboardScreen();

  @override
  Widget build(BuildContext context) {
    return Navigator(
      key: leaderboardNavigatorKey,
      onGenerateRoute: (RouteSettings settings) {
        return MaterialPageRoute(
          settings: settings,
          builder: (BuildContext context) {
            if (settings.name == '/') {
              return _leaderBoardHomePage;
            }
            return _leaderBoardHomePage;
          },
        );
      },
    );
  }
}
