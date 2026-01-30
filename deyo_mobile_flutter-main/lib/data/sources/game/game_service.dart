import 'dart:developer';

import 'package:deyo_mobile/core/service_locator/service_locator.dart';
import 'package:deyo_mobile/data/models/game.dart';
import 'package:deyo_mobile/data/sources/game/game_datasource.dart';
import 'package:dio/dio.dart';

class GameService extends GameDatasource {
  final Dio _dio = getIt<Dio>();

  @override
  Future<List<Game>> fetchGames() async {
    try {
      final response = await _dio.get('games/');
      print('Response from games: ${response.data}');
      if (response.statusCode == 200) {
        final List<dynamic> data = response.data['data'];
        return data.map((item) => Game.fromMap(item)).toList();
      } else {
        throw Exception('Failed to load games');
      }
    } catch (e) {
      rethrow;
    }
  }
}
