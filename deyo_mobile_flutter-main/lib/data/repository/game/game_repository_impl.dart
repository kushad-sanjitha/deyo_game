import 'package:deyo_mobile/data/models/game.dart';
import 'package:deyo_mobile/data/sources/game/game_datasource.dart';

class GameRepositoryImpl implements GameDatasource {
  final GameDatasource remoteDataSource;

  GameRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Game>> fetchGames() async {
    final games = await remoteDataSource.fetchGames();
    return games;
  }


}
