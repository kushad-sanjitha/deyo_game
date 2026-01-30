import 'package:deyo_mobile/data/models/game.dart';

abstract class GameRepository {
  Future<Game> getGames();
}
