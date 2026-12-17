import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  Widget build(BookingStatus status) {
    return MaterialApp(
      theme: buildTheme(customerCopy),
      home: Center(child: AnimatedStatusStamp(status)),
    );
  }

  testWidgets('stamps the new status when it changes', (tester) async {
    await tester.pumpWidget(build(BookingStatus.requested));
    expect(find.text('REQUESTED'), findsOneWidget);

    // The stamp is still on its way down.
    await tester.pumpWidget(build(BookingStatus.accepted));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('REQUESTED'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('ACCEPTED'), findsOneWidget);
  });
}
