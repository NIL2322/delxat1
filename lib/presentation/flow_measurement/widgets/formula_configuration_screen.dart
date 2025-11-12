// lib/presentation/flow_measurement/widgets/formula_configuration_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../domain/entities/velocity_formula.dart';
import '../../../../domain/services/calculation_service.dart';
import '../../../domain/formula_library.dart';
import '../cubit/flow_measurement_cubit.dart';

class FormulaConfigurationScreen extends StatefulWidget {
  const FormulaConfigurationScreen({Key? key}) : super(key: key);

  @override
  _FormulaConfigurationScreenState createState() => _FormulaConfigurationScreenState();
}

class _FormulaConfigurationScreenState extends State<FormulaConfigurationScreen> {
  late VelocityFormula _currentFormula;
  late Map<String, double> _currentVariables;
  final TextEditingController _testRevolutionsController = TextEditingController(text: '300');
  final TextEditingController _testTimeController = TextEditingController(text: '100');
  double? _testResult;

  // 简化的自定义公式控制器
  final TextEditingController _customNameController = TextEditingController();
  final TextEditingController _customAController = TextEditingController(text: '0.2');
  final TextEditingController _customBController = TextEditingController(text: '0.01');

  List<VelocityFormula> _allFormulas = [];

  @override
  void initState() {
    super.initState();
    _loadFormulas();
  }

  Future<void> _loadFormulas() async {
    final formulas = await FormulaLibrary.getAllFormulas();
    final state = context.read<FlowMeasurementCubit>().state;

    setState(() {
      _allFormulas = formulas;

      if (state is FlowMeasurementLoaded) {
        _currentFormula = state.currentFormula;
        _currentVariables = Map.from(state.formulaVariables);
      } else if (state is FlowMeasurementCalculated) {
        _currentFormula = state.currentFormula;
        _currentVariables = Map.from(state.formulaVariables);
      } else {
        _currentFormula = formulas.first;
        _currentVariables = _getDefaultVariables(_currentFormula);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('流速计算公式配置'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _showAddCustomFormulaDialog,
            tooltip: '添加自定义公式',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveConfiguration,
            tooltip: '保存配置',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFormulaSelection(),
            const SizedBox(height: 24),
            _buildCurrentFormulaInfo(),
            const SizedBox(height: 24),
            _buildVariablesConfiguration(),
            const SizedBox(height: 24),
            _buildFormulaTest(),
          ],
        ),
      ),
    );
  }

