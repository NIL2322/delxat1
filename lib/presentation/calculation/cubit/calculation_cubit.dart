import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/flow_measurement.dart';
import '../../../domain/entities/parameter_table.dart';
import '../../../domain/entities/calculation_record.dart';
import '../../../domain/entities/river_calculation.dart';
import '../../../domain/services/calculation_service.dart';
import '../../../domain/services/excel_export_service.dart';
import '../../../data/database/database_helper.dart';

abstract class CalculationState {}

class CalculationInitial extends CalculationState {}

class CalculationLoading extends CalculationState {}

class CalculationLoaded extends CalculationState {
  final List<ParameterTable> parameterTables;
  final List<RiverCalculation> riverCalculations;
  final double totalFlowRate;

  CalculationLoaded({
    required this.parameterTables,
    required this.riverCalculations,
  }) : totalFlowRate = riverCalculations.fold(
    0.0,
        (total, river) => total + river.flowRate,
  );

  CalculationLoaded copyWith({
    List<ParameterTable>? parameterTables,
    List<RiverCalculation>? riverCalculations,
  }) {
    return CalculationLoaded(
      parameterTables: parameterTables ?? this.parameterTables,
      riverCalculations: riverCalculations ?? this.riverCalculations,
    );
  }
}

class CalculationError extends CalculationState {
  final String message;
  CalculationError({required this.message});
}

// 添加导出相关状态
class CalculationExporting extends CalculationState {
  final List<RiverCalculation> riverCalculations;

  CalculationExporting({required this.riverCalculations});
}

class CalculationExportSuccess extends CalculationState {
  final List<RiverCalculation> riverCalculations;

  CalculationExportSuccess({required this.riverCalculations});
}

class CalculationExportFailure extends CalculationState {
  final List<RiverCalculation> riverCalculations;
  final String error;

  CalculationExportFailure({required this.riverCalculations, required this.error});
}

class CalculationCubit extends Cubit<CalculationState> {
  final DatabaseHelper databaseHelper;

  CalculationCubit({required this.databaseHelper}) : super(CalculationInitial()) {
    _loadInitialData();
  }

  Future<void> _loadInitialData() async {
    try {
      emit(CalculationLoading());
      final tables = await databaseHelper.getParameterTables();

      emit(CalculationLoaded(
        parameterTables: tables,
        riverCalculations: [],
      ));
    } catch (e) {
      emit(CalculationError(message: '加载参数表失败: $e'));
    }
  }

  Future<void> loadParameterTables() async {
    await _loadInitialData();
  }

