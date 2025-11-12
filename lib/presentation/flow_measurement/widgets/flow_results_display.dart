import 'package:flutter/material.dart';
import '../../../domain/entities/flow_measurement.dart';
import '../../../domain/entities/vertical_line.dart';

class FlowResultsDisplay extends StatelessWidget {
  final FlowMeasurement result;

  const FlowResultsDisplay({Key? key, required this.result}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '流量计算结果',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // 使用约束和滚动防止溢出
            ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.4, // 限制最大高度
              ),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    _buildResultRow('断面流量', result.totalFlow.toStringAsFixed(3), 'm³/s'),
                    _buildResultRow('水道断面面积', result.crossSectionArea.toStringAsFixed(2), 'm²'),
                    _buildResultRow('平均流速', result.averageVelocity.toStringAsFixed(3), 'm/s'),
                    _buildResultRow('水面宽', _calculateWaterWidth(result.verticalLines).toStringAsFixed(2), 'm'),
                    _buildResultRow('平均水深', _calculateAverageDepth(result.verticalLines).toStringAsFixed(2), 'm'),
                    _buildResultRow('最大水深', _calculateMaxDepth(result.verticalLines).toStringAsFixed(2), 'm'),
                    _buildResultRow('最大流速', result.maxVelocity.toStringAsFixed(3), 'm/s'),
                    _buildResultRow('水位', result.waterLevel.toStringAsFixed(2), 'm'),
                    _buildResultRow('测量时间', '${_formatTime(result.startTime)} - ${_formatTime(result.endTime)}'),
                    _buildResultRow('使用公式', result.currentFormula.displayName),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, [String unit = '']) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              unit.isEmpty ? value : '$value $unit',
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w400),
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(DateTime dateTime) {
    return '${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  double _calculateWaterWidth(List<VerticalLine> lines) {
    if (lines.length < 2) return 0.0;
    return lines.last.startDistance - lines.first.startDistance;
  }

  double _calculateAverageDepth(List<VerticalLine> lines) {
    if (lines.isEmpty) return 0.0;
    final validLines = lines.where((line) => line.waterDepth > 0).toList();
    if (validLines.isEmpty) return 0.0;
    final totalDepth = validLines.map((line) => line.waterDepth).reduce((a, b) => a + b);
    return totalDepth / validLines.length;
  }

  double _calculateMaxDepth(List<VerticalLine> lines) {
    if (lines.isEmpty) return 0.0;
    return lines.map((line) => line.waterDepth).reduce((a, b) => a > b ? a : b);
  }
}