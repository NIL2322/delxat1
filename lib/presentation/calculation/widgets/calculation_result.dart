import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/river_calculation.dart';
import '../cubit/calculation_cubit.dart';

class CalculationResult extends StatelessWidget {
  final List<RiverCalculation> riverCalculations;
  final double totalFlowRate;

  const CalculationResult({
    super.key,
    required this.riverCalculations,
    required this.totalFlowRate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      color: Colors.blue[50],
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  '计算结果汇总',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                // 添加导出按钮
                ElevatedButton.icon(
                  onPressed: () => _showExportDialog(context),
                  icon: const Icon(Icons.file_download, size: 18),
                  label: const Text('导出Excel'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildResultRow('计算河道数量', '${riverCalculations.length} 条'),
            _buildResultRow('总流量', '${totalFlowRate.toStringAsFixed(3)} m³/s'),
            const SizedBox(height: 8),
            ...riverCalculations.map((river) => _buildRiverResult(river)).toList(),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[100],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info, color: Colors.blue[800]),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '点击导出按钮可将计算结果保存为Excel文件',
                      style: TextStyle(
                        color: Colors.blue[800],
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildRiverResult(RiverCalculation river) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 2),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              river.parameterTable.riverName,
              style: const TextStyle(fontSize: 12),
            ),
          ),
          Text(
            '${river.flowRate.toStringAsFixed(3)} m³/s',
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // 显示导出对话框
  void _showExportDialog(BuildContext context) {
    String stationName = '蒙卡提'; // 默认值，可更改

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('导出Excel'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('请输入站点名称：'),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: '站点名称',
                border: OutlineInputBorder(),
                hintText: '例如：蒙卡提',
              ),
              onChanged: (value) => stationName = value,
            ),
            const SizedBox(height: 8),
            Text(
              '将导出 ${riverCalculations.length} 条河道计算结果',
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _exportToExcel(context, stationName);
            },
            child: const Text('导出'),
          ),
        ],
      ),
    );
  }

  // 导出到Excel
  void _exportToExcel(BuildContext context, String stationName) {
    final cubit = context.read<CalculationCubit>();
    cubit.exportToExcel(stationName: stationName);

    // 显示导出提示
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('正在导出 $stationName 的测算数据...'),
        duration: const Duration(seconds: 2),
      ),
    );
  }
}