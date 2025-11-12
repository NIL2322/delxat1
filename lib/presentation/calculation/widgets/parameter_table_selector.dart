import 'package:flutter/material.dart';
import '../../../domain/entities/parameter_table.dart';

class ParameterTableSelector extends StatelessWidget {
  final List<ParameterTable> tables;
  final ParameterTable? selectedTable;
  final Function(ParameterTable) onTableSelected;

  const ParameterTableSelector({
    super.key,
    required this.tables,
    required this.selectedTable,
    required this.onTableSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择参数表',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<ParameterTable>(
              value: selectedTable,
              items: tables.map((table) {
                return DropdownMenuItem<ParameterTable>(
                  value: table,
                  child: Text('${table.riverName} (${table.riverCode})'),
                );
              }).toList(),
              onChanged: (table) {
                if (table != null) {
                  onTableSelected(table);
                }
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: '选择参数表',
              ),
            ),
          ],
        ),
      ),
    );
  }
}