// calculation_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../parameters/cubit/parameters_cubit.dart';
import 'cubit/calculation_cubit.dart';
import 'widgets/total_flow_card.dart';
import 'widgets/river_calculation_item.dart';
import 'widgets/add_river_dialog.dart';

class CalculationScreen extends StatelessWidget {
  const CalculationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ParametersCubit, ParametersState>(
      listener: (context, parametersState) {
        // 当参数表发生变化时，重新加载计算页面中的参数表
        if (parametersState is ParametersLoaded) {
          print('🟡 CalculationScreen: 检测到参数表更新，重新加载');
          context.read<CalculationCubit>().loadParameterTables();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('多河道流量计算'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
          actions: [
            // 清空所有计算
            BlocBuilder<CalculationCubit, CalculationState>(
              builder: (context, state) {
                if (state is CalculationLoaded && state.riverCalculations.isNotEmpty) {
                  return IconButton(
                    icon: const Icon(Icons.clear_all),
                    onPressed: () {
                      _showClearConfirmationDialog(context);
                    },
                    tooltip: '清空所有计算',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            // 保存所有记录
            BlocBuilder<CalculationCubit, CalculationState>(
              builder: (context, state) {
                if (state is CalculationLoaded && state.riverCalculations.isNotEmpty) {
                  return IconButton(
                    icon: const Icon(Icons.save),
                    onPressed: () {
                      context.read<CalculationCubit>().saveAllCalculations();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('所有计算记录已保存')),
                      );
                    },
                    tooltip: '保存所有记录',
                  );
                }
                return const SizedBox.shrink();
              },
            ),
            // 添加刷新参数表按钮
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: () {
                context.read<CalculationCubit>().loadParameterTables();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('刷新参数表')),
                );
              },
              tooltip: '刷新参数表',
            ),
          ],
        ),
        body: BlocConsumer<CalculationCubit, CalculationState>(
          listener: (context, state) {
            if (state is CalculationError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(state.message)),
              );
            }
          },
          builder: (context, state) {
            if (state is CalculationInitial) {
              return _buildInitialState(context);
            }

            if (state is CalculationLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is CalculationLoaded) {
              return _buildLoadedState(context, state);
            }

            if (state is CalculationError) {
              return _buildErrorState(context, state);
            }

            return const Center(child: Text('未知状态'));
          },
        ),
        floatingActionButton: BlocBuilder<CalculationCubit, CalculationState>(
          builder: (context, state) {
            if (state is CalculationLoaded) {
              return FloatingActionButton(
                onPressed: () => _showAddRiverDialog(context, state),
                child: const Icon(Icons.add),
                tooltip: '添加河道计算',
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }

  Widget _buildInitialState(BuildContext context) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CalculationCubit>().loadParameterTables();
    });

    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(),
          SizedBox(height: 16),
          Text('正在加载参数表...'),
        ],
      ),
    );
  }

  Widget _buildLoadedState(BuildContext context, CalculationLoaded state) {
    // 添加调试信息
    print('🟢 CalculationScreen: 显示 ${state.parameterTables.length} 个参数表');
    for (var table in state.parameterTables) {
      print('  - ${table.riverName} (${table.riverCode})');
    }

    return Column(
      children: [
        // 总流量显示
        TotalFlowCard(totalFlow: state.totalFlowRate),

        // 河道计算列表
        if (state.riverCalculations.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                const Text(
                  '河道计算列表',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text('${state.riverCalculations.length} 个'),
                  backgroundColor: Colors.blue[100],
                ),
                const Spacer(),
                // 显示参数表数量
                Chip(
                  label: Text('${state.parameterTables.length} 个参数表'),
                  backgroundColor: Colors.green[100],
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: state.riverCalculations.length,
              itemBuilder: (context, index) {
                return RiverCalculationItem(
                  river: state.riverCalculations[index],
                );
              },
            ),
          ),
        ] else ...[
          // 空状态
          Expanded(
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.water_damage, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  const Text(
                    '暂无河道计算',
                    style: TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                  const Text(
                    '点击下方 + 按钮添加河道计算',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  // 显示当前可用的参数表数量
                  BlocBuilder<CalculationCubit, CalculationState>(
                    builder: (context, state) {
                      if (state is CalculationLoaded) {
                        return Text(
                          '当前有 ${state.parameterTables.length} 个参数表可用',
                          style: const TextStyle(fontSize: 12, color: Colors.green),
                        );
                      }
                      return const SizedBox();
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildErrorState(BuildContext context, CalculationError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, color: Colors.red, size: 64),
          const SizedBox(height: 16),
          const Text(
            '加载失败',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text(state.message, textAlign: TextAlign.center),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              context.read<CalculationCubit>().loadParameterTables();
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  void _showAddRiverDialog(BuildContext context, CalculationLoaded state) {
    if (state.parameterTables.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('暂无可用参数表')),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AddRiverDialog(
        parameterTables: state.parameterTables,
        onAdd: (table, waterLevel) {
          context.read<CalculationCubit>().addRiverCalculation(table, waterLevel);
        },
      ),
    );
  }

  void _showClearConfirmationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认清空'),
        content: const Text('确定要清空所有河道计算吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<CalculationCubit>().clearAllCalculations();
              Navigator.of(context).pop();
            },
            child: const Text('清空', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}