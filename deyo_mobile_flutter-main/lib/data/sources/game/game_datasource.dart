import 'package:deyo_mobile/data/models/game.dart';

abstract class GameDatasource {
  Future<List<Game>> fetchGames();

}
