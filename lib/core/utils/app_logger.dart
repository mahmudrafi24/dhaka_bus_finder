import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Global logger for debug builds only.
/// All logs are no-op in release mode (kDebugMode check + dart:developer).
///
/// Usage:
///   AppLogger.auth('signInWithEmail called', data: {'email': email});
///   AppLogger.firebase('getAllRoutes', data: {'count': routes.length});
///   AppLogger.button('Find Routes pressed', screen: 'HomeScreen');
///   AppLogger.error('signIn failed', error: e, stackTrace: st);
class AppLogger {
  AppLogger._();

  // ── Tag-based loggers for each category ──

  /// Authentication operations (sign in, register, sign out, Google auth)
  static void auth(String message, {Map<String, dynamic>? data}) {
    _log('AUTH', message, data: data);
  }

  /// Firebase Firestore / Storage read & write operations
  static void firebase(String message, {Map<String, dynamic>? data}) {
    _log('FIREBASE', message, data: data);
  }

  /// Button presses and user interactions
  static void button(
    String message, {
    String? screen,
    Map<String, dynamic>? data,
  }) {
    final enriched = <String, dynamic>{
      if (screen != null) 'screen': screen,
      ...?data,
    };
    _log('BUTTON', message, data: enriched.isNotEmpty ? enriched : null);
  }

  /// Navigation events (route changes, deep links)
  static void nav(String message, {Map<String, dynamic>? data}) {
    _log('NAV', message, data: data);
  }

  /// Search operations (query, match, results)
  static void search(String message, {Map<String, dynamic>? data}) {
    _log('SEARCH', message, data: data);
  }

  /// State changes in providers / notifiers
  static void state(String message, {Map<String, dynamic>? data}) {
    _log('STATE', message, data: data);
  }

  /// General info log
  static void info(String message, {Map<String, dynamic>? data}) {
    _log('INFO', message, data: data);
  }

  /// Warnings (non-fatal issues)
  static void warning(String message, {Map<String, dynamic>? data}) {
    _log('WARN', message, data: data, level: 900);
  }

  /// Errors with optional error object and stack trace
  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    Map<String, dynamic>? data,
  }) {
    if (!kDebugMode) return;

    final buffer = StringBuffer()..writeln('[$_timestamp] ERROR: $message');
    if (data != null) buffer.writeln('  Data: $data');
    if (error != null) buffer.writeln('  Error: $error');
    if (stackTrace != null) buffer.writeln('  StackTrace:\n$stackTrace');

    debugPrint(buffer.toString());

    developer.log(
      message,
      name: 'ERROR',
      error: error,
      stackTrace: stackTrace,
      level: 1000,
    );
  }

  // ── Internal ──

  static void _log(
    String tag,
    String message, {
    Map<String, dynamic>? data,
    int level = 0,
  }) {
    if (!kDebugMode) return;

    final dataStr = data != null && data.isNotEmpty ? ' | $data' : '';
    final formatted = '[$_timestamp] $tag: $message$dataStr';

    debugPrint(formatted);

    developer.log(message, name: tag, level: level);
  }

  static String get _timestamp {
    final now = DateTime.now();
    return '✔️✔️✔️${now.hour.toString().padLeft(2, '0')}:'
        '${now.minute.toString().padLeft(2, '0')}:'
        '${now.second.toString().padLeft(2, '0')}.'
        '${now.millisecond.toString().padLeft(3, '0')}';
  }
}
