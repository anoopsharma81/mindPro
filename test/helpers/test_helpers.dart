import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Test helper utilities for common test setup

/// Creates a ProviderScope with optional overrides for testing
Widget createTestApp({
  required Widget child,
  List<Object>? overrides,
}) {
  return ProviderScope(
    overrides: (overrides ?? []).cast(),
    child: MaterialApp(
      home: child,
    ),
  );
}

/// Waits for all animations and async operations to complete
Future<void> pumpAndSettleAll(WidgetTester tester) async {
  await tester.pumpAndSettle(const Duration(seconds: 1));
}

/// Test data builders for creating test objects

class TestReflectionData {
  static Map<String, dynamic> createReflectionJson({
    String? id,
    String? title,
    String? what,
    String? soWhat,
    String? nowWhat,
  }) {
    final now = DateTime.now();
    return {
      'title': title ?? 'Test Reflection',
      'what': what ?? 'What happened in this test case',
      'soWhat': soWhat ?? 'Why this was significant',
      'nowWhat': nowWhat ?? 'What will change going forward',
      'tags': [],
      'createdAt': (id == null ? now : now.subtract(const Duration(days: 1))).toIso8601String(),
      'updatedAt': now.toIso8601String(),
      'linkedCpdIds': [],
    };
  }
}

class TestCpdData {
  static Map<String, dynamic> createCpdJson({
    String? id,
    String? type,
    String? title,
    double? hours,
    DateTime? date,
  }) {
    return {
      'type': type ?? 'course',
      'title': title ?? 'Test CPD Course',
      'hours': hours ?? 5.0,
      'date': (date ?? DateTime.now()).toIso8601String(),
      'notes': '',
      'linkedReflectionIds': [],
    };
  }
}

class TestProfileData {
  static Map<String, dynamic> createProfileJson({
    String? displayName,
    String? gmcNumber,
    String? defaultYear,
  }) {
    final now = DateTime.now();
    return {
      'displayName': displayName ?? 'Test User',
      'gmcNumber': gmcNumber ?? '12345678',
      'defaultYear': defaultYear ?? DateTime.now().year.toString(),
      'createdAt': now.toIso8601String(),
      'updatedAt': now.toIso8601String(),
    };
  }
}






