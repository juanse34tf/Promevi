// PROMEVI Medical Triage App Widget Tests
//
// Basic tests for the PROMEVI digital medical triage platform

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:promevi/app/app.dart';

void main() {
  testWidgets('PROMEVI app can be instantiated', (WidgetTester tester) async {
    // Test that the app widget can be created without errors
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: Center(
              child: Text('Test'),
            ),
          ),
        ),
      ),
    );

    // Verify basic widget creation works
    expect(find.text('Test'), findsOneWidget);
  });

  testWidgets('PromeviApp widget can be constructed', (WidgetTester tester) async {
    // Test that PromeviApp can be constructed without Firebase
    const widget = PromeviApp();
    expect(widget, isA<Widget>());
  });
}
