import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/flow_measurement.dart';
import '../../domain/entities/velocity_formula.dart';
import '../../domain/entities/vertical_line.dart';
import '../../domain/entities/river_calculation.dart';
import '../flow_measurement/cubit/flow_measurement_cubit.dart';
import 'widgets/vertical_line_input.dart';
import 'widgets/flow_results_display.dart';
import 'widgets/formula_configuration_screen.dart';
import 'widgets/formula_selection_dialog.dart';
import 'widgets/export_info_dialog.dart'; // 新增导入
import '../../../domain/services/excel_export_service.dart';
import '../../../domain/services/calculation_service.dart';

class FlowMeasurementScreen extends StatelessWidget {
  const FlowMeasurementScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => FlowMeasurementCubit(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('流速仪流量测算'),
          actions: [
            BlocBuilder<FlowMeasurementCubit, FlowMeasurementState>(
              builder: (context, state) {
                return PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert),
                  onSelected: (value) {
                    if (value == 'formula_config') {
                      _navigateToFormulaConfig(context);
                    } else if (value == 'reset') {
                      context.read<FlowMeasurementCubit>().resetMeasurement();
                    } else if (value == 'export') {
                      _showExportDialog(context, state);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'formula_config',
                      child: ListTile(
                        leading: Icon(Icons.functions),
                        title: Text('公式配置'),
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'export',
                      child: ListTile(
                        leading: Icon(Icons.file_download),
                        title: Text('导出Excel'),
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'reset',
                      child: ListTile(
                        leading: Icon(Icons.refresh),
                        title: Text('重置测量'),
                      ),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
        body: const _FlowMeasurementContent(),
        floatingActionButton: const _AddVerticalLineButton(),
      ),
    );
  }

  void _navigateToFormulaConfig(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const FormulaConfigurationScreen(),
      ),
    );
  }

  void _showExportDialog(BuildContext context, FlowMeasurementState state) {
    if (state is! FlowMeasurementCalculated) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先完成流量计算再导出')),
      );
      return;
    }

    _showExportInfoDialog(context, state);
  }

  void _showExportInfoDialog(BuildContext context, FlowMeasurementState state) async {
    final result = await showDialog<ExportInfoResult>(
      context: context,
      builder: (context) => const ExportInfoDialog(
        initialChannelName: "肖塔",
        initialMeasurer: "艾比卜拉",
        initialCalculator: "艾比小拉",
      ),
    );

    if (result != null) {
      _performExport(context, result, state);
    }
  }

  void _performExport(BuildContext context, ExportInfoResult exportInfo, FlowMeasurementState state) async {
    try {
      if (state is! FlowMeasurementCalculated) {
        throw Exception('无效的计算状态');
      }

      // 获取公式变量
      final formulaVariables = CalculationService.getDefaultFormulaVariables(state.currentFormula);

      // 使用修复的计算方法重新计算（确保数据准确）
      final fixedResult = CalculationService.calculateVelocityFlowFixed(
        verticalLines: state.result.verticalLines,
        formulaVariables: formulaVariables,
        waterLevel: state.result.waterLevel,
      );

      final filePath = await ExcelExportService.exportVelocityFlowCalculation(
        channelName: exportInfo.channelName,
        verticalLines: state.result.verticalLines,
        formulaVariables: formulaVariables,
        waterLevel: state.result.waterLevel,
        calculationResult: fixedResult,
        measurer: exportInfo.measurer,
        calculator: exportInfo.calculator,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${exportInfo.channelName}渠道流量计算表导出成功'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: '查看文件',
            onPressed: () => ExcelExportService.openExcelFile(filePath),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('导出失败: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

class _FlowMeasurementContent extends StatelessWidget {
  const _FlowMeasurementContent({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlowMeasurementCubit, FlowMeasurementState>(
      builder: (context, state) {
        if (state is FlowMeasurementInitial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is FlowMeasurementError) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.error, color: Colors.red, size: 64),
                const SizedBox(height: 16),
                Text('错误: ${state.message}', style: TextStyle(fontSize: 16, color: Colors.red)),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context.read<FlowMeasurementCubit>().clearError(),
                  child: const Text('重新尝试'),
                ),
              ],
            ),
          );
        }

        if (state is FlowMeasurementLoaded || state is FlowMeasurementCalculated) {
          // 从不同状态中提取数据
          late final List<VerticalLine> verticalLines;
          late final VelocityFormula currentFormula;
          late final double waterLevel;

          if (state is FlowMeasurementLoaded) {
            verticalLines = state.verticalLines;
            currentFormula = state.currentFormula;
            waterLevel = state.waterLevel;
          } else {
            final calculatedState = state as FlowMeasurementCalculated;
            verticalLines = calculatedState.result.verticalLines;
            currentFormula = calculatedState.currentFormula;
            waterLevel = calculatedState.result.waterLevel;
          }

          return Column(
            children: [
              // 当前公式显示
              _CurrentFormulaCard(formula: currentFormula),

              // 水位输入
              _WaterLevelInput(waterLevel: waterLevel),

              // 垂线列表和结果 - 使用 Expanded 和 SingleChildScrollView 防止溢出
              Expanded(
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Column(
                    children: [
                      // 垂线列表
                      _VerticalLinesList(
                        verticalLines: verticalLines,
                        currentFormula: currentFormula,
                      ),

                      // 计算结果
                      if (state is FlowMeasurementCalculated)
                        Column(
                          children: [
                            const SizedBox(height: 8),
                            FlowResultsDisplay(result: state.result),
                            const SizedBox(height: 8),
                            // 添加导出按钮
                            _ExportButton(flowMeasurementState: state),
                            const SizedBox(height: 8),
                          ],
                        ),
                    ],
                  ),
                ),
              ),

              // 计算按钮 - 固定在底部
              _CalculateButton(
                hasData: verticalLines.length >= 2,
                currentFormula: currentFormula,
              ),
            ],
          );
        }

        return const Center(child: Text('未知状态'));
      },
    );
  }
}

