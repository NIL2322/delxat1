import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'cubit/statistics_cubit.dart';
import 'widgets/interactive_trend_chart.dart';
import 'widgets/river_comparison_chart.dart';

class StatisticsScreen extends StatelessWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('统计分析'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<StatisticsCubit>().loadStatistics();
            },
          ),
        ],
      ),
      body: BlocConsumer<StatisticsCubit, StatisticsState>(
        listener: (context, state) {
          if (state is StatisticsError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
                duration: const Duration(seconds: 3),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is StatisticsInitial || state is StatisticsLoading) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('正在加载统计数据...'),
                ],
              ),
            );
          }

          if (state is StatisticsLoaded) {
            return RefreshIndicator(
              onRefresh: () async {
                context.read<StatisticsCubit>().loadStatistics();
              },
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 昨日数据卡片
                    _buildYesterdayDataCard(state),
                    const SizedBox(height: 20),

                    // 总体统计
                    _buildOverallStatsCard(state),
                    const SizedBox(height: 20),

                    // 趋势图表
                    if (state.trendData.isNotEmpty)
                      InteractiveTrendChart(trendData: state.trendData),

                    const SizedBox(height: 20),

                    // 河道对比图
                    if (state.yesterdayRecords.isNotEmpty)
                      RiverComparisonChart(records: state.yesterdayRecords),

                    const SizedBox(height: 20),

                    // 数据质量信息
                    _buildDataQualityInfo(state),
                  ],
                ),
              ),
            );
          }

          if (state is StatisticsError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(
                    state.message,
                    style: const TextStyle(fontSize: 16),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      context.read<StatisticsCubit>().loadStatistics();
                    },
                    child: const Text('重试'),
                  ),
                ],
              ),
            );
          }

          return const Center(child: Text('未知状态'));
        },
      ),
    );
  }

  Widget _buildYesterdayDataCard(StatisticsLoaded state) {
    final hasYesterdayData = state.yesterdayAvgFlowRate != null &&
        state.yesterdayAvgWaterLevel != null;

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 昨日数据汇总',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            if (hasYesterdayData)
              Column(
                children: [
                  _buildStatRow('平均流量', '${state.yesterdayAvgFlowRate!.toStringAsFixed(2)} m³/s'),
                  _buildStatRow('平均水位', '${state.yesterdayAvgWaterLevel!.toStringAsFixed(2)} m'),
                  _buildStatRow('记录数量', '${state.yesterdayRecords.length} 条'),
                ],
              )
            else
              const Center(
                child: Column(
                  children: [
                    Icon(Icons.data_array, size: 48, color: Colors.grey),
                    SizedBox(height: 8),
                    Text('昨日无数据记录'),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverallStatsCard(StatisticsLoaded state) {
    final stats = state.overallStats;
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📈 总体统计',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            _buildStatRow('总记录数', '${state.totalRecords} 条'),
            if (stats['avg_water_level'] != null)
              _buildStatRow('平均水位', '${(stats['avg_water_level'] as double).toStringAsFixed(2)} m'),
            if (stats['avg_flow_rate'] != null)
              _buildStatRow('平均流量', '${(stats['avg_flow_rate'] as double).toStringAsFixed(2)} m³/s'),
            if (stats['max_flow_rate'] != null)
              _buildStatRow('最大流量', '${(stats['max_flow_rate'] as double).toStringAsFixed(2)} m³/s'),
            if (stats['min_flow_rate'] != null)
              _buildStatRow('最小流量', '${(stats['min_flow_rate'] as double).toStringAsFixed(2)} m³/s'),
          ],
        ),
      ),
    );
  }

  Widget _buildDataQualityInfo(StatisticsLoaded state) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '数据质量信息',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildDataQualityRow('数据更新时间', _getCurrentTime()),
            _buildDataQualityRow('趋势数据点数', '${state.trendData.length}'),
            _buildDataQualityRow('昨日记录数', '${state.yesterdayRecords.length}'),
            _buildDataQualityRow('总记录数', '${state.totalRecords}'),
          ],
        ),
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 16)),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildDataQualityRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  String _getCurrentTime() {
    return DateFormat('HH:mm:ss').format(DateTime.now());
  }
}