import 'package:deyo_mobile/core/service_locator/service_locator.dart';
import 'package:dio/dio.dart';

class GameService {
  final Dio _dio = getIt<Dio>();

  Future<Map<String, dynamic>> fetchRoundData(String levelId, int roundNo) async {
    try {
       final response = await _dio.get('letters/levels/$levelId/rounds/$roundNo');
      return response.data['data'] ?? [];
    } catch (e) {
      rethrow;
    }
   
  }

}
