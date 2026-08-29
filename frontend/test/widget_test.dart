import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smriti/main.dart';

void main() {
  testWidgets('role picker shows ASHA worker and Caregiver entry points', (tester) async {
    await tester.pumpWidget(const SmritiApp());

    expect(find.text('Smriti'), findsOneWidget);
    expect(find.text('ASHA worker'), findsOneWidget);
    expect(find.text('Caregiver'), findsOneWidget);
  });

  testWidgets('tapping ASHA worker opens Today\'s Sessions', (tester) async {
    await tester.pumpWidget(const SmritiApp());

    await tester.tap(find.text('ASHA worker'));
    await tester.pumpAndSettle();

    expect(find.text("Today's Sessions"), findsOneWidget);
  });

  testWidgets('tapping Caregiver opens the Dashboard', (tester) async {
    await tester.pumpWidget(const SmritiApp());

    await tester.tap(find.text('Caregiver'));
    await tester.pumpAndSettle();

    // "Dashboard" appears twice: the AppBar title and the bottom-nav label.
    expect(find.text('Dashboard'), findsWidgets);
  });
}
