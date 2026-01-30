import 'package:deyo_mobile/data/models/game.dart';
import 'package:deyo_mobile/domain/usecases/game/get_games.dart';
import 'package:flutter/material.dart';

class GamesProvider extends ChangeNotifier {
  final GetGames getGames;

  GamesProvider({required this.getGames});

  List _games = [];

  List get games => _games;

  Future<void> fetchGames() async {
    try {
      _games = await getGames();
      notifyListeners();
    } catch (e) {
      // print("Error fetching user: $e");
    }
  }

  void setGamesData(List<dynamic> gamesList) {
    _games =
        gamesList
            .map(
              (game) => Game(
                id: game['_id'] ?? '',
                name: game['name'] ?? '',
                description: game['description'] ?? '',
                status: game['status'] ?? '',
                levels: List<Map<String, dynamic>>.from(game['levels'] ?? []),
                banner: game['banner'] ?? '',
              ),
            )
            .toList();
    notifyListeners();
  }

  void clearGames() {
    _games = [];
    notifyListeners();
  }
}