  Widget _buildFormulaSelection() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '选择计算公式',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._allFormulas.map((formula) {
              final isCustom = formula.id.startsWith('custom_');
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4),
                color: formula.id == _currentFormula.id
                    ? Colors.blue.withOpacity(0.1)
                    : null,
                child: ListTile(
                  leading: Radio<VelocityFormula>(
                    value: formula,
                    groupValue: _currentFormula,
                    onChanged: (value) {
                      setState(() {
                        _currentFormula = value!;
                        _currentVariables = _getDefaultVariables(value);
                        _testResult = null;
                      });
                    },
                  ),
                  title: Row(
                    children: [
                      Text(formula.displayName),
                      if (isCustom) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: Colors.green,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: const Text(
                            '自定义',
                            style: TextStyle(color: Colors.white, fontSize: 10),
                          ),
                        ),
                      ],
                    ],
                  ),
                  subtitle: Text(formula.description),
                  trailing: isCustom
                      ? IconButton(
                    icon: const Icon(Icons.delete, size: 20),
                    onPressed: () => _deleteCustomFormula(formula),
                    tooltip: '删除自定义公式',
                  )
                      : const Icon(Icons.arrow_forward),
                  onTap: () {
                    setState(() {
                      _currentFormula = formula;
                      _currentVariables = _getDefaultVariables(formula);
                      _testResult = null;
                    });
                  },
                ),
              );
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildCurrentFormulaInfo() {
    final isCustom = _currentFormula.id.startsWith('custom_');
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text(
                  '当前公式详情',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                if (isCustom) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green,
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: const Text(
                      '自定义公式',
                      style: TextStyle(color: Colors.white, fontSize: 10),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 12),
            Text('公式名称: ${_currentFormula.displayName}'),
            const SizedBox(height: 8),
            Text('公式表达式: V = ${_currentFormula.formula}'),
            const SizedBox(height: 8),
            Text('公式描述: ${_currentFormula.description}'),
          ],
        ),
      ),
    );
  }

  Widget _buildVariablesConfiguration() {
    if (_currentFormula.variables.isEmpty) {
      return Card(
        child: const Padding(
          padding: EdgeInsets.all(16),
          child: Text('该公式没有可配置的参数'),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '公式参数配置',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            ..._currentFormula.variables.map((variable) {
              return _buildVariableField(variable);
            }).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildVariableField(FormulaVariable variable) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${variable.name} (${variable.symbol})'),
          const SizedBox(height: 4),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  initialValue: _currentVariables[variable.symbol]?.toString() ?? variable.defaultValue.toString(),
                  keyboardType: TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: '值',
                    suffixText: variable.unit,
                    border: const OutlineInputBorder(),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (value) {
                    final doubleValue = double.tryParse(value) ?? variable.defaultValue;
                    setState(() {
                      _currentVariables[variable.symbol] = doubleValue;
                      _testResult = null;
                    });
                  },
                ),
              ),
              const SizedBox(width: 12),
              IconButton(
                icon: const Icon(Icons.restore),
                onPressed: () {
                  setState(() {
                    _currentVariables[variable.symbol] = variable.defaultValue;
                    _testResult = null;
                  });
                },
                tooltip: '恢复默认值',
              ),
            ],
          ),
          if (variable.description.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(
              variable.description,
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildFormulaTest() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '公式测试',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('输入测试数据来验证公式计算：'),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _testRevolutionsController,
                    decoration: const InputDecoration(
                      labelText: '总转数 (N)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _testTimeController,
                    decoration: const InputDecoration(
                      labelText: '总历时 (T)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_testResult != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.green[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.green),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green),
                    const SizedBox(width: 8),
                    Text(
                      '计算结果: ${_testResult!.toStringAsFixed(4)} m/s',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
            ],
            Row(
              children: [
                ElevatedButton(
                  onPressed: _testFormula,
                  child: const Text('测试计算'),
                ),
                const SizedBox(width: 12),
                ElevatedButton(
                  onPressed: _resetTest,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.grey,
                  ),
                  child: const Text('重置测试'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _testFormula() {
    final revolutions = int.tryParse(_testRevolutionsController.text) ?? 0;
    final time = double.tryParse(_testTimeController.text) ?? 1.0;

    if (revolutions > 0 && time > 0) {
      try {
        final result = CalculationService.testFormulaCalculation(
          formula: _currentFormula,
          variables: _currentVariables,
          testRevolutions: revolutions,
          testTime: time,
        );
        setState(() {
          _testResult = result;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('测试计算失败: $e')),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入有效的测试数据')),
      );
    }
  }

  void _resetTest() {
    _testRevolutionsController.text = '300';
    _testTimeController.text = '100';
    setState(() {
      _testResult = null;
    });
  }

  void _saveConfiguration() {
    context.read<FlowMeasurementCubit>().setCurrentFormula(_currentFormula);
    context.read<FlowMeasurementCubit>().updateFormulaVariables(_currentVariables);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('公式配置已保存')),
    );

    Navigator.pop(context);
  }

  // 简化的添加自定义公式对话框
  void _showAddCustomFormulaDialog() {
    _customNameController.clear();
    _customAController.text = '0.2';
    _customBController.text = '0.01';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('添加自定义公式'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _customNameController,
              decoration: const InputDecoration(
                labelText: '公式名称',
                hintText: '例如: 我的流速公式',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customAController,
              decoration: const InputDecoration(
                labelText: '系数 a',
                hintText: '例如: 0.2',
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _customBController,
              decoration: const InputDecoration(
                labelText: '常数 b',
                hintText: '例如: 0.01',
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
            onPressed: _addCustomFormula,
            child: const Text('创建'),
          ),
        ],
      ),
    );
  }

  void _addCustomFormula() async {
    final name = _customNameController.text.trim();
    final a = double.tryParse(_customAController.text) ?? 0.2;
    final b = double.tryParse(_customBController.text) ?? 0.01;

    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请输入公式名称')),
      );
      return;
    }

    try {
      final customFormula = FormulaLibrary.createCustomFormula(
        displayName: name,
        a: a,
        b: b,
      );

      await FormulaLibrary.saveCustomFormula(customFormula);

      // 重新加载公式列表
      await _loadFormulas();

      // 自动选择新创建的自定义公式
      setState(() {
        _currentFormula = customFormula;
        _currentVariables = _getDefaultVariables(customFormula);
      });

      Navigator.of(context).pop(); // 关闭对话框

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('自定义公式创建成功')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('创建自定义公式失败: $e')),
      );
    }
  }

  void _deleteCustomFormula(VelocityFormula formula) {
    if (!formula.id.startsWith('custom_')) return;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('删除自定义公式'),
        content: Text('确定要删除自定义公式 "${formula.displayName}" 吗？此操作不可恢复。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await FormulaLibrary.deleteCustomFormula(formula.id);

                // 重新加载公式列表
                await _loadFormulas();

                // 如果删除的是当前选中的公式，则切换到第一个公式
                if (_currentFormula.id == formula.id) {
                  final formulas = await FormulaLibrary.getAllFormulas();
                  setState(() {
                    _currentFormula = formulas.first;
                    _currentVariables = _getDefaultVariables(formulas.first);
                  });
                }

                Navigator.of(context).pop(); // 关闭对话框

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('自定义公式删除成功')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('删除自定义公式失败: $e')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }

  Map<String, double> _getDefaultVariables(VelocityFormula formula) {
    final variables = <String, double>{};
    for (final variable in formula.variables) {
      variables[variable.symbol] = variable.defaultValue;
    }
    return variables;
  }

  @override
  void dispose() {
    _testRevolutionsController.dispose();
    _testTimeController.dispose();
    _customNameController.dispose();
    _customAController.dispose();
    _customBController.dispose();
    super.dispose();
  }
}