  // 添加河道计算项
  void addRiverCalculation(ParameterTable table, double waterLevel) {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      final flowRate = CalculationService.calculateFlowRate(waterLevel, table);

      final newRiver = RiverCalculation(
        id: '${table.riverCode}_${DateTime.now().millisecondsSinceEpoch}',
        parameterTable: table,
        waterLevel: waterLevel,
        flowRate: flowRate,
      );

      final newCalculations = List<RiverCalculation>.from(currentState.riverCalculations)
        ..add(newRiver);

      emit(currentState.copyWith(riverCalculations: newCalculations));
    }
  }

  // 更新河道水位
  void updateRiverWaterLevel(String riverId, double waterLevel) {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      final newCalculations = currentState.riverCalculations.map((river) {
        if (river.id == riverId) {
          final flowRate = CalculationService.calculateFlowRate(waterLevel, river.parameterTable);
          return river.copyWith(waterLevel: waterLevel, flowRate: flowRate);
        }
        return river;
      }).toList();

      emit(currentState.copyWith(riverCalculations: newCalculations));
    }
  }

  // 删除河道计算项
  void removeRiverCalculation(String riverId) {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      final newCalculations = currentState.riverCalculations
          .where((river) => river.id != riverId)
          .toList();

      emit(currentState.copyWith(riverCalculations: newCalculations));
    }
  }

  // 切换河道展开状态
  void toggleRiverExpansion(String riverId) {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      final newCalculations = currentState.riverCalculations.map((river) {
        if (river.id == riverId) {
          return river.copyWith(isExpanded: !river.isExpanded);
        }
        return river;
      }).toList();

      emit(currentState.copyWith(riverCalculations: newCalculations));
    }
  }

  // 保存所有计算记录
  Future<void> saveAllCalculations() async {
    final currentState = state;
    if (currentState is! CalculationLoaded) return;

    try {
      for (final river in currentState.riverCalculations) {
        final record = CalculationRecord(
          riverName: river.parameterTable.riverName,
          riverCode: river.parameterTable.riverCode,
          waterLevel: river.waterLevel,
          flowRate: river.flowRate,
          timestamp: DateTime.now(),
        );
        await databaseHelper.insertCalculationRecord(record);
      }
    } catch (e) {
      emit(CalculationError(message: '保存记录失败: $e'));
    }
  }

  // 清空所有计算
  void clearAllCalculations() {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      emit(currentState.copyWith(riverCalculations: []));
    }
  }

  // 导出水位流量计算结果到Excel
  Future<void> exportToExcel({required String stationName}) async {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      try {
        emit(CalculationExporting(riverCalculations: currentState.riverCalculations));

        final userData = {
          'exportTime': DateTime.now().toString(),
          'stationName': stationName,
        };

        final success = await ExcelExportService.exportWaterLevelFlowData(
          stationName: stationName,
          riverCalculations: currentState.riverCalculations,
          userProvidedData: userData,
          fileName: '${stationName}_水位流量计算_${DateTime.now().millisecondsSinceEpoch}',
        );

        if (success) {
          emit(CalculationExportSuccess(riverCalculations: currentState.riverCalculations));
          // 2秒后返回正常状态
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        } else {
          emit(CalculationExportFailure(
            riverCalculations: currentState.riverCalculations,
            error: '导出失败，请检查存储权限',
          ));
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        }
      } catch (e) {
        emit(CalculationExportFailure(
          riverCalculations: currentState.riverCalculations,
          error: '导出失败: $e',
        ));
        await Future.delayed(Duration(seconds: 2));
        emit(currentState);
      }
    }
  }

  // 导出流速仪测量结果到Excel
  Future<void> exportVelocityMeasurement({
    required String stationName,
    required FlowMeasurement flowMeasurement,
    required Map<String, dynamic> userProvidedData,
  }) async {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      try {
        emit(CalculationExporting(riverCalculations: currentState.riverCalculations));

        // 调用修复后的方法
        final calculatedData = CalculationService.prepareVelocityExportData(flowMeasurement);

        final success = await ExcelExportService.exportFlowMeasurementData(
          stationName: stationName,
          flowMeasurement: flowMeasurement,
          userProvidedData: userProvidedData,
          calculatedData: calculatedData,
          fileName: '${stationName}_流速仪测量_${DateTime.now().millisecondsSinceEpoch}',
        );

        if (success) {
          emit(CalculationExportSuccess(riverCalculations: currentState.riverCalculations));
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        } else {
          emit(CalculationExportFailure(
            riverCalculations: currentState.riverCalculations,
            error: '导出失败，请检查存储权限',
          ));
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        }
      } catch (e) {
        emit(CalculationExportFailure(
          riverCalculations: currentState.riverCalculations,
          error: '导出失败: $e',
        ));
        await Future.delayed(Duration(seconds: 2));
        emit(currentState);
      }
    }
  }

  // 添加一个通用的导出方法，用于处理各种类型的导出
  Future<void> exportCalculationData({
    required String stationName,
    required String exportType,
    required dynamic data,
    Map<String, dynamic>? userProvidedData,
  }) async {
    final currentState = state;
    if (currentState is CalculationLoaded) {
      try {
        emit(CalculationExporting(riverCalculations: currentState.riverCalculations));

        bool success = false;

        switch (exportType) {
          case 'water_level_flow':
            success = await ExcelExportService.exportWaterLevelFlowData(
              stationName: stationName,
              riverCalculations: currentState.riverCalculations,
              userProvidedData: userProvidedData ?? {},
              fileName: '${stationName}_水位流量计算_${DateTime.now().millisecondsSinceEpoch}',
            );
            break;

          case 'velocity_measurement':
            if (data is FlowMeasurement) {
              final calculatedData = CalculationService.prepareVelocityExportData(data);
              success = await ExcelExportService.exportFlowMeasurementData(
                stationName: stationName,
                flowMeasurement: data,
                userProvidedData: userProvidedData ?? {},
                calculatedData: calculatedData,
                fileName: '${stationName}_流速仪测量_${DateTime.now().millisecondsSinceEpoch}',
              );
            }
            break;
        }

        if (success) {
          emit(CalculationExportSuccess(riverCalculations: currentState.riverCalculations));
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        } else {
          emit(CalculationExportFailure(
            riverCalculations: currentState.riverCalculations,
            error: '导出失败，请检查存储权限或数据格式',
          ));
          await Future.delayed(Duration(seconds: 2));
          emit(currentState);
        }
      } catch (e) {
        emit(CalculationExportFailure(
          riverCalculations: currentState.riverCalculations,
          error: '导出失败: $e',
        ));
        await Future.delayed(Duration(seconds: 2));
        emit(currentState);
      }
    }
  }
}