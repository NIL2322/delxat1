import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../domain/entities/parameter_table.dart';
import '../../../data/database/database_helper.dart';

part 'parameters_state.dart';

class ParametersCubit extends Cubit<ParametersState> {
  final DatabaseHelper databaseHelper;

  ParametersCubit({required this.databaseHelper}) : super(ParametersInitial()) {
    // 初始化时自动加载数据
    loadParameterTables();
  }

  Future<void> loadParameterTables() async {
    try {
      emit(ParametersLoading());
      final tables = await databaseHelper.getParameterTables();
      emit(ParametersLoaded(tables: tables));
    } catch (e) {
      emit(ParametersError(message: '加载参数表失败: $e'));
    }
  }

  Future<void> deleteParameterTable(int tableId) async {
    final currentState = state;
    if (currentState is ParametersLoaded) {
      try {
        await databaseHelper.deleteParameterTable(tableId);
        final updatedTables = currentState.tables.where((t) => t.id != tableId).toList();
        emit(ParametersLoaded(tables: updatedTables));
      } catch (e) {
        emit(ParametersError(message: '删除参数表失败: $e'));
      }
    }
  }

  Future<void> addParameterTable(ParameterTable table) async {
    try {
      // 移除状态检查，允许在任何状态下添加
      await databaseHelper.insertParameterTable(table);

      // 重新加载数据确保一致性
      await loadParameterTables();
    } catch (e) {
      emit(ParametersError(message: '添加参数表失败: $e'));
    }
  }

  // 添加更新方法
  Future<void> updateParameterTable(ParameterTable table) async {
    try {
      await databaseHelper.updateParameterTable(table);
      await loadParameterTables();
    } catch (e) {
      emit(ParametersError(message: '更新参数表失败: $e'));
    }
  }
}