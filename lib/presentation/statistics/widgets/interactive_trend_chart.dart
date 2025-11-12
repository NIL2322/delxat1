import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class InteractiveTrendChart extends StatefulWidget {
  final List<dynamic> trendData;

  const InteractiveTrendChart({super.key, required this.trendData});

  @override
  State<InteractiveTrendChart> createState() => _InteractiveTrendChartState();
}

class _InteractiveTrendChartState extends State<InteractiveTrendChart> {

  @override
  Widget build(BuildContext context) {
    final sampledData = _sampleData(widget.trendData, 20);

    if (sampledData.isEmpty) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(
            child: Text('暂无趋势数据'),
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
              '📈 最近30天流量趋势',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 300,
              child: LineChart(
                LineChartData(
                  lineTouchData: LineTouchData(
                    enabled: true,
                  ),
                  gridData: const FlGridData(show: true),
                  titlesData: FlTitlesData(
                    show: true,
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (value, meta) {
                          if (value % (sampledData.length / 4).ceil() == 0) {
                            final dataPoint = sampledData[value.toInt()];
                            final date = _getDateFromDataPoint(dataPoint);
                            if (date != null) {
                              return Text(_formatDate(date));
                            }
                          }
                          return const Text('');
                        },
                      ),
                    ),
                    leftTitles: const AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                  minX: 0,
                  maxX: sampledData.length.toDouble() - 1,
                  minY: 0,
                  maxY: _calculateMaxY(sampledData),
                  lineBarsData: [
                    LineChartBarData(
                      spots: sampledData.asMap().entries.map((e) {
                        final flowRate = _getFlowRateFromDataPoint(e.value);
                        return FlSpot(e.key.toDouble(), flowRate);
                      }).toList(),
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: true,
                        color: Colors.blue.withOpacity(0.3),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            _buildChartInfo(sampledData),
          ],
        ),
      ),
    );
  }

  List<dynamic> _sampleData(List<dynamic> data, int maxPoints) {
    if (data.length <= maxPoints) return data;

    final sampled = <dynamic>[];
    final step = data.length / maxPoints;

    for (int i = 0; i < maxPoints; i++) {
      final index = (i * step).floor();
      if (index < data.length) {
        sampled.add(data[index]);
      }
    }

    return sampled;
  }

  double _calculateMaxY(List<dynamic> data) {
    if (data.isEmpty) return 100;

    double maxFlow = 0;
    for (final item in data) {
      final flowRate = _getFlowRateFromDataPoint(item);
      if (flowRate > maxFlow) {
        maxFlow = flowRate;
      }
    }
    return maxFlow * 1.2;
  }

  DateTime? _getDateFromDataPoint(dynamic dataPoint) {
    if (dataPoint is Map && dataPoint.containsKey('date')) {
      return dataPoint['date'] as DateTime?;
    } else if (dataPoint.date != null) {
      return dataPoint.date;
    }
    return null;
  }

  double _getFlowRateFromDataPoint(dynamic dataPoint) {
    if (dataPoint is Map && dataPoint.containsKey('flowRate')) {
      return (dataPoint['flowRate'] as num?)?.toDouble() ?? 0.0;
    } else if (dataPoint.flowRate != null) {
      return dataPoint.flowRate;
    }
    return 0.0;
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}';
  }

  Widget _buildChartInfo(List<dynamic> data) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '数据点数量: ${data.length}',
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        if (data.isNotEmpty)
          Text(
            '最新: ${_getFlowRateFromDataPoint(data.last).toStringAsFixed(2)} m³/s',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
      ],
    );
  }
}