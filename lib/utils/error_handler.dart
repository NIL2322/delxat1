import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class ErrorHandler {
  static void setupErrorHandling() {
    // 捕获Flutter框架错误
    FlutterError.onError = (FlutterErrorDetails details) {
      if (kDebugMode) {
        FlutterError.dumpErrorToConsole(details);
      } else {
        // 生产环境：记录到日志系统
        _logError(details.exceptionAsString(), details.stack);
      }
    };

    // 捕获Dart层错误
    PlatformDispatcher.instance.onError = (error, stack) {
      if (kDebugMode) {
        print('Dart Error: $error');
        print('Stack: $stack');
      } else {
        _logError(error.toString(), stack);
      }
      return true; // 阻止错误继续传播
    };
  }

  static void _logError(String error, StackTrace? stack) {
    // 这里可以集成日志系统，如Firebase Crashlytics、Sentry等
    print('Error: $error');
    if (stack != null) {
      print('Stack: $stack');
    }

    // 生产环境可以发送错误报告
    if (!kDebugMode) {
      // _sendErrorReport(error, stack);
    }
  }

  static Widget errorWidgetBuilder(FlutterErrorDetails details) {
    return Material(
      child: Container(
        color: Colors.white,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red[300],
              ),
              const SizedBox(height: 16),
              const Text(
                '发生了一些错误',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              const Text(
                '请重启应用或联系技术支持',
                style: TextStyle(fontSize: 14, color: Colors.grey),
              ),
              if (kDebugMode) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  color: Colors.grey[100],
                  child: Text(
                    details.exceptionAsString(),
                    style: const TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}