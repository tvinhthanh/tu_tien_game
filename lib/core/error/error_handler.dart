import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Custom exception classes for the game
class GameException implements Exception {
  final String message;
  final String? code;
  final dynamic originalError;
  
  const GameException(this.message, {this.code, this.originalError});
  
  @override
  String toString() => 'GameException: $message';
}

class NetworkException extends GameException {
  const NetworkException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class StorageException extends GameException {
  const StorageException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

class ValidationException extends GameException {
  const ValidationException(String message, {String? code, dynamic originalError})
      : super(message, code: code, originalError: originalError);
}

/// Global error handler for the application
class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  /// Handle errors globally
  static void handleError(dynamic error, StackTrace? stackTrace) {
    debugPrint('🚨 Error caught by ErrorHandler: $error');
    debugPrint('📍 Stack trace: $stackTrace');
    
    // Log to crash analytics service in production
    if (kReleaseMode) {
      _logToCrashlytics(error, stackTrace);
    }
    
    // Show user-friendly error message
    _showUserFriendlyError(error);
  }

  /// Show user-friendly error dialog
  static void _showUserFriendlyError(dynamic error) {
    String title = 'Đã xảy ra lỗi';
    String message = 'Vui lòng thử lại sau';
    
    if (error is GameException) {
      title = 'Lỗi Game';
      message = error.message;
    } else if (error is NetworkException) {
      title = 'Lỗi Kết Nối';
      message = 'Không thể kết nối đến server. Vui lòng kiểm tra internet.';
    } else if (error is StorageException) {
      title = 'Lỗi Lưu Trữ';
      message = 'Không thể lưu dữ liệu. Vui lòng thử lại.';
    }
    
    // TODO: Show dialog using navigator context
    debugPrint('📢 User Error: $title - $message');
  }

  /// Log to crash analytics (Firebase Crashlytics, etc.)
  static void _logToCrashlytics(dynamic error, StackTrace? stackTrace) {
    // TODO: Implement Firebase Crashlytics integration
    debugPrint('📊 Logging to crash analytics: $error');
  }

  /// Wrap async operations with error handling
  static Future<T> handleAsync<T>(
    Future<T> Function() operation, {
    T? fallbackValue,
    String? operationName,
  }) async {
    try {
      return await operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
      
      if (operationName != null) {
        debugPrint('❌ Failed operation: $operationName');
      }
      
      if (fallbackValue != null) {
        return fallbackValue;
      }
      
      rethrow;
    }
  }

  /// Wrap sync operations with error handling
  static T handleSync<T>(
    T Function() operation, {
    T? fallbackValue,
    String? operationName,
  }) {
    try {
      return operation();
    } catch (error, stackTrace) {
      handleError(error, stackTrace);
      
      if (operationName != null) {
        debugPrint('❌ Failed operation: $operationName');
      }
      
      if (fallbackValue != null) {
        return fallbackValue;
      }
      
      rethrow;
    }
  }
}

/// Extension for easy error handling on Future
extension FutureErrorHandling<T> on Future<T> {
  Future<T> handleErrors({T? fallbackValue, String? operationName}) {
    return ErrorHandler.handleAsync(
      () => this,
      fallbackValue: fallbackValue,
      operationName: operationName,
    );
  }
}

/// Widget to catch and display errors
class ErrorBoundary extends StatefulWidget {
  final Widget child;
  final Widget Function(BuildContext context, Object error)? errorBuilder;
  
  const ErrorBoundary({
    super.key,
    required this.child,
    this.errorBuilder,
  });

  @override
  State<ErrorBoundary> createState() => _ErrorBoundaryState();
}

class _ErrorBoundaryState extends State<ErrorBoundary> {
  Object? _error;

  @override
  void initState() {
    super.initState();
    FlutterError.onError = (FlutterErrorDetails details) {
      setState(() {
        _error = details.exception;
      });
      ErrorHandler.handleError(details.exception, details.stack);
    };
  }

  @override
  Widget build(BuildContext context) {
    if (_error != null) {
      return widget.errorBuilder?.call(context, _error!) ??
          _defaultErrorBuilder(context, _error!);
    }
    
    return widget.child;
  }

  Widget _defaultErrorBuilder(BuildContext context, Object error) {
    return Material(
      child: Container(
        color: Colors.red.shade50,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.shade400,
              ),
              const SizedBox(height: 16),
              Text(
                'Đã xảy ra lỗi',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.red.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    _error = null;
                  });
                },
                child: const Text('Thử lại'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

