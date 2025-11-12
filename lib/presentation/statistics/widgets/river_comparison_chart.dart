import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class RiverComparisonChart extends StatefulWidget {
  final List<dynamic> records;

  const RiverComparisonChart({super.key, required this.records});

  @override
  State<RiverComparisonChart> createState() => _RiverComparisonChartState();
}

class _RiverComparisonChartState extends State<RiverComparisonChart> {
  final List<Color> _colors = [
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.red,
    Colors.teal,
  ];

  @override
  Widget build(BuildContext context) {
    final riverData = _calculateRiverData();

    if (riverData.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text('暂无河道对比数据'),
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📊 河道流量对比',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: _calculateMaxY(riverData.values.toList()),
                  barTouchData: BarTouchData(
                    enabled: true,
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          final riverName = riverData.keys.elementAt(value.toInt());
                          return Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              _abbreviateRiverName(riverName),
                              style: const TextStyle(fontSize: 10),
                              textAlign: TextAlign.center,
                            ),
                          );
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  gridData: const FlGridData(show: true),
                  borderData: FlBorderData(show: true),
                  barGroups: riverData.entries.map((entry) {
                    final index = riverData.keys.toList().indexOf(entry.key);
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: entry.value,
                          color: _colors[index % _colors.length],
                          width: 20,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _buildLegend(riverData.keys.toList()),
          ],
        ),
      ),
    );
  }

  Map<String, double> _calculateRiverData() {
    final riverMap = <String, List<double>>{};

    for (final record in widget.records) {
      final riverName = _getRiverNameFromRecord(record);
      final flowRate = _getFlowRateFromRecord(record);

      if (!riverMap.containsKey(riverName)) {
        riverMap[riverName] = [];
      }
      riverMap[riverName]!.add(flowRate);
    }

    final result = <String, double>{};
    for (final entry in riverMap.entries) {
      if (entry.value.isNotEmpty) {
        result[entry.key] = entry.value.reduce((a, b) => a + b) / entry.value.length;
      }
    }

    return result;
  }

  String _getRiverNameFromRecord(dynamic record) {
    if (record is Map && record.containsKey('riverName')) {
      return record['riverName'] as String;
    } else if (record.riverName != null) {
      return record.riverName;
    }
    return '未知河道';
  }

  double _getFlowRateFromRecord(dynamic record) {
    if (record is Map && record.containsKey('flowRate')) {
      return (record['flowRate'] as num?)?.toDouble() ?? 0.0;
    } else if (record.flowRate != null) {
      return record.flowRate;
    }
    return 0.0;
  }

  double _calculateMaxY(List<double> values) {
    if (values.isEmpty) return 100;
    return values.reduce((a, b) => a > b ? a : b) * 1.2;
  }

  String _abbreviateRiverName(String name) {
    if (name.length <= 6) return name;
    return '${name.substring(0, 6)}...';
  }

  Widget _buildLegend(List<String> riverNames) {
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: riverNames.asMap().entries.map((entry) {
        final index = entry.key;
        final name = entry.value;
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 16,
              height: 16,
              color: _colors[index % _colors.length],
            ),
            const SizedBox(width: 4),
            Text(
              name,
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }).toList(),
    );
  }
}