import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'cubit/parameters_cubit.dart';
import 'add_parameter_table_dialog.dart';
import '../../injection_container.dart' as di;
import '../../domain/services/file_service.dart';
import '../../presentation/auth/cubit/auth_cubit.dart';
import '../../presentation/auth/login_dialog.dart';
import '../../domain/entities/parameter_table.dart';

class ParametersScreen extends StatelessWidget {
  const ParametersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthCubit, AuthState>(
      listener: (context, state) {
        // 认证状态变化监听
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('参数管理'),
          actions: [
            BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState is AuthAuthenticated) {
                  return Row(
                    children: [
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'export') {
                            _exportParameterTables(context);
                          } else if (value == 'import') {
                            _importParameterTables(context);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'export',
                            child: Row(
                              children: [
                                Icon(Icons.upload),
                                SizedBox(width: 8),
                                Text('导出参数表'),
                              ],
                            ),
                          ),
                          const PopupMenuItem(
                            value: 'import',
                            child: Row(
                              children: [
                                Icon(Icons.download),
                                SizedBox(width: 8),
                                Text('导入参数表'),
                              ],
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: const Icon(Icons.add),
                        onPressed: () {
                          _showAddParameterDialog(context);
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout),
                        onPressed: () {
                          context.read<AuthCubit>().logout();
                        },
                      ),
                    ],
                  );
                } else {
                  return IconButton(
                    icon: const Icon(Icons.login),
                    onPressed: () {
                      _showLoginDialog(context);
                    },
                  );
                }
              },
            ),
          ],
        ),
        // 直接在这里使用 BlocConsumer，不通过 _buildBody 方法
        body: BlocConsumer<ParametersCubit, ParametersState>(
          listener: (context, state) {
            print('🟡 ParametersScreen: 状态变化 - ${state.runtimeType}');
            if (state is ParametersError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.message),
                  backgroundColor: Colors.red,
                ),
              );
            }
          },
          builder: (context, state) {
            print('🟡 ParametersScreen: 构建UI - ${state.runtimeType}');

            if (state is ParametersInitial || state is ParametersLoading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (state is ParametersLoaded) {
              final tables = state.tables;
              print('🟢 ParametersScreen: 显示 ${tables.length} 个参数表');

              if (tables.isEmpty) {
                return _buildEmptyState();
              }

              return _buildParameterList(tables);
            }

            if (state is ParametersError) {
              return _buildErrorState(context, state);
            }

            return const Center(child: Text('未知状态'));
          },
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.table_chart, size: 64, color: Colors.grey),
          SizedBox(height: 16),
          Text('暂无参数表'),
          SizedBox(height: 8),
          Text('点击右上角 + 添加第一个参数表'),
        ],
      ),
    );
  }

  Widget _buildParameterList(List<ParameterTable> tables) {
    return ListView.builder(
      itemCount: tables.length,
      itemBuilder: (context, index) {
        final table = tables[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: ListTile(
            leading: const Icon(Icons.table_view),
            title: Text(table.riverName),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('河道编号: ${table.riverCode}'),
                Text('生效日期: ${DateFormat('yyyy-MM-dd').format(table.effectiveDate)}'),
                Text('参数点数量: ${table.points.length}'),
              ],
            ),
            trailing: BlocBuilder<AuthCubit, AuthState>(
              builder: (context, authState) {
                if (authState is AuthAuthenticated) {
                  return IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      _showDeleteConfirmation(context, table);
                    },
                  );
                }
                return const SizedBox();
              },
            ),
            onTap: () {
              _showParameterTableDetails(context, table);
            },
          ),
        );
      },
    );
  }

  Widget _buildErrorState(BuildContext context, ParametersError state) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('加载失败: ${state.message}'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              context.read<ParametersCubit>().loadParameterTables();
            },
            child: const Text('重试'),
          ),
        ],
      ),
    );
  }

  // 关键修改：使用 BlocProvider.value 传递正确的 Cubit
  void _showAddParameterDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => BlocProvider.value(
        value: context.read<ParametersCubit>(),
        child: const AddParameterTableDialog(),
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context, ParameterTable table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除 ${table.riverName} 的参数表吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              context.read<ParametersCubit>().deleteParameterTable(table.id!);
              Navigator.pop(context);
            },
            child: const Text('删除', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showParameterTableDetails(BuildContext context, ParameterTable table) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${table.riverName} - 参数详情'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: DataTable(
              columns: const [
                DataColumn(label: Text('水位(m)')),
                DataColumn(label: Text('流量(m³/s)')),
              ],
              rows: table.points
                  .map((point) => DataRow(cells: [
                DataCell(Text(point.waterLevel.toStringAsFixed(2))),
                DataCell(Text(point.flowRate.toStringAsFixed(2))),
              ]))
                  .toList(),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  void _showLoginDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const LoginDialog(),
    );
  }

  void _exportParameterTables(BuildContext context) async {
    final state = context.read<ParametersCubit>().state;
    if (state is ParametersLoaded) {
      final fileService = di.getIt<FileService>();
      final result = await fileService.exportParameterTables(state.tables);

      if (result.success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(result.message)),
        );
      }
    }
  }

  void _importParameterTables(BuildContext context) async {
    final fileService = di.getIt<FileService>();
    final importResult = await fileService.importParameterTables();

    if (importResult.successCount > 0) {
      for (final table in importResult.data!) {
        context.read<ParametersCubit>().addParameterTable(table);
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('成功导入 ${importResult.successCount} 个参数表')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('导入失败: ${importResult.errors.join(", ")}')),
      );
    }
  }
}