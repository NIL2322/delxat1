import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:delxat/app.dart'; // 导入 App 类

void main() {
  testWidgets('App starts and shows main screen', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const FlowCalculatorApp());

    // Verify that the app starts correctly by checking for key elements
    expect(find.text('流量计算器'), findsOneWidget); // 检查应用标题
    expect(find.byType(BottomNavigationBar), findsOneWidget); // 检查底部导航栏

    // 检查主要功能模块是否存在
    expect(find.text('流量计算'), findsOneWidget);
    expect(find.text('历史记录'), findsOneWidget);
    expect(find.text('统计分析'), findsOneWidget);
    expect(find.text('参数管理'), findsOneWidget);
  });

  testWidgets('Navigation between tabs works', (WidgetTester tester) async {
    await tester.pumpWidget(const FlowCalculatorApp());

    // 初始应该在流量计算页面
    expect(find.byIcon(Icons.calculate), findsOneWidget);

    // 切换到历史记录页面
    await tester.tap(find.text('历史记录'));
    await tester.pumpAndSettle();

    // 验证历史记录页面元素
    expect(find.text('历史记录'), findsOneWidget);

    // 切换到统计分析页面
    await tester.tap(find.text('统计分析'));
    await tester.pumpAndSettle();

    // 验证统计分析页面元素
    expect(find.text('统计分析'), findsOneWidget);

    // 切换到参数管理页面
    await tester.tap(find.text('参数管理'));
    await tester.pumpAndSettle();

    // 验证参数管理页面元素
    expect(find.text('参数管理'), findsOneWidget);
  });
}