import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

// 在文件内部定义所有需要的类
class CalculationRecord extends Equatable {
  final int? id;
  final String riverName;
  final String riverCode;
  final double waterLevel;
  final double flowRate;
  final DateTime timestamp;
  final String? notes;

  const CalculationRecord({
    this.id,
    required this.riverName,
    required this.riverCode,
    required this.waterLevel,
    required this.flowRate,
    required this.timestamp,
    this.notes,
  });

  @override
  List<Object?> get props => [id, riverName, riverCode, waterLevel, flowRate, timestamp, notes];
}

class DailyFlowData extends Equatable {
  final DateTime date;
  final double flowRate;

  const DailyFlowData(this.date, this.flowRate);

  @override
  List<Object?> get props => [date, flowRate];
}

// 状态类
abstract class StatisticsState extends Equatable {
  const StatisticsState();

  @override
  List<Object> get props => [];
}

class StatisticsInitial extends StatisticsState {}

class StatisticsLoading extends StatisticsState {}

class StatisticsLoaded extends StatisticsState {
  final double? yesterdayAvgFlowRate;
  final double? yesterdayAvgWaterLevel;
  final List<DailyFlowData> trendData;
  final List<CalculationRecord> yesterdayRecords;
  final Map<String, dynamic> overallStats;
  final int totalRecords;

  const StatisticsLoaded({
    this.yesterdayAvgFlowRate,
    this.yesterdayAvgWaterLevel,
    required this.trendData,
    required this.yesterdayRecords,
    required this.overallStats,
    required this.totalRecords,
  });

  @override
  List<Object> get props => [
    if (yesterdayAvgFlowRate != null) yesterdayAvgFlowRate!,
    if (yesterdayAvgWaterLevel != null) yesterdayAvgWaterLevel!,
    trendData,
    yesterdayRecords,
    overallStats,
    totalRecords,
  ];
}

class StatisticsError extends StatisticsState {
  final String message;

  const StatisticsError({required this.message});

  @override
  List<Object> get props => [message];
}

// Cubit 类
class StatisticsCubit extends Cubit<StatisticsState> {
  StatisticsCubit() : super(StatisticsInitial());

  Future<void> loadStatistics() async {
    try {
      emit(StatisticsLoading());

      // 获取昨日日期范围
      final now = DateTime.now();
      final yesterdayStart = DateTime(now.year, now.month, now.day - 1);
      final yesterdayEnd = DateTime(now.year, now.month, now.day);

      // 获取昨日数据 - 使用模拟数据
      final yesterdayRecords = _getMockCalculationRecords(
        startDate: yesterdayStart,
        endDate: yesterdayEnd,
      );

      // 计算昨日平均流量和水位
      double? yesterdayAvgFlowRate;
      double? yesterdayAvgWaterLevel;
      if (yesterdayRecords.isNotEmpty) {
        yesterdayAvgFlowRate = _calculateAverage(yesterdayRecords.map((r) => r.flowRate).toList());
        yesterdayAvgWaterLevel = _calculateAverage(yesterdayRecords.map((r) => r.waterLevel).toList());
      }

      // 获取最近30天的数据（用于趋势图）
      final thirtyDaysAgo = DateTime(now.year, now.month, now.day - 30);
      final recentRecords = _getMockCalculationRecords(
        startDate: thirtyDaysAgo,
        endDate: now,
      );

      // 按天分组计算日均流量
      final dailyFlowRates = <DateTime, List<double>>{};
      for (final record in recentRecords) {
        final date = DateTime(record.timestamp.year, record.timestamp.month, record.timestamp.day);
        if (!dailyFlowRates.containsKey(date)) {
          dailyFlowRates[date] = [];
        }
        dailyFlowRates[date]!.add(record.flowRate);
      }

      // 转换为按时间排序的列表
      final trendData = dailyFlowRates.entries.map((entry) {
        final avgFlowRate = _calculateAverage(entry.value);
        return DailyFlowData(entry.key, avgFlowRate);
      }).toList()
        ..sort((a, b) => a.date.compareTo(b.date));

      // 获取总体统计 - 使用模拟数据
      final allRecords = _getMockCalculationRecords();
      final overallStats = {
        'total_records': allRecords.length,
        'avg_water_level': _calculateAverage(allRecords.map((r) => r.waterLevel).toList()),
        'avg_flow_rate': _calculateAverage(allRecords.map((r) => r.flowRate).toList()),
        'max_flow_rate': _findMax(allRecords.map((r) => r.flowRate).toList()),
        'min_flow_rate': _findMin(allRecords.map((r) => r.flowRate).toList()),
      };

      emit(StatisticsLoaded(
        yesterdayAvgFlowRate: yesterdayAvgFlowRate,
        yesterdayAvgWaterLevel: yesterdayAvgWaterLevel,
        trendData: trendData,
        yesterdayRecords: yesterdayRecords,
        overallStats: overallStats,
        totalRecords: allRecords.length,
      ));
    } catch (e) {
      emit(StatisticsError(message: '加载统计数据失败: $e'));
    }
  }

  // 辅助方法：计算平均值
  double _calculateAverage(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a + b) / values.length;
  }

  // 辅助方法：找最大值
  double _findMax(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a > b ? a : b);
  }

  // 辅助方法：找最小值
  double _findMin(List<double> values) {
    if (values.isEmpty) return 0.0;
    return values.reduce((a, b) => a < b ? a : b);
  }

  // 模拟数据方法
  List<CalculationRecord> _getMockCalculationRecords({
    DateTime? startDate,
    DateTime? endDate,
  }) {
    // 生成一些模拟数据
    final records = <CalculationRecord>[];
    final rivers = [
      {'name': '长江', 'code': 'CJ001'},
      {'name': '黄河', 'code': 'HH002'},
      {'name': '珠江', 'code': 'ZJ003'},
    ];

    final now = DateTime.now();

    // 生成最近30天的数据
    for (int i = 0; i < 30; i++) {
      final date = DateTime(now.year, now.month, now.day - i);

      // 跳过不在日期范围内的数据
      if (startDate != null && date.isBefore(startDate)) continue;
      if (endDate != null && date.isAfter(endDate)) continue;

      for (final river in rivers) {
        // 为每条河流生成一些随机但合理的数据
        final baseWaterLevel = 5.0 + (i % 10) * 0.5;
        final baseFlowRate = 500.0 + (i % 20) * 50.0;

        records.add(CalculationRecord(
          riverName: river['name']!,
          riverCode: river['code']!,
          waterLevel: baseWaterLevel + (river['code']!.hashCode % 100) / 100.0,
          flowRate: baseFlowRate + (river['code']!.hashCode % 1000) / 10.0,
          timestamp: date,
        ));
      }
    }

    return records;
  }
}