import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/entities/river_calculation.dart';
import '../cubit/calculation_cubit.dart';

class RiverCalculationItem extends StatelessWidget {
  final RiverCalculation river;

  const RiverCalculationItem({super.key, required this.river});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          // 头部 - 河道信息和操作
          ListTile(
            leading: Icon(Icons.water, color: Colors.blue), // 这里不能使用const，因为Colors.blue是常量，但整个ListTile不是常量
            title: Text(
              river.parameterTable.riverName,
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            subtitle: Text('编码: ${river.parameterTable.riverCode}'),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${river.flowRate.toStringAsFixed(2)} m³/s',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.blue,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    river.isExpanded ? Icons.expand_less : Icons.expand_more,
                  ),
                  onPressed: () {
                    context.read<CalculationCubit>().toggleRiverExpansion(river.id);
                  },
                ),
              ],
            ),
          ),
          // 可展开的详情
          if (river.isExpanded) _buildExpandedContent(context),
        ],
      ),
    );
  }

  Widget _buildExpandedContent(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16.0),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: '水位 (m)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  controller: TextEditingController(text: river.waterLevel.toStringAsFixed(2)),
                  onChanged: (value) {
                    final waterLevel = double.tryParse(value);
                    if (waterLevel != null) {
                      context.read<CalculationCubit>().updateRiverWaterLevel(river.id, waterLevel);
                    }
                  },
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    labelText: '流量 (m³/s)',
                    border: OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[100], // 这里使用了非常量，所以不能使用const
                  ),
                  controller: TextEditingController(text: river.flowRate.toStringAsFixed(2)),
                  readOnly: true,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: Icon(Icons.delete, color: Colors.red),
              onPressed: () {
                context.read<CalculationCubit>().removeRiverCalculation(river.id);
              },
            ),
          ),
        ],
      ),
    );
  }
}