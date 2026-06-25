// =============================================================================
// widget_test.dart
// -----------------------------------------------------------------------------
// Smoke tests for the State Management Demo app.
//
// Tests verify that each technique page:
//   • Renders without throwing.
//   • Shows the initial counter value of 0.
//   • Correctly increments when the "+" button is tapped.
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:statemanagement/main.dart';

void main() {
  // ---------------------------------------------------------------------------
  // App smoke test — verifies the app boots and the initial route renders
  // ---------------------------------------------------------------------------
  testWidgets('App boots and renders setState page', (WidgetTester tester) async {
    // Pump the full app (which starts on SetStatePage via named routes)
    await tester.pumpWidget(const StateManagementApp());
    await tester.pumpAndSettle();

    // The AppBar title should show 'setState'
    expect(find.text('setState'), findsWidgets);

    // Counter should start at 0
    expect(find.text('0'), findsOneWidget);
  });

  // ---------------------------------------------------------------------------
  // setState page — counter increment test
  // ---------------------------------------------------------------------------
  testWidgets('setState page: tapping + increments counter',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StateManagementApp());
    await tester.pumpAndSettle();

    // Verify initial state
    expect(find.text('0'), findsOneWidget);
    expect(find.text('1'), findsNothing);

    // Tap increment button (the circle button with add_rounded icon)
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    // Verify counter incremented
    expect(find.text('1'), findsOneWidget);
    expect(find.text('0'), findsNothing);
  });

  // ---------------------------------------------------------------------------
  // setState page — reset button test
  // ---------------------------------------------------------------------------
  testWidgets('setState page: Reset button resets counter to 0',
      (WidgetTester tester) async {
    await tester.pumpWidget(const StateManagementApp());
    await tester.pumpAndSettle();

    // Increment twice
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add_rounded).first);
    await tester.pumpAndSettle();

    expect(find.text('2'), findsOneWidget);

    // Tap Reset
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();

    expect(find.text('0'), findsOneWidget);
  });
}