class _CurrentFormulaCard extends StatelessWidget {
  final VelocityFormula formula;

  const _CurrentFormulaCard({Key? key, required this.formula}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: ListTile(
        leading: const Icon(Icons.functions),
        title: Text(formula.displayName),
        subtitle: Text('V = ${formula.formula}'),
        trailing: const Icon(Icons.arrow_forward),
        onTap: () {
          _showFormulaSelectionDialog(context);
        },
      ),
    );
  }

  void _showFormulaSelectionDialog(BuildContext context) {
    final cubit = context.read<FlowMeasurementCubit>();
    final state = cubit.state;

    VelocityFormula? currentFormula;

    if (state is FlowMeasurementLoaded) {
      currentFormula = state.currentFormula;
    } else if (state is FlowMeasurementCalculated) {
      currentFormula = state.currentFormula;
    }

    if (currentFormula != null) {
      showDialog(
        context: context,
        builder: (context) => FormulaSelectionDialog(
          currentFormula: currentFormula!,
          onFormulaSelected: (formula) {
            cubit.setCurrentFormula(formula);
          },
        ),
      );
    }
  }
}

class _WaterLevelInput extends StatelessWidget {
  final double waterLevel;

  const _WaterLevelInput({Key? key, required this.waterLevel}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Text('水位 (m):', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                initialValue: waterLevel.toStringAsFixed(2),
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                onChanged: (value) {
                  final level = double.tryParse(value) ?? 0.0;
                  context.read<FlowMeasurementCubit>().setWaterLevel(level);
                },
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  hintText: '输入水位值',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerticalLinesList extends StatelessWidget {
  final List<VerticalLine> verticalLines;
  final VelocityFormula currentFormula;

  const _VerticalLinesList({
    Key? key,
    required this.verticalLines,
    required this.currentFormula,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (verticalLines.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(32),
        child: const Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.analytics, size: 64, color: Colors.grey),
              SizedBox(height: 16),
              Text('暂无垂线数据', style: TextStyle(fontSize: 16, color: Colors.grey)),
              SizedBox(height: 8),
              Text('点击右下角按钮添加垂线测量数据',
                  style: TextStyle(fontSize: 14, color: Colors.grey),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              const Icon(Icons.list, size: 20),
              const SizedBox(width: 8),
              Text(
                '垂线测量数据 (${verticalLines.length}条)',
                style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ],
          ),
        ),
        ...verticalLines.asMap().entries.map((entry) {
          final index = entry.key;
          final line = entry.value;
          return _buildVerticalLineItem(context, line, index);
        }).toList(),
      ],
    );
  }

  Widget _buildVerticalLineItem(BuildContext context, VerticalLine line, int index) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: line.isDry ? Colors.grey : Colors.blue,
          child: Text(
            '${index + 1}',
            style: const TextStyle(color: Colors.white),
          ),
        ),
        title: Text('${line.lineNumber} - 起点距: ${line.startDistance.toStringAsFixed(2)} m'),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (line.isDry)
              const Text('无水区域', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold)),
            if (!line.isDry) ...[
              Text('水深: ${line.waterDepth.toStringAsFixed(2)} m'),
              if (line.pointVelocity > 0)
                Text('流速: ${line.pointVelocity.toStringAsFixed(3)} m/s'),
              if (line.velocityData != null)
                Text('转数: ${line.velocityData!.totalRevolutions} · 历时: ${line.velocityData!.totalTime}s'),
            ],
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => context.read<FlowMeasurementCubit>().removeVerticalLine(index),
        ),
        onTap: () => _editVerticalLine(context, line, index),
      ),
    );
  }

  void _editVerticalLine(BuildContext context, VerticalLine line, int index) {
    final cubit = context.read<FlowMeasurementCubit>();

    showDialog(
      context: context,
      builder: (context) => VerticalLineInput(
        initialData: line,
        currentFormula: currentFormula,
        onSave: (updatedLine) => cubit.updateVerticalLine(index, updatedLine),
        onCancel: () => Navigator.pop(context),
      ),
    );
  }
}

