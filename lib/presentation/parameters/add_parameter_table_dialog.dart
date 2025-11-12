import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../domain/entities/parameter_table.dart';
import 'cubit/parameters_cubit.dart';

class AddParameterTableDialog extends StatefulWidget {
  const AddParameterTableDialog({super.key});

  @override
  State<AddParameterTableDialog> createState() => _AddParameterTableDialogState();
}

class _AddParameterTableDialogState extends State<AddParameterTableDialog> {
  final _formKey = GlobalKey<FormState>();
  final _riverCodeController = TextEditingController();
  final _riverNameController = TextEditingController();
  DateTime _effectiveDate = DateTime.now();

  final List<ParameterPoint> _points = [];
  final _waterLevelController = TextEditingController();
  final _flowRateController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加参数表'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _riverCodeController,
                decoration: const InputDecoration(
                  labelText: '河道编号',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入河道编号';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _riverNameController,
                decoration: const InputDecoration(
                  labelText: '河道名称',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '请输入河道名称';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InkWell(
                onTap: () => _selectDate(context),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: '生效日期',
                    border: OutlineInputBorder(),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(DateFormat('yyyy-MM-dd').format(_effectiveDate)),
                      const Icon(Icons.calendar_today),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const Divider(),
              const Text(
                '参数点设置',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _waterLevelController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '水位(m)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _flowRateController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: '流量(m³/s)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    icon: const Icon(Icons.add),
                    onPressed: _addPoint,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_points.isNotEmpty) ...[
                const Text('参数点列表:'),
                const SizedBox(height: 8),
                ..._points.asMap().entries.map((entry) {
                  final index = entry.key;
                  final point = entry.value;
                  return ListTile(
                    leading: Text('${index + 1}'),
                    title: Text('水位: ${point.waterLevel} m'),
                    subtitle: Text('流量: ${point.flowRate} m³/s'),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _removePoint(index),
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('添加'),
        ),
      ],
    );
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _effectiveDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _effectiveDate) {
      setState(() {
        _effectiveDate = picked;
      });
    }
  }

  void _addPoint() {
    final waterLevel = double.tryParse(_waterLevelController.text);
    final flowRate = double.tryParse(_flowRateController.text);

    if (waterLevel != null && flowRate != null) {
      setState(() {
        _points.add(ParameterPoint(
          waterLevel: waterLevel,
          flowRate: flowRate,
        ));
        _points.sort((a, b) => a.waterLevel.compareTo(b.waterLevel));

        _waterLevelController.clear();
        _flowRateController.clear();
      });
    }
  }

  void _removePoint(int index) {
    setState(() {
      _points.removeAt(index);
    });
  }

  void _submit() {
    if (_formKey.currentState!.validate() && _points.isNotEmpty) {
      final table = ParameterTable(
        riverCode: _riverCodeController.text,
        riverName: _riverNameController.text,
        effectiveDate: _effectiveDate,
        points: _points,
      );

      print('🟡 AddParameterTableDialog: 开始添加参数表');

      // 现在使用正确的 Cubit 实例
      final cubit = context.read<ParametersCubit>();
      cubit.addParameterTable(table);

      print('🟡 AddParameterTableDialog: 参数表已提交');

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('参数表添加成功')),
      );

      Navigator.pop(context);
    } else if (_points.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请至少添加一个参数点')),
      );
    }
  }

  @override
  void dispose() {
    _riverCodeController.dispose();
    _riverNameController.dispose();
    _waterLevelController.dispose();
    _flowRateController.dispose();
    super.dispose();
  }
}