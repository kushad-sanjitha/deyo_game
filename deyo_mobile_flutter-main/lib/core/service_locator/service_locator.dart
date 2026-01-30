import 'package:deyo_mobile/core/api/api_client.dart';
import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

final getIt = GetIt.instance;

void setupLocator() {
  getIt.registerLazySingleton<ApiClient>(() => ApiClient());

  // Register Dio with TokenInterceptor
  getIt.registerLazySingleton<Dio>(() => getIt<ApiClient>().getDio(tokenInterceptor: true));
  
}
