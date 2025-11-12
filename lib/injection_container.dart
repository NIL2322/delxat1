import 'package:get_it/get_it.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import 'data/database/database_helper.dart';
import 'domain/services/auth_service.dart';
import 'domain/services/file_service.dart';
import 'presentation/calculation/cubit/calculation_cubit.dart';
import 'presentation/flow_measurement/cubit/flow_measurement_cubit.dart'; // 替换为新的Cubit
import 'presentation/statistics/cubit/statistics_cubit.dart';
import 'presentation/parameters/cubit/parameters_cubit.dart';
import 'presentation/auth/cubit/auth_cubit.dart';

final getIt = GetIt.instance;

Future<void> init() async {
  // Database - 使用单例实例
  getIt.registerLazySingleton<DatabaseHelper>(() => DatabaseHelper.instance);

  // Secure Storage
  getIt.registerLazySingleton<FlutterSecureStorage>(() => const FlutterSecureStorage());

  // Services - 使用正确的参数名称
  getIt.registerLazySingleton<AuthService>(() => AuthService(storage: getIt<FlutterSecureStorage>()));
  getIt.registerLazySingleton<FileService>(() => FileService());

  // Cubits
  getIt.registerFactory<CalculationCubit>(() => CalculationCubit(databaseHelper: getIt<DatabaseHelper>()));
  getIt.registerFactory<FlowMeasurementCubit>(() => FlowMeasurementCubit()); // 替换为新的流速测算Cubit
  getIt.registerFactory<StatisticsCubit>(() => StatisticsCubit()); // 无参构造函数
  getIt.registerFactory<ParametersCubit>(() => ParametersCubit(databaseHelper: getIt<DatabaseHelper>()));
  getIt.registerFactory<AuthCubit>(() => AuthCubit(authService: getIt<AuthService>()));
}