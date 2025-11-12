// add_river_dialog.dart
import 'package:flutter/material.dart';
import '../../../domain/entities/parameter_table.dart';

class AddRiverDialog extends StatefulWidget {
  final List<ParameterTable> parameterTables;
  final Function(ParameterTable, double) onAdd;

  const AddRiverDialog({
    super.key,
    required this.parameterTables,
    required this.onAdd,
  });

  @override
  State<AddRiverDialog> createState() => _AddRiverDialogState();
}

class _AddRiverDialogState extends State<AddRiverDialog> {
  ParameterTable? _selectedTable;
  final _waterLevelController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加河道计算'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          DropdownButtonFormField<ParameterTable>(
            value: _selectedTable,
            items: widget.parameterTables.map((table) {
              return DropdownMenuItem<ParameterTable>(
                value: table,
                child: Text('${table.riverName} (${table.riverCode})'),
              );
            }).toList(),
            onChanged: (table) {
              setState(() {
                _selectedTable = table;
              });
            },
            decoration: const InputDecoration(
              labelText: '选择参数表',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _waterLevelController,
            decoration: const InputDecoration(
              labelText: '水位 (m)',
              border: OutlineInputBorder(),
            ),
            keyboardType: TextInputType.numberWithOptions(decimal: true),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: _selectedTable != null && _waterLevelController.text.isNotEmpty
              ? () {
            final waterLevel = double.tryParse(_waterLevelController.text);
            if (waterLevel != null && _selectedTable != null) {
              widget.onAdd(_selectedTable!, waterLevel);
              Navigator.of(context).pop();
            }
          }
              : null,
          child: const Text('添加'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _waterLevelController.dispose();
    super.dispose();
  }
}