class _AddVerticalLineButton extends StatelessWidget {
  const _AddVerticalLineButton({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FlowMeasurementCubit, FlowMeasurementState>(
      builder: (context, state) {
        VelocityFormula? currentFormula;

        if (state is FlowMeasurementLoaded) {
          currentFormula = state.currentFormula;
        } else if (state is FlowMeasurementCalculated) {
          currentFormula = state.currentFormula;
        } else {
          return const SizedBox();
        }

        return FloatingActionButton(
          onPressed: () => _addVerticalLine(context, currentFormula!),
          child: const Icon(Icons.add),
          tooltip: '添加垂线',
        );
      },
    );
  }

  void _addVerticalLine(BuildContext context, VelocityFormula formula) {
    final cubit = context.read<FlowMeasurementCubit>();
    showDialog(
      context: context,
      builder: (context) => VerticalLineInput(
        currentFormula: formula,
        onSave: cubit.addVerticalLine,
        onCancel: () => Navigator.pop(context),
      ),
    );
  }
}

class _CalculateButton extends StatelessWidget {
  final bool hasData;
  final VelocityFormula currentFormula;

  const _CalculateButton({
    Key? key,
    required this.hasData,
    required this.currentFormula,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 4,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: ElevatedButton(
              onPressed: hasData ? () => context.read<FlowMeasurementCubit>().calculateFlow() : null,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor: hasData ? Colors.blue : Colors.grey,
              ),
              child: Text(
                '计算流量 (${currentFormula.displayName})',
                style: const TextStyle(fontSize: 16, color: Colors.white),
                textAlign: TextAlign.center,
              ),
            ),
          ),
          const SizedBox(width: 12),
          ElevatedButton(
            onPressed: () => context.read<FlowMeasurementCubit>().resetMeasurement(),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.grey,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: const Text('重置', style: TextStyle(fontSize: 16, color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

class _ExportButton extends StatelessWidget {
  final FlowMeasurementState flowMeasurementState;

  const _ExportButton({Key? key, required this.flowMeasurementState}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: ElevatedButton.icon(
        onPressed: () => _showExportDialog(context),
        icon: const Icon(Icons.file_download),
        label: const Text('导出Excel报告'),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.green,
          minimumSize: const Size(double.infinity, 50),
        ),
      ),
    );
  }

  void _showExportDialog(BuildContext context) {
    _showExportInfoDialog(context, flowMeasurementState);
  }

  void _showExportInfoDialog(BuildContext context, FlowMeasurementState state) async {
    final result = await showDialog<ExportInfoResult>(
      context: context,
      builder: (context) => const ExportInfoDialog(
        initialChannelName: "肖塔",
        initialMeasurer: "艾比卜拉",
        initialCalculator: "艾比卜拉",
      ),
    );

    if (result != null) {
      _performExport(context, result, state);
    }
  }

  void _performExport(BuildContext context, ExportInfoResult exportInfo, FlowMeasurementState state) async {
    try {
      if (state is! FlowMeasurementCalculated) {
        throw Exception('无效的计算状态');
      }

      // 获取公式变量
      final formulaVariables = CalculationService.getDefaultFormulaVariables(state.currentFormula);

      // 使用修复的计算方法重新计算（确保数据准确）
      final fixedResult = CalculationService.calculateVelocityFlowFixed(
        verticalLines: state.result.verticalLines,
        formulaVariables: formulaVariables,
        waterLevel: state.result.waterLevel,
      );

      final filePath = await ExcelExportService.exportVelocityFlowCalculation(
        channelName: exportInfo.channelName,
        verticalLines: state.result.verticalLines,
        formulaVariables: formulaVariables,
        waterLevel: state.result.waterLevel,
        calculationResult: fixedResult,
        measurer: exportInfo.measurer,
        calculator: exportInfo.calculator,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${exportInfo.channelName}渠道流量计算表导出成功'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: '查看文件',
            onPressed: () => ExcelExportService.openExcelFile(filePath),
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('导出失败: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}