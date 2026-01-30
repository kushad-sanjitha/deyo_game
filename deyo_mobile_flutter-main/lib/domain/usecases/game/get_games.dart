import 'package:deyo_mobile/data/models/game.dart';
import 'package:deyo_mobile/data/repository/game/game_repository_impl.dart';

class GetGames {
  final GameRepositoryImpl repository;
  GetGames(this.repository);


  Future<List<Game>> call() async {
    final games = await repository.fetchGames();
    return games;
  }

}
