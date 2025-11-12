import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'presentation/calculation/calculation_screen.dart';
import 'presentation/flow_measurement/flow_measurement_screen.dart'; // 替换为新的流速仪测算功能
import 'presentation/statistics/statistics_screen.dart';
import 'presentation/parameters/parameters_screen.dart';
import 'presentation/calculation/cubit/calculation_cubit.dart';
import 'presentation/flow_measurement/cubit/flow_measurement_cubit.dart'; // 替换为新的Cubit
import 'presentation/statistics/cubit/statistics_cubit.dart';
import 'presentation/parameters/cubit/parameters_cubit.dart';
import 'presentation/auth/cubit/auth_cubit.dart';
import 'injection_container.dart' as di;

class FlowCalculatorApp extends StatelessWidget {
  const FlowCalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<CalculationCubit>(
          create: (context) => di.getIt<CalculationCubit>(),
        ),
        BlocProvider<FlowMeasurementCubit>(
          create: (context) => di.getIt<FlowMeasurementCubit>(),
        ),
        BlocProvider<StatisticsCubit>(
          create: (context) => di.getIt<StatisticsCubit>()..loadStatistics(),
        ),
        BlocProvider<ParametersCubit>(
          create: (context) => di.getIt<ParametersCubit>()..loadParameterTables(),
        ),
        BlocProvider<AuthCubit>(
          create: (context) => di.getIt<AuthCubit>(),
        ),
      ],
      child: MaterialApp(
        title: '流量计算器',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const MainNavigationScreen(),
        debugShowCheckedModeBanner: false,
        builder: (context, child) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(1.0),
            ),
            child: child!,
          );
        },
      ),
    );
  }
}

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationScreenState();
}

class _MainNavigationScreenState extends State<MainNavigationScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const CalculationScreen(),
    const FlowMeasurementScreen(), // 替换为新的流速仪测算界面
    const StatisticsScreen(),
    const ParametersScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        selectedLabelStyle: const TextStyle(fontWeight: FontWeight.bold),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.calculate),
            label: '水位流量',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.speed),
            label: '流速测算', // 修改标签为流速测算
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: '统计分析',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: '参数管理',
          ),
        ],
      ),
    );
  }